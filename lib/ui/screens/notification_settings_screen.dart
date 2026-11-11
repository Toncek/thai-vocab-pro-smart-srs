import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/models/notification_preferences.dart';
import 'package:thajcina/services/notification_service.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefsAsync = ref.watch(notificationPreferencesProvider);
    final notifier = ref.read(notificationPreferencesProvider.notifier);
    final notificationService = ref.read(notificationServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nastavenia upozornení'),
      ),
      body: prefsAsync.when(
        data: (prefs) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SwitchListTile(
                title: const Text('Denné pripomenutie'),
                subtitle: const Text('Upozorní vás na štúdium každý deň'),
                value: prefs.dailyReminderEnabled,
                onChanged: (val) async {
                  if (val) {
                    final granted =
                        await notificationService.requestPermission();
                    if (!granted && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text(
                                'Nepodarilo sa získať povolenie na upozornenia')),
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
                  title: const Text('Čas pripomenutia'),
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
        error: (err, stack) => Center(child: Text('Chyba: $err')),
      ),
    );
  }
}
