import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/services/streak_service.dart';

void main() {
  late StreakService service;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    service = StreakService();
  });

  group('StreakService', () {
    test('getStreak resets and persists 0 when streak is broken', () async {
      final prefs = await SharedPreferences.getInstance();

      // Set a streak from 2 days ago
      final twoDaysAgo = DateTime.now().subtract(const Duration(days: 2));
      final dateStr =
          '${twoDaysAgo.year}-${twoDaysAgo.month.toString().padLeft(2, '0')}-${twoDaysAgo.day.toString().padLeft(2, '0')}';

      await prefs.setInt('streak_count', 5);
      await prefs.setString('last_study_date', dateStr);

      // Initial check
      expect(await service.getStreak(), 0);

      // Check if it was persisted
      expect(prefs.getInt('streak_count'), 0);
    });

    test('getStreak returns current streak when studied yesterday', () async {
      final prefs = await SharedPreferences.getInstance();

      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final dateStr =
          '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';

      await prefs.setInt('streak_count', 5);
      await prefs.setString('last_study_date', dateStr);

      expect(await service.getStreak(), 5);
    });

    test('incrementCardsToday updates streak when threshold reached', () async {
      for (int i = 0; i < StreakService.cardsForStreak; i++) {
        await service.incrementCardsToday();
      }

      expect(await service.getStreak(), 1);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('streak_count'), 1);
    });
  });
}
