import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/ui/widgets/toast_notification.dart';

final achievementsServiceProvider = Provider<AchievementsService>((ref) {
  final toastService = ref.watch(toastServiceProvider.notifier);
  return AchievementsService(toastService);
});

class AchievementsService {
  final ToastService _toastService;
  static const _keyUnlockedAchievements = 'unlocked_achievements';

  AchievementsService(this._toastService);

  Future<void> checkStreakMilestone(int streak) async {
    final milestones = [3, 7, 14, 30, 100];
    if (milestones.contains(streak)) {
      await _unlockAchievement('streak_$streak', '🔥 $streak-dňový streak!',
          'Učili ste sa $streak dní po sebe!');
    }
  }

  Future<void> checkCardsMastered(int learnedCount) async {
    final milestones = [10, 50, 100, 500];
    for (var m in milestones) {
      if (learnedCount >= m) {
        await _unlockAchievement('mastered_$m', '🏆 $m naučených slovíčok!',
            'Gratulujeme k dosiahnutiu tohto míľnika!');
      }
    }
  }

  Future<void> checkPerfectSession(bool isPerfect) async {
    if (isPerfect) {
      _toastService.showToast(ToastMessage(
        title: 'Perfektné sedenie! 🌟',
        body: 'Všetky odpovede boli správne!',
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
