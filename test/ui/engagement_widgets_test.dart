import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/services/engagement_service.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/sound_effects_service.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/widgets/daily_momentum_card.dart';
import 'package:thajcina/ui/widgets/victory_summary_widget.dart';
import 'package:thajcina/utils/language_helper.dart';

class _TestLanguageNotifier extends LanguageNotifier {
  final String _lang;
  _TestLanguageNotifier(this._lang);

  @override
  String build() => _lang;
}

class _NoOpSoundEffectsService extends SoundEffectsService {
  _NoOpSoundEffectsService(super.ref);

  @override
  void playCorrect({int combo = 1}) {}

  @override
  void playWrong() {}

  @override
  void playVictory() {}

  @override
  void playComboMilestone() {}

  @override
  void playChestOpen() {}
}

class _FakeEngagementNotifier extends EngagementNotifier {
  final EngagementSnapshot _initialSnapshot;
  final LuckyChestReward _chestReward;
  int chestClaims = 0;

  _FakeEngagementNotifier(
    this._initialSnapshot, {
    LuckyChestReward chestReward = const LuckyChestReward(
      bonusXp: 50,
      grantedFreezeShield: true,
      rarityKey: 'epic',
    ),
  }) : _chestReward = chestReward;

  @override
  Future<EngagementSnapshot> build() async => _initialSnapshot;

  @override
  Future<LuckyChestReward> claimLuckyChest({Random? random}) async {
    chestClaims++;
    return _chestReward;
  }
}

EngagementSnapshot _sampleSnapshot() => const EngagementSnapshot(
      totalXp: 250,
      level: 3,
      xpIntoLevel: 50,
      xpForNextLevel: 160,
      cardsToday: 4,
      dailyCardGoal: 10,
      lessonsToday: 1,
      bestComboToday: 6,
      streak: 4,
      streakFreezes: 1,
      streakSavedToday: true,
      quests: [
        DailyQuestProgress(
          id: EngagementService.questDailyCardsId,
          current: 4,
          target: 10,
          rewardXp: 25,
          claimed: false,
        ),
        DailyQuestProgress(
          id: EngagementService.questDailyLessonId,
          current: 1,
          target: 1,
          rewardXp: 20,
          claimed: true,
        ),
        DailyQuestProgress(
          id: EngagementService.questDailyComboId,
          current: 5,
          target: 5,
          rewardXp: 15,
          claimed: true,
        ),
      ],
    );

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Engagement widgets 360x640 layout & interactions', () {
    testWidgets(
        'DailyMomentumCard renders Level, Rank, Daily Goal, and Daily Quests with zero RenderFlex overflow',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final snap = _sampleSnapshot();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            languageProvider.overrideWith(() => _TestLanguageNotifier('en')),
            engagementProvider
                .overrideWith(() => _FakeEngagementNotifier(snap)),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: DailyMomentumCard(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        find.text(
            '${AppTexts.levelLabel('en', 3)} · ${AppTexts.levelRankTitle('en', 3)}'),
        findsOneWidget,
      );
      expect(
        find.text(AppTexts.dailyGoalProgress('en', 4, 10)),
        findsOneWidget,
      );
      expect(find.text(AppTexts.dailyQuestsTitle('en')), findsOneWidget);
      expect(find.textContaining(AppTexts.questDailyCards('en')), findsOneWidget);
      expect(find.textContaining(AppTexts.questDailyLesson('en')), findsOneWidget);
      expect(find.textContaining(AppTexts.questDailyCombo('en')), findsOneWidget);
    });

    testWidgets(
        'VictorySummaryWidget renders stats, opens Lucky Chest, and triggers Next Lesson at 360x640 with zero overflow',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final fakeEngagement = _FakeEngagementNotifier(_sampleSnapshot());
      int nextLessonTaps = 0;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            languageProvider.overrideWith(() => _TestLanguageNotifier('en')),
            engagementProvider.overrideWith(() => fakeEngagement),
            soundEffectsServiceProvider
                .overrideWith((ref) => _NoOpSoundEffectsService(ref)),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: VictorySummaryWidget(
                xp: 85,
                streak: 4,
                maxStreak: 6,
                accuracyPercent: 92,
                onContinue: () {},
                onNextLesson: () => nextLessonTaps++,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('+85'), findsOneWidget);
      expect(find.text('6×'), findsOneWidget);
      expect(find.text('92%'), findsOneWidget);

      final chestFinder = find.byKey(const Key('victory_lucky_chest'));
      expect(chestFinder, findsOneWidget);
      await tester.ensureVisible(chestFinder);
      await tester.tap(chestFinder);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(fakeEngagement.chestClaims, 1);
      expect(
        find.text(AppTexts.luckyChestOpenedShield('en', 50)),
        findsOneWidget,
      );

      final nextBtnFinder = find.byKey(const Key('victory_next_lesson_btn'));
      expect(nextBtnFinder, findsOneWidget);
      await tester.ensureVisible(nextBtnFinder);
      await tester.tap(nextBtnFinder);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(nextLessonTaps, 1);
    });
  });

  group('AppTexts engagement English localization sanity', () {
    test('all new AppTexts engagement strings for en contain zero Slovak/Czech words',
        () {
      const forbiddenWords = [
        'úroveň',
        'štít',
        'truhlica',
        'lekcia',
        'úlohy',
        'cieľ',
      ];

      final englishStrings = <String>[
        AppTexts.levelRankTitle('en', 1),
        AppTexts.levelRankTitle('en', 3),
        AppTexts.levelRankTitle('en', 6),
        AppTexts.levelRankTitle('en', 10),
        AppTexts.levelRankTitle('en', 15),
        AppTexts.levelLabel('en', 1),
        AppTexts.xpToNextLevel('en', 30, 2),
        AppTexts.dailyGoalProgress('en', 4, 10),
        AppTexts.dailyGoalDone('en'),
        AppTexts.streakFreezeCount('en', 2),
        AppTexts.streakSavedByShield('en'),
        AppTexts.dailyQuestsTitle('en'),
        AppTexts.questDailyCards('en'),
        AppTexts.questDailyLesson('en'),
        AppTexts.questDailyCombo('en'),
        AppTexts.comboFeverBanner('en', 5, 10),
        AppTexts.earnedXpLabel('en'),
        AppTexts.bestComboLabel('en'),
        AppTexts.accuracyLabel('en'),
        AppTexts.luckyChestTitle('en'),
        AppTexts.luckyChestTapToOpen('en'),
        AppTexts.luckyChestOpenedXp('en', 15),
        AppTexts.luckyChestOpenedShield('en', 50),
        AppTexts.nextLessonButton('en'),
      ];

      for (final text in englishStrings) {
        final lower = text.toLowerCase();
        for (final forbidden in forbiddenWords) {
          expect(
            lower.contains(forbidden),
            isFalse,
            reason: 'Found "$forbidden" in English string "$text"',
          );
        }
      }
    });
  });
}
