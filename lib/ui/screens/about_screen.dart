import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:thai_vocab_pro/data/repositories/vocab_repository.dart';
import 'package:thai_vocab_pro/ui/theme/app_theme.dart';
import 'package:thai_vocab_pro/ui/theme/theme_provider.dart';

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  Future<void> _importChapter(BuildContext context, WidgetRef ref) async {
    // Request permission on older Androids, though file picker often works via intent anyway.
    if (Platform.isAndroid) {
      if (await Permission.storage.request().isDenied) {
        // Just try anyway, SAF might not need this permission depending on Android version.
      }
    }

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result == null || result.files.single.path == null) {
        return; // User canceled
      }

      final file = File(result.files.single.path!);
      final jsonString = await file.readAsString();

      // Basic validation before passing to repository
      final data = jsonDecode(jsonString) as Map<String, dynamic>;

      if (!data.containsKey('id') || !data.containsKey('name') || !data.containsKey('words')) {
        throw const FormatException('Neplatný formát súboru');
      }

      final words = data['words'] as List<dynamic>;
      for (final rawWord in words) {
        final w = rawWord as Map<String, dynamic>;
        if (!w.containsKey('cz') || !w.containsKey('th') || !w.containsKey('czph')) {
          throw const FormatException('Neplatný formát súboru');
        }
      }

      final repo = ref.read(vocabRepositoryProvider);
      await repo.upsertChapterFromJson(jsonString);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Kapitola ${data['name']} načítaná — ${words.length} slov'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ Neplatný formát súboru'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeNotifierProvider);

    return Scaffold(
      backgroundColor: context.themeBackground,
      appBar: AppBar(
        title: const Text('O aplikácii'),
        backgroundColor: context.themeBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: context.themePrimary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.menu_book,
                  size: 64,
                  color: context.themePrimary,
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'O projekte',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: context.themeTextPrimary,
                  ),
            ),
            const SizedBox(height: 16),
            Text(
              'Táto aplikácia je navrhnutá pre Čechov a Slovákov na efektívne učenie sa thajských slovíčok. Funguje plne offline a využíva metódu rozloženého opakovania (Spaced Repetition System - SRS), vďaka ktorej si slovíčka zapamätáte natrvalo.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: context.themeTextSecondary,
                    height: 1.5,
                  ),
            ),
            const SizedBox(height: 32),
            Text(
              'O autorovi',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: context.themeTextPrimary,
                  ),
            ),
            const SizedBox(height: 16),
            Text(
              'Anton Škápik',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: context.themeTextPrimary,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Som nadšenec do jazykov, ktorý chcel vytvoriť modernú a rýchlu aplikáciu pre slovenskú a českú komunitu expatov a cestovateľov v Thajsku.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: context.themeTextSecondary,
                    height: 1.5,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.email_outlined,
                    color: context.themeTextSecondary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'anton.skapik@gmail.com',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: context.themePrimary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            Text(
              'Vzhľad',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: context.themeTextPrimary,
                  ),
            ),
            const SizedBox(height: 16),
            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto),
                  label: Text('Systém'),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode),
                  label: Text('Svetlá'),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode),
                  label: Text('Tmavá'),
                ),
              ],
              selected: {themeMode},
              onSelectionChanged: (Set<ThemeMode> newSelection) {
                ref
                    .read(themeModeNotifierProvider.notifier)
                    .setThemeMode(newSelection.first);
              },
            ),
            const SizedBox(height: 32),
            Text(
              'Dáta',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: context.themeTextPrimary,
                  ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _importChapter(context, ref),
                icon: const Icon(Icons.folder_open),
                label: const Text('Načítať kapitoly zo súboru'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
