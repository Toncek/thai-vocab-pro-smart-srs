import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/services/srs_analytics_service.dart';

void main() {
  late SrsAnalyticsService analyticsService;

  setUp(() {
    analyticsService = const SrsAnalyticsService();
  });

  group('SrsAnalyticsService', () {
    test('calculateRetentionProbability returns expected values', () {
      // Elapsed 0 days -> 100%
      expect(analyticsService.calculateRetentionProbability(0, 10), 1.0);

      // Interval 0 -> 0%
      expect(analyticsService.calculateRetentionProbability(10, 0), 0.0);

      // Elapsed == Interval -> ~0.367 (1/e)
      expect(
        analyticsService.calculateRetentionProbability(10, 10),
        closeTo(0.3678, 0.001),
      );

      // Elapsed < Interval -> > 0.367
      expect(
        analyticsService.calculateRetentionProbability(2, 10),
        closeTo(0.8187, 0.001),
      );
    });

    test('computeMasteryDistribution groups cards correctly', () {
      final now = DateTime.now();

      final cards = [
        // New
        CardProgressData(
          wordId: 1,
          easeFactor: 2.5,
          interval: 0,
          repetitions: 0,
          nextReviewDate: now,
          isHidden: false,
          isSynced: true,
          lapseCount: 0,
        ),
        // Learning
        CardProgressData(
          wordId: 2,
          easeFactor: 2.5,
          interval: 1,
          repetitions: 1,
          nextReviewDate: now,
          isHidden: false,
          isSynced: true,
          lapseCount: 0,
        ),
        CardProgressData(
          wordId: 3,
          easeFactor: 2.5,
          interval: 20,
          repetitions: 2,
          nextReviewDate: now,
          isHidden: false,
          isSynced: true,
          lapseCount: 0,
        ),
        // Review
        CardProgressData(
          wordId: 4,
          easeFactor: 2.5,
          interval: 21,
          repetitions: 3,
          nextReviewDate: now,
          isHidden: false,
          isSynced: true,
          lapseCount: 0,
        ),
        CardProgressData(
          wordId: 5,
          easeFactor: 2.5,
          interval: 89,
          repetitions: 5,
          nextReviewDate: now,
          isHidden: false,
          isSynced: true,
          lapseCount: 0,
        ),
        // Mastered
        CardProgressData(
          wordId: 6,
          easeFactor: 2.5,
          interval: 90,
          repetitions: 6,
          nextReviewDate: now,
          isHidden: false,
          isSynced: true,
          lapseCount: 0,
        ),
      ];

      final distribution = analyticsService.computeMasteryDistribution(cards);

      expect(distribution['New'], 1);
      expect(distribution['Learning'], 2);
      expect(distribution['Review'], 2);
      expect(distribution['Mastered'], 1);
    });

    test('projectStudyStreak returns projected streaks', () {
      expect(analyticsService.projectStudyStreak(5, 5), 10);
      expect(analyticsService.projectStudyStreak(0, 10), 10);
      expect(analyticsService.projectStudyStreak(10, 0), 10);
      expect(analyticsService.projectStudyStreak(-1, 5), 0);
    });

    test('computeBandMasteryDistribution computes bands', () {
      final now = DateTime.now();
      final cards = [
        CardProgressData(
            wordId: 1,
            easeFactor: 2.5,
            interval: 25,
            repetitions: 3,
            nextReviewDate: now,
            isHidden: false,
            isSynced: true,
            lapseCount: 0),
        CardProgressData(
            wordId: 2,
            easeFactor: 2.5,
            interval: 30,
            repetitions: 4,
            nextReviewDate: now,
            isHidden: false,
            isSynced: true,
            lapseCount: 0),
        CardProgressData(
            wordId: 3,
            easeFactor: 2.5,
            interval: 5,
            repetitions: 1,
            nextReviewDate: now,
            isHidden: false,
            isSynced: true,
            lapseCount: 0), // not mastered enough
      ];

      final res = analyticsService.computeBandMasteryDistribution(cards,
          cefrMapping: {1: 'A1', 2: 'A2', 3: 'B1'},
          hskMapping: {1: 'HSK1', 2: 'HSK2'},
          obecMapping: {1: 'Grade1'});

      expect(res['CEFR']?['A1'], 1);
      expect(res['CEFR']?['A2'], 1);
      expect(res['CEFR']?['B1'], null); // because interval < 21

      expect(res['HSK']?['HSK1'], 1);
      expect(res['HSK']?['HSK2'], 1);

      expect(res['OBEC']?['Grade1'], 1);
    });
  });
}
