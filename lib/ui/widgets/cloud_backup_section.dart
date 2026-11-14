import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/services/cloud_backup_service.dart';
import 'package:thajcina/services/google_auth_service.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/utils/language_helper.dart';

class CloudBackupSection extends ConsumerStatefulWidget {
  const CloudBackupSection({super.key});

  @override
  ConsumerState<CloudBackupSection> createState() => _CloudBackupSectionState();
}

class _CloudBackupSectionState extends ConsumerState<CloudBackupSection> {
  bool _isLoading = false;
  String? _lastBackupTimestamp;

  @override
  void initState() {
    super.initState();
    _loadLastBackup();
    ref.read(googleAuthServiceProvider);
  }

  Future<void> _loadLastBackup() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _lastBackupTimestamp = prefs.getString(CloudBackupService.lastBackupKey);
      });
    }
  }

  String _formatTimestamp(String? timestamp) {
    if (timestamp == null || timestamp.isEmpty) return '-';
    final date = DateTime.tryParse(timestamp);
    if (date == null) return timestamp;
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _handleSignIn() async {
    setState(() => _isLoading = true);
    try {
      final authService = ref.read(googleAuthServiceProvider);
      await authService.signIn();
      await _loadLastBackup();
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleSignOut() async {
    setState(() => _isLoading = true);
    try {
      final authService = ref.read(googleAuthServiceProvider);
      await authService.signOut();
      await _loadLastBackup();
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleBackup(String lang) async {
    setState(() => _isLoading = true);
    try {
      final backupService = ref.read(cloudBackupServiceProvider);
      await backupService.backupToDrive();
      await _loadLastBackup();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppTexts.backupSuccess(lang)),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppTexts.backupError(lang)}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleRestore(String lang) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppTexts.restoreFromDrive(lang)),
        content: Text(AppTexts.restoreConfirmation(lang)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppTexts.cancel(lang)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              AppTexts.restore(lang),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);
    try {
      final backupService = ref.read(cloudBackupServiceProvider);
      await backupService.restoreFromDrive();
      await _loadLastBackup();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppTexts.restoreSuccess(lang)),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppTexts.restoreError(lang)}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final authService = ref.watch(googleAuthServiceProvider);
    final userAsyncValue = ref.watch(googleUserProvider);
    final user = userAsyncValue.value ?? authService.currentUser;

    return Container(
      decoration: BoxDecoration(
        color: context.themeSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.themeTextSecondary.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              AppTexts.cloudBackup(lang),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: context.themeTextPrimary,
                  ),
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (user == null)
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _handleSignIn,
                  icon: Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text(
                        'G',
                        style: TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  label: Text(AppTexts.signInGoogle(lang)),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                ),
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  leading: CircleAvatar(
                    backgroundImage: user.photoUrl != null
                        ? NetworkImage(user.photoUrl!)
                        : null,
                    child: user.photoUrl == null
                        ? Text((user.displayName != null && user.displayName!.isNotEmpty)
                            ? user.displayName!.substring(0, 1).toUpperCase()
                            : (user.email.isNotEmpty
                                ? user.email.substring(0, 1).toUpperCase()
                                : 'G'))
                        : null,
                  ),
                  title: Text(user.displayName ?? user.email,
                      style: TextStyle(color: context.themeTextPrimary)),
                  subtitle: Text(user.email,
                      style: TextStyle(color: context.themeTextSecondary)),
                  trailing: TextButton.icon(
                    icon: const Icon(Icons.logout, color: Colors.red),
                    label: Text(AppTexts.signOut(lang),
                        style: const TextStyle(color: Colors.red)),
                    onPressed: _handleSignOut,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    children: [
                      Icon(Icons.cloud_upload,
                          color: context.themeTextSecondary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${AppTexts.lastBackup(lang)}: ${_formatTimestamp(_lastBackupTimestamp)}',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: context.themeTextSecondary,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _handleBackup(lang),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 10),
                          ),
                          child: Text(
                            AppTexts.backupToDrive(lang),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _handleRestore(lang),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            foregroundColor: Colors.red,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 10),
                          ),
                          child: Text(
                            AppTexts.restoreFromDrive(lang),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
