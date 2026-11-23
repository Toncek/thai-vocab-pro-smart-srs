import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/services/engagement_service.dart';
import 'package:thajcina/services/streak_service.dart';

class _FixedRandom implements Random {
  final double value;

  _FixedRandom(this.value);

  @override
  double nextDouble() => value;

  @override
  int nextInt(int max) => 0;

  @override
  bool nextBool() => false;
}

String _dateString(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

void main() {
  late StreakService streakService;
  late EngagementService engagementService;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    streakService = StreakService();
    engagementService = EngagementService(streakService: streakService);
  });

  group('EngagementService level math', () {
    test('levelXpRequired scales linearly by +40 XP per level', () {
      expect(EngagementService.levelXpRequired(1), 80);
      expect(EngagementService.levelXpRequired(2), 120);
      expect(EngagementService.levelXpRequired(3), 160);
      expect(EngagementService.levelXpRequired(4), 200);
    });

    test('computeLevelProgress computes level, remainder, and next target', () {
      final negative = EngagementService.computeLevelProgress(-25);
      expect(negative.level, 1);
      expect(negative.xpIntoLevel, 0);
      expect(negative.xpForNextLevel, 80);
      expect(negative.progress, 0.0);

      final zero = EngagementService.computeLevelProgress(0);
      expect(zero.level, 1);
      expect(zero.xpIntoLevel, 0);
      expect(zero.xpForNextLevel, 80);

      final level2Exact = EngagementService.computeLevelProgress(80);
      expect(level2Exact.level, 2);
      expect(level2Exact.xpIntoLevel, 0);
      expect(level2Exact.xpForNextLevel, 120);

      final level3Partial = EngagementService.computeLevelProgress(230);
      expect(level3Partial.level, 3);
      expect(level3Partial.xpIntoLevel, 30);
      expect(level3Partial.xpForNextLevel, 160);
      expect(level3Partial.progress, closeTo(30 / 160, 0.0001));
    });
  });

  group('EngagementService lesson recording and quests', () {
    test(
        'recordLessonCompleted persists XP, updates lessonsToday/bestComboToday, and auto-claims completed quests once',
        () async {
      final firstSnap = await engagementService.recordLessonCompleted(
        earnedXp: 50,
        maxCombo: 6,
        practicedCount: 10,
      );

      // 50 earned + 25 (daily_cards) + 20 (daily_lesson) + 15 (daily_combo) = 110
      expect(firstSnap.totalXp, 110);
      expect(firstSnap.lessonsToday, 1);
      expect(firstSnap.bestComboToday, 6);
      expect(firstSnap.cardsToday, 10);
      expect(firstSnap.streak, 1);
      expect(firstSnap.quests.every((q) => q.isCompleted && q.claimed), isTrue);

      // Second lesson on the same day should not re-claim quests or lower bestComboToday
      final secondSnap = await engagementService.recordLessonCompleted(
        earnedXp: 40,
        maxCombo: 3,
        practicedCount: 4,
      );

      expect(secondSnap.totalXp, 150);
      expect(secondSnap.lessonsToday, 2);
      expect(secondSnap.bestComboToday, 6);
      expect(secondSnap.cardsToday, 14);

      // Fresh service instance reads persisted state from SharedPreferences
      final reloaded =
          await EngagementService(streakService: StreakService()).getSnapshot();
      expect(reloaded.totalXp, 150);
      expect(reloaded.lessonsToday, 2);
      expect(reloaded.bestComboToday, 6);
      expect(reloaded.quests.every((q) => q.claimed), isTrue);
    });
  });

  group('EngagementService claimLuckyChest', () {
    test('grants +15 XP for common roll (< 0.55)', () async {
      final reward =
          await engagementService.claimLuckyChest(random: _FixedRandom(0.20));

      expect(reward.rarityKey, 'common');
      expect(reward.bonusXp, 15);
      expect(reward.grantedFreezeShield, isFalse);

      final snap = await engagementService.getSnapshot();
      expect(snap.totalXp, 15);
      expect(snap.streakFreezes, 0);
    });

    test('grants +30 XP for rare roll (0.55..0.85)', () async {
      final reward =
          await engagementService.claimLuckyChest(random: _FixedRandom(0.70));

      expect(reward.rarityKey, 'rare');
      expect(reward.bonusXp, 30);
      expect(reward.grantedFreezeShield, isFalse);

      final snap = await engagementService.getSnapshot();
      expect(snap.totalXp, 30);
      expect(snap.streakFreezes, 0);
    });

    test('grants +50 XP and freeze shield on epic roll when below max shields',
        () async {
      final reward =
          await engagementService.claimLuckyChest(random: _FixedRandom(0.90));

      expect(reward.rarityKey, 'epic');
      expect(reward.bonusXp, 50);
      expect(reward.grantedFreezeShield, isTrue);

      final snap = await engagementService.getSnapshot();
      expect(snap.totalXp, 50);
      expect(snap.streakFreezes, 1);
    });

    test('grants +60 XP fallback on epic roll when already at max 2 shields',
        () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('streak_freeze_count', 2);

      final reward =
          await engagementService.claimLuckyChest(random: _FixedRandom(0.95));

      expect(reward.rarityKey, 'epic');
      expect(reward.bonusXp, 60);
      expect(reward.grantedFreezeShield, isFalse);

      final snap = await engagementService.getSnapshot();
      expect(snap.totalXp, 60);
      expect(snap.streakFreezes, 2);
    });
  });

  group('StreakService freeze shield recovery & milestones', () {
    test(
        'getStreak consumes 1 freeze shield and preserves streak when last_study_date is 2 days ago',
        () async {
      final prefs = await SharedPreferences.getInstance();
      final twoDaysAgo = DateTime.now().subtract(const Duration(days: 2));
      final yesterday = DateTime.now().subtract(const Duration(days: 1));

      await prefs.setInt('streak_count', 5);
      await prefs.setString('last_study_date', _dateString(twoDaysAgo));
      await prefs.setInt('streak_freeze_count', 2);

      expect(await streakService.getStreak(), 5);
      expect(await streakService.getStreakFreezes(), 1);
      expect(await streakService.wasStreakSavedToday(), isTrue);
      expect(prefs.getString('last_study_date'), _dateString(yesterday));

      // Subsequent reads today should not consume a second shield
      expect(await streakService.getStreak(), 5);
      expect(await streakService.getStreakFreezes(), 1);
    });

    test('automatically grants a freeze shield at 3-day streak milestone',
        () async {
      final prefs = await SharedPreferences.getInstance();
      final yesterday = DateTime.now().subtract(const Duration(days: 1));

      await prefs.setInt('streak_count', 2);
      await prefs.setString('last_study_date', _dateString(yesterday));
      await prefs.setInt('streak_freeze_count', 0);

      for (int i = 0; i < StreakService.cardsForStreak; i++) {
        await streakService.incrementCardsToday();
      }

      expect(await streakService.getStreak(), 3);
      expect(await streakService.getStreakFreezes(), 1);
    });
  });
}
