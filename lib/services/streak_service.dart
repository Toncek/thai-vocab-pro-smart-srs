import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final streakServiceProvider = Provider<StreakService>((ref) {
  return StreakService();
});

/// Tracks daily study streaks in SharedPreferences.
///
/// A streak increments when the user completes at least 10 cards in a day.
/// The streak breaks if a day is missed.
class StreakService {
  static const _keyStreakCount = 'streak_count';
  static const _keyLastStudyDate = 'last_study_date';
  static const _keyCardsToday = 'cards_today';
  static const _keyCardsTodayDate = 'cards_today_date';
  static const _keyStreakFreezes = 'streak_freeze_count';
  static const _keyStreakSavedDate = 'streak_saved_by_freeze_date';

  static const int cardsForStreak = 10;

  /// Increments the cards-studied-today counter.
  /// If the threshold is reached, updates the streak.
  Future<void> incrementCardsToday() async {
    final prefs = await SharedPreferences.getInstance();
    final todayStr = _todayString();
    final storedDate = prefs.getString(_keyCardsTodayDate) ?? '';

    int cardsToday;
    if (storedDate == todayStr) {
      cardsToday = (prefs.getInt(_keyCardsToday) ?? 0) + 1;
    } else {
      // New day — reset counter
      cardsToday = 1;
      await prefs.setString(_keyCardsTodayDate, todayStr);
    }
    await prefs.setInt(_keyCardsToday, cardsToday);

    // Check streak threshold
    if (cardsToday >= cardsForStreak) {
      await _updateStreak(prefs, todayStr);
    }
  }

  /// Updates the streak based on today's date vs last study date.
  Future<void> _updateStreak(SharedPreferences prefs, String todayStr) async {
    final lastStudyDate = prefs.getString(_keyLastStudyDate) ?? '';

    if (lastStudyDate == todayStr) {
      // Already counted today
      return;
    }

    final yesterdayStr =
        _dateString(DateTime.now().subtract(const Duration(days: 1)));
    int streak = prefs.getInt(_keyStreakCount) ?? 0;

    if (lastStudyDate == yesterdayStr) {
      // Consecutive day — increment
      streak++;
    } else if (lastStudyDate.isEmpty) {
      // First time ever
      streak = 1;
    } else {
      // Streak broken — reset to 1
      streak = 1;
    }

    await prefs.setInt(_keyStreakCount, streak);
    await prefs.setString(_keyLastStudyDate, todayStr);

    if (streak > 0 && streak % 3 == 0) {
      await addStreakFreeze();
    }
  }

  /// Returns the number of available streak freeze shields.
  Future<int> getStreakFreezes() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyStreakFreezes) ?? 0;
  }

  /// Adds a streak freeze shield up to [maxFreezes].
  /// Returns true if a freeze was granted, false if already at capacity.
  Future<bool> addStreakFreeze({int maxFreezes = 2}) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_keyStreakFreezes) ?? 0;
    if (current >= maxFreezes) return false;
    await prefs.setInt(_keyStreakFreezes, current + 1);
    return true;
  }

  /// Returns true if a streak freeze shield automatically saved the streak today.
  Future<bool> wasStreakSavedToday() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyStreakSavedDate) == _todayString();
  }

  /// Returns the current streak count.
  /// Returns 0 if streak is broken (missed yesterday and no freeze shield saved it).
  Future<int> getStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final lastStudyDate = prefs.getString(_keyLastStudyDate) ?? '';
    final streak = prefs.getInt(_keyStreakCount) ?? 0;

    if (streak == 0) return 0;

    final now = DateTime.now();
    final todayStr = _dateString(now);
    final yesterdayStr = _dateString(now.subtract(const Duration(days: 1)));

    if (lastStudyDate == todayStr || lastStudyDate == yesterdayStr) {
      return streak;
    }

    final twoDaysAgoStr = _dateString(now.subtract(const Duration(days: 2)));
    final freezes = prefs.getInt(_keyStreakFreezes) ?? 0;
    if (lastStudyDate == twoDaysAgoStr && freezes > 0) {
      await prefs.setInt(_keyStreakFreezes, freezes - 1);
      await prefs.setString(_keyLastStudyDate, yesterdayStr);
      await prefs.setString(_keyStreakSavedDate, todayStr);
      return streak;
    }

    // Streak is broken — persist the reset
    await prefs.setInt(_keyStreakCount, 0);
    return 0;
  }

  /// Returns the number of cards studied today.
  Future<int> getCardsToday() async {
    final prefs = await SharedPreferences.getInstance();
    final storedDate = prefs.getString(_keyCardsTodayDate) ?? '';
    final todayStr = _todayString();

    if (storedDate != todayStr) return 0;
    return prefs.getInt(_keyCardsToday) ?? 0;
  }

  String _todayString() => _dateString(DateTime.now());

  String _dateString(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
