import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/services/streak_service.dart';

/// Reward granted when opening a post-session Lucky Chest.
class LuckyChestReward {
  final int bonusXp;
  final bool grantedFreezeShield;
  final String rarityKey;

  const LuckyChestReward({
    required this.bonusXp,
    required this.grantedFreezeShield,
    required this.rarityKey,
  });
}

/// Progress state for an individual daily quest.
class DailyQuestProgress {
  final String id;
  final int current;
  final int target;
  final int rewardXp;
  final bool claimed;

  const DailyQuestProgress({
    required this.id,
    required this.current,
    required this.target,
    required this.rewardXp,
    required this.claimed,
  });

  bool get isCompleted => current >= target;

  double get progress => target <= 0 ? 1.0 : (current / target).clamp(0.0, 1.0);
}

/// Computed level and intra-level XP progress.
class LevelProgress {
  final int level;
  final int xpIntoLevel;
  final int xpForNextLevel;

  const LevelProgress({
    required this.level,
    required this.xpIntoLevel,
    required this.xpForNextLevel,
  });

  double get progress =>
      xpForNextLevel <= 0 ? 1.0 : (xpIntoLevel / xpForNextLevel).clamp(0.0, 1.0);
}

/// Immutable snapshot of all learner engagement metrics.
class EngagementSnapshot {
  final int totalXp;
  final int level;
  final int xpIntoLevel;
  final int xpForNextLevel;
  final int cardsToday;
  final int dailyCardGoal;
  final int lessonsToday;
  final int bestComboToday;
  final int streak;
  final int streakFreezes;
  final bool streakSavedToday;
  final List<DailyQuestProgress> quests;

  const EngagementSnapshot({
    required this.totalXp,
    required this.level,
    required this.xpIntoLevel,
    required this.xpForNextLevel,
    required this.cardsToday,
    required this.dailyCardGoal,
    required this.lessonsToday,
    required this.bestComboToday,
    required this.streak,
    required this.streakFreezes,
    required this.streakSavedToday,
    required this.quests,
  });
}

/// Manages XP, levels, daily quests, and Lucky Chest rewards in SharedPreferences.
class EngagementService {
  static const _keyTotalXp = 'engagement_total_xp';
  static const _keyDailyDate = 'engagement_daily_date';
  static const _keyCardsToday = 'engagement_cards_today';
  static const _keyLessonsToday = 'engagement_lessons_today';
  static const _keyBestComboToday = 'engagement_best_combo_today';
  static const _keyClaimedQuests = 'engagement_claimed_quests';

  static const int dailyCardGoal = StreakService.cardsForStreak;
  static const String questDailyCardsId = 'daily_cards';
  static const String questDailyLessonId = 'daily_lesson';
  static const String questDailyComboId = 'daily_combo';

  final StreakService _streakService;

  EngagementService({StreakService? streakService})
      : _streakService = streakService ?? StreakService();

  static int levelXpRequired(int level) => 80 + (level - 1) * 40;

  static LevelProgress computeLevelProgress(int totalXp) {
    int remaining = totalXp < 0 ? 0 : totalXp;
    int level = 1;
    while (true) {
      final needed = levelXpRequired(level);
      if (remaining < needed) {
        return LevelProgress(
          level: level,
          xpIntoLevel: remaining,
          xpForNextLevel: needed,
        );
      }
      remaining -= needed;
      level++;
    }
  }

  Future<EngagementSnapshot> getSnapshot() async {
    final prefs = await SharedPreferences.getInstance();
    final daily = _readDailyCounters(prefs, _todayString());
    final totalXp = prefs.getInt(_keyTotalXp) ?? 0;

    return _assembleSnapshot(
      totalXp: totalXp,
      engagementCardsToday: daily.cardsToday,
      lessonsToday: daily.lessonsToday,
      bestComboToday: daily.bestComboToday,
      claimedQuests: daily.claimedQuests,
    );
  }

