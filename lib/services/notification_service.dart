import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/streak_service.dart';
import 'package:thajcina/utils/language_helper.dart';
import 'package:flutter/material.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  final vocabRepo = ref.watch(vocabRepositoryProvider);
  final streakService = ref.watch(streakProvider).asData?.value ?? 0;
  return NotificationService(vocabRepo, streakService);
});

final streakProvider = FutureProvider<int>((ref) {
  return StreakService().getStreak();
});

class NotificationService {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  final VocabRepository _vocabRepo;
  final int _currentStreak;

  NotificationService(this._vocabRepo, this._currentStreak);

  Future<void> init() async {
    tz.initializeTimeZones();
    // tz.setLocalLocation(tz.getLocation('Europe/Bratislava')); // Handled appropriately later or rely on local.

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse:
          (NotificationResponse response) async {},
    );
  }

  Future<bool> requestPermission() async {
    final bool? result = await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    final bool? iosResult = await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );

    return (result ?? false) || (iosResult ?? false);
  }

  Future<void> cancelReminder() async {
    await flutterLocalNotificationsPlugin.cancelAll();
  }

  static const _langPrefKey = 'language_preference';

  Future<String> _getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    var lang = prefs.getString(_langPrefKey) ?? 'sk';
    if (lang == 'cz') lang = 'cs';
    return lang;
  }

  Future<void> scheduleDailyReminder(TimeOfDay time) async {
    await cancelReminder();

    final lang = await _getLanguage();
    final dueWords = await _vocabRepo.getAllDueWords();
    final streak = _currentStreak;

    for (int i = 0; i < 7; i++) {
      final scheduledDate = _nextInstanceOfTime(time).add(Duration(days: i));

      final String title = AppTexts.notifTimeToStudyTitle(lang);
      String body = AppTexts.notifNewWordsBody(lang);

      if (dueWords.isNotEmpty) {
        body = AppTexts.notifDueWordsBody(lang, dueWords.length);
      } else if (streak > 0) {
        body = AppTexts.notifKeepStreakBody(lang, streak);
      } else {
        body = AppTexts.notifStreakLostBody(lang);
      }

      await flutterLocalNotificationsPlugin.zonedSchedule(
        id: i,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'daily_reminder',
            'Daily Reminder',
            channelDescription: AppTexts.notifChannelDescription(lang),
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    }
  }

  tz.TZDateTime _nextInstanceOfTime(TimeOfDay time) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, time.hour, time.minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }
}
