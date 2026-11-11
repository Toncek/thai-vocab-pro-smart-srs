import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

class NotificationPreferences {
  final bool dailyReminderEnabled;
  final TimeOfDay reminderTime;

  NotificationPreferences({
    this.dailyReminderEnabled = true,
    this.reminderTime = const TimeOfDay(hour: 8, minute: 0),
  });

  NotificationPreferences copyWith({
    bool? dailyReminderEnabled,
    TimeOfDay? reminderTime,
  }) {
    return NotificationPreferences(
      dailyReminderEnabled: dailyReminderEnabled ?? this.dailyReminderEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
    );
  }
}

class NotificationPreferencesNotifier
    extends Notifier<AsyncValue<NotificationPreferences>> {
  @override
  AsyncValue<NotificationPreferences> build() {
    _loadPrefs();
    return const AsyncValue.loading();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool('dailyReminderEnabled') ?? true;
    final hour = prefs.getInt('reminderTimeHour') ?? 8;
    final minute = prefs.getInt('reminderTimeMinute') ?? 0;

    state = AsyncValue.data(NotificationPreferences(
      dailyReminderEnabled: enabled,
      reminderTime: TimeOfDay(hour: hour, minute: minute),
    ));
  }

  Future<void> updatePreferences(NotificationPreferences newPrefs) async {
    state = AsyncValue.data(newPrefs);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dailyReminderEnabled', newPrefs.dailyReminderEnabled);
    await prefs.setInt('reminderTimeHour', newPrefs.reminderTime.hour);
    await prefs.setInt('reminderTimeMinute', newPrefs.reminderTime.minute);
  }
}

final notificationPreferencesProvider = NotifierProvider<
    NotificationPreferencesNotifier, AsyncValue<NotificationPreferences>>(() {
  return NotificationPreferencesNotifier();
});