  Future<EngagementSnapshot> recordLessonCompleted({
    required int earnedXp,
    required int maxCombo,
    required int practicedCount,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final todayStr = _todayString();
    final daily = _readDailyCounters(prefs, todayStr);

    final safePracticed = practicedCount > 0 ? practicedCount : 0;
    for (int i = 0; i < safePracticed; i++) {
      await _streakService.incrementCardsToday();
    }

    final updatedCardsToday = daily.cardsToday + safePracticed;
    final updatedLessonsToday = daily.lessonsToday + 1;
    final updatedBestCombo = max(daily.bestComboToday, maxCombo);
    final baseXp = (prefs.getInt(_keyTotalXp) ?? 0) + (earnedXp > 0 ? earnedXp : 0);

    return _persistAndBuildSnapshot(
      prefs: prefs,
      todayStr: todayStr,
      baseXp: baseXp,
      engagementCardsToday: updatedCardsToday,
      lessonsToday: updatedLessonsToday,
      bestComboToday: updatedBestCombo,
      claimedQuests: daily.claimedQuests,
    );
  }

  Future<EngagementSnapshot> recordSrsSession({
    required int cardsReviewed,
    required int learnedCards,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final todayStr = _todayString();
    final daily = _readDailyCounters(prefs, todayStr);

    final safeReviewed = cardsReviewed > 0 ? cardsReviewed : 0;
    final safeLearned = learnedCards > 0 ? learnedCards : 0;
    final earnedXp = (safeReviewed * 5) + (safeLearned * 5);

    final updatedCardsToday = daily.cardsToday + safeReviewed;
    final baseXp = (prefs.getInt(_keyTotalXp) ?? 0) + earnedXp;

    return _persistAndBuildSnapshot(
      prefs: prefs,
      todayStr: todayStr,
      baseXp: baseXp,
      engagementCardsToday: updatedCardsToday,
      lessonsToday: daily.lessonsToday,
      bestComboToday: daily.bestComboToday,
      claimedQuests: daily.claimedQuests,
    );
  }

  Future<LuckyChestReward> claimLuckyChest({Random? random}) async {
    final prefs = await SharedPreferences.getInstance();
    final roll = (random ?? Random()).nextDouble();

    final LuckyChestReward reward;
    if (roll < 0.55) {
      reward = const LuckyChestReward(
        bonusXp: 15,
        grantedFreezeShield: false,
        rarityKey: 'common',
      );
    } else if (roll < 0.85) {
      reward = const LuckyChestReward(
        bonusXp: 30,
        grantedFreezeShield: false,
        rarityKey: 'rare',
      );
    } else {
      final granted = await _streakService.addStreakFreeze();
      reward = LuckyChestReward(
        bonusXp: granted ? 50 : 60,
        grantedFreezeShield: granted,
        rarityKey: 'epic',
      );
    }

    final currentXp = prefs.getInt(_keyTotalXp) ?? 0;
    await prefs.setInt(_keyTotalXp, currentXp + reward.bonusXp);
    return reward;
  }

  Future<EngagementSnapshot> _persistAndBuildSnapshot({
    required SharedPreferences prefs,
    required String todayStr,
    required int baseXp,
    required int engagementCardsToday,
    required int lessonsToday,
    required int bestComboToday,
    required Set<String> claimedQuests,
  }) async {
    final streakCardsToday = await _streakService.getCardsToday();
    final effectiveCardsToday = max(streakCardsToday, engagementCardsToday);

    final quests = _buildQuests(
      cardsToday: effectiveCardsToday,
      lessonsToday: lessonsToday,
      bestComboToday: bestComboToday,
      claimedQuests: claimedQuests,
    );

    int questBonusXp = 0;
    final updatedClaimed = Set<String>.from(claimedQuests);
    for (final quest in quests) {
      if (quest.isCompleted && !quest.claimed) {
        updatedClaimed.add(quest.id);
        questBonusXp += quest.rewardXp;
      }
    }

    final totalXp = baseXp + questBonusXp;
    await prefs.setInt(_keyTotalXp, totalXp);
    await prefs.setString(_keyDailyDate, todayStr);
    await prefs.setInt(_keyCardsToday, engagementCardsToday);
    await prefs.setInt(_keyLessonsToday, lessonsToday);
    await prefs.setInt(_keyBestComboToday, bestComboToday);
    await prefs.setStringList(_keyClaimedQuests, updatedClaimed.toList());

    return _assembleSnapshot(
      totalXp: totalXp,
      engagementCardsToday: effectiveCardsToday,
      lessonsToday: lessonsToday,
      bestComboToday: bestComboToday,
      claimedQuests: updatedClaimed,
      preloadedStreakCardsToday: streakCardsToday,
    );
  }

  Future<EngagementSnapshot> _assembleSnapshot({
    required int totalXp,
    required int engagementCardsToday,
    required int lessonsToday,
    required int bestComboToday,
    required Set<String> claimedQuests,
    int? preloadedStreakCardsToday,
  }) async {
    final streakCardsToday =
        preloadedStreakCardsToday ?? await _streakService.getCardsToday();
    final cardsToday = max(streakCardsToday, engagementCardsToday);
    final streak = await _streakService.getStreak();
    final streakFreezes = await _streakService.getStreakFreezes();
    final streakSavedToday = await _streakService.wasStreakSavedToday();
    final levelProgress = computeLevelProgress(totalXp);

    return EngagementSnapshot(
      totalXp: totalXp,
      level: levelProgress.level,
      xpIntoLevel: levelProgress.xpIntoLevel,
      xpForNextLevel: levelProgress.xpForNextLevel,
      cardsToday: cardsToday,
      dailyCardGoal: dailyCardGoal,
      lessonsToday: lessonsToday,
      bestComboToday: bestComboToday,
      streak: streak,
      streakFreezes: streakFreezes,
      streakSavedToday: streakSavedToday,
      quests: _buildQuests(
        cardsToday: cardsToday,
        lessonsToday: lessonsToday,
        bestComboToday: bestComboToday,
        claimedQuests: claimedQuests,
      ),
    );
  }

  List<DailyQuestProgress> _buildQuests({
    required int cardsToday,
    required int lessonsToday,
    required int bestComboToday,
    required Set<String> claimedQuests,
  }) {
    return [
      DailyQuestProgress(
        id: questDailyCardsId,
        current: min(cardsToday, dailyCardGoal),
        target: dailyCardGoal,
        rewardXp: 25,
        claimed: claimedQuests.contains(questDailyCardsId),
      ),
      DailyQuestProgress(
        id: questDailyLessonId,
        current: min(lessonsToday, 1),
        target: 1,
        rewardXp: 20,
        claimed: claimedQuests.contains(questDailyLessonId),
      ),
      DailyQuestProgress(
        id: questDailyComboId,
        current: min(bestComboToday, 5),
        target: 5,
        rewardXp: 15,
        claimed: claimedQuests.contains(questDailyComboId),
      ),
    ];
  }

  _DailyCounters _readDailyCounters(SharedPreferences prefs, String todayStr) {
    if (prefs.getString(_keyDailyDate) != todayStr) {
      return const _DailyCounters(
        cardsToday: 0,
        lessonsToday: 0,
        bestComboToday: 0,
        claimedQuests: {},
      );
    }
    return _DailyCounters(
      cardsToday: prefs.getInt(_keyCardsToday) ?? 0,
      lessonsToday: prefs.getInt(_keyLessonsToday) ?? 0,
      bestComboToday: prefs.getInt(_keyBestComboToday) ?? 0,
      claimedQuests: (prefs.getStringList(_keyClaimedQuests) ?? const []).toSet(),
    );
  }

  String _todayString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}

class _DailyCounters {
  final int cardsToday;
  final int lessonsToday;
  final int bestComboToday;
  final Set<String> claimedQuests;

  const _DailyCounters({
    required this.cardsToday,
    required this.lessonsToday,
    required this.bestComboToday,
    required this.claimedQuests,
  });
}

/// Riverpod notifier exposing the current [EngagementSnapshot] and actions.
class EngagementNotifier extends AsyncNotifier<EngagementSnapshot> {
  EngagementService get _service =>
      EngagementService(streakService: ref.read(streakServiceProvider));

  @override
  Future<EngagementSnapshot> build() async {
    final streakService = ref.watch(streakServiceProvider);
    return EngagementService(streakService: streakService).getSnapshot();
  }

  Future<EngagementSnapshot> recordLessonCompleted({
    required int earnedXp,
    required int maxCombo,
    required int practicedCount,
  }) async {
    final snapshot = await _service.recordLessonCompleted(
      earnedXp: earnedXp,
      maxCombo: maxCombo,
      practicedCount: practicedCount,
    );
    state = AsyncData(snapshot);
    return snapshot;
  }

  Future<EngagementSnapshot> recordSrsSession({
    required int cardsReviewed,
    required int learnedCards,
  }) async {
    final snapshot = await _service.recordSrsSession(
      cardsReviewed: cardsReviewed,
      learnedCards: learnedCards,
    );
    state = AsyncData(snapshot);
    return snapshot;
  }

  Future<LuckyChestReward> claimLuckyChest({Random? random}) async {
    final reward = await _service.claimLuckyChest(random: random);
    final snapshot = await _service.getSnapshot();
    state = AsyncData(snapshot);
    return reward;
  }
}

final engagementProvider =
    AsyncNotifierProvider<EngagementNotifier, EngagementSnapshot>(
  EngagementNotifier.new,
);
