import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/ui/widgets/toast_notification.dart';
import 'package:thajcina/utils/language_helper.dart';

final achievementsServiceProvider = Provider<AchievementsService>((ref) {
  final toastService = ref.watch(toastServiceProvider.notifier);
  return AchievementsService(toastService);
});

class AchievementsService {
  final ToastService _toastService;
  static const _keyUnlockedAchievements = 'unlocked_achievements';
  static const _langPrefKey = 'language_preference';

  AchievementsService(this._toastService);

  Future<String> _getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    var lang = prefs.getString(_langPrefKey) ?? 'sk';
    if (lang == 'cz') lang = 'cs';
    return lang;
  }

  Future<void> checkStreakMilestone(int streak) async {
    final milestones = [3, 7, 14, 30, 100];
    if (milestones.contains(streak)) {
      final lang = await _getLanguage();
      await _unlockAchievement(
        'streak_$streak',
        AppTexts.achievementStreakTitle(lang, streak),
        AppTexts.achievementStreakBody(lang, streak),
      );
    }
  }

  Future<void> checkCardsMastered(int learnedCount) async {
    final milestones = [10, 50, 100, 500];
    String? lang;
    for (var m in milestones) {
      if (learnedCount >= m) {
        lang ??= await _getLanguage();
        await _unlockAchievement(
          'mastered_$m',
          AppTexts.achievementMasteredTitle(lang, m),
          AppTexts.achievementMasteredBody(lang),
        );
      }
    }
  }

  Future<void> checkPerfectSession(bool isPerfect) async {
    if (isPerfect) {
      final lang = await _getLanguage();
      _toastService.showToast(ToastMessage(
        title: AppTexts.achievementPerfectSessionTitle(lang),
        body: AppTexts.achievementPerfectSessionBody(lang),
        type: ToastType.achievement,
      ));
    }
  }

  Future<void> _unlockAchievement(String id, String title, String body) async {
    final prefs = await SharedPreferences.getInstance();
    final unlocked = prefs.getStringList(_keyUnlockedAchievements) ?? [];

    if (!unlocked.contains(id)) {
      unlocked.add(id);
      await prefs.setStringList(_keyUnlockedAchievements, unlocked);

      _toastService.showToast(ToastMessage(
        title: title,
        body: body,
        type: ToastType.achievement,
      ));
    }
  }
}
