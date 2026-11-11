import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';

void main() {
  group('VocabRepository Helper Functions', () {
    final now = DateTime(2025, 1, 1, 12, 0, 0);

    test('isNewCard returns true for null progress', () {
      expect(isNewCard(null), isTrue);
    });

    test('isNewCard returns true when lastRating is null', () {
      final p = CardProgressData(
        wordId: 1,
        easeFactor: 2.5,
        interval: 7, // Even with interval >= 7, lastRating == null means new
        repetitions: 0,
        nextReviewDate: now,
        isHidden: false,
        lastRating: null,
        isSynced: false,
        lapseCount: 0,
      );
      expect(isNewCard(p), isTrue);
      expect(isLearningCard(p), isFalse);
      expect(isLearnedCard(p), isFalse);
      expect(isDueCard(p, now), isFalse);
    });

    test('isLearningCard returns true when not new and interval < 7', () {
      final p0 = CardProgressData(
        wordId: 1,
        easeFactor: 2.5,
        interval: 0,
        repetitions: 1,
        nextReviewDate: now,
        isHidden: false,
        lastRating: 2,
        isSynced: false,
        lapseCount: 0,
      );
      final p6 = CardProgressData(
        wordId: 1,
        easeFactor: 2.5,
        interval: 6,
        repetitions: 1,
        nextReviewDate: now,
        isHidden: false,
        lastRating: 3,
        isSynced: false,
        lapseCount: 0,
      );

      expect(isLearningCard(p0), isTrue);
      expect(isLearnedCard(p0), isFalse);
      expect(isNewCard(p0), isFalse);

      expect(isLearningCard(p6), isTrue);
      expect(isLearnedCard(p6), isFalse);
      expect(isNewCard(p6), isFalse);
    });

    test('isLearnedCard returns true when not new and interval >= 7', () {
      final p7 = CardProgressData(
        wordId: 1,
        easeFactor: 2.5,
        interval: 7,
        repetitions: 1,
        nextReviewDate: now,
        isHidden: false,
        lastRating: 3,
        isSynced: false,
        lapseCount: 0,
      );
      final p100 = CardProgressData(
        wordId: 1,
        easeFactor: 2.5,
        interval: 100,
        repetitions: 1,
        nextReviewDate: now,
        isHidden: false,
        lastRating: 4,
        isSynced: false,
        lapseCount: 0,
      );

      expect(isLearnedCard(p7), isTrue);
      expect(isLearningCard(p7), isFalse);
      expect(isNewCard(p7), isFalse);

      expect(isLearnedCard(p100), isTrue);
      expect(isLearningCard(p100), isFalse);
      expect(isNewCard(p100), isFalse);
    });

    test('isDueCard returns true when not new and nextReviewDate is <= now',
        () {
      final due = CardProgressData(
        wordId: 1,
        easeFactor: 2.5,
        interval: 3,
        repetitions: 1,
        nextReviewDate: now.subtract(const Duration(seconds: 1)),
        isHidden: false,
        lastRating: 3,
        isSynced: false,
        lapseCount: 0,
      );
      final exactDue = CardProgressData(
        wordId: 1,
        easeFactor: 2.5,
        interval: 3,
        repetitions: 1,
        nextReviewDate: now,
        isHidden: false,
        lastRating: 3,
        isSynced: false,
        lapseCount: 0,
      );
      final notDue = CardProgressData(
        wordId: 1,
        easeFactor: 2.5,
        interval: 3,
        repetitions: 1,
        nextReviewDate: now.add(const Duration(seconds: 1)),
        isHidden: false,
        lastRating: 3,
        isSynced: false,
        lapseCount: 0,
      );

      expect(isDueCard(due, now), isTrue);
      expect(isDueCard(exactDue, now), isTrue);
      expect(isDueCard(notDue, now), isFalse);
    });
  });
}
