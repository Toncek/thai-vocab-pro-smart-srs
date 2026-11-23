import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/models/notification_preferences.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/notification_service.dart';
import 'package:thajcina/utils/language_helper.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefsAsync = ref.watch(notificationPreferencesProvider);
    final notifier = ref.read(notificationPreferencesProvider.notifier);
    final notificationService = ref.read(notificationServiceProvider);
    final lang = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppTexts.notificationSettingsButton(lang)),
      ),
      body: prefsAsync.when(
        data: (prefs) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SwitchListTile(
                title: Text(AppTexts.dailyReminderTitle(lang)),
                subtitle: Text(AppTexts.dailyReminderSubtitle(lang)),
                value: prefs.dailyReminderEnabled,
                onChanged: (val) async {
                  if (val) {
                    final granted =
                        await notificationService.requestPermission();
                    if (!granted && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text(
                                AppTexts.notificationPermissionError(lang))),
                      );
                      return;
                    }
                  }

                  final newPrefs = prefs.copyWith(dailyReminderEnabled: val);
                  await notifier.updatePreferences(newPrefs);

                  if (val) {
                    await notificationService
                        .scheduleDailyReminder(newPrefs.reminderTime);
                  } else {
                    await notificationService.cancelReminder();
                  }
                },
              ),
              if (prefs.dailyReminderEnabled)
                ListTile(
                  title: Text(AppTexts.reminderTimeLabel(lang)),
                  trailing: Text(prefs.reminderTime.format(context)),
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: prefs.reminderTime,
                    );
                    if (time != null) {
                      final newPrefs = prefs.copyWith(reminderTime: time);
                      await notifier.updatePreferences(newPrefs);
                      await notificationService.scheduleDailyReminder(time);
                    }
                  },
                ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text(AppTexts.mapError(lang, err))),
      ),
    );
  }
}
