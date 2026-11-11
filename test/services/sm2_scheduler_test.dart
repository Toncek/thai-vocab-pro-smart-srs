import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/services/sm2_scheduler.dart';

void main() {
  group('Sm2Scheduler', () {
    late Sm2Scheduler scheduler;
    final now = DateTime(2023, 10, 10);

    setUp(() {
      scheduler = const Sm2Scheduler();
    });

    test('Initial item with Good rating sets repetition to 1 and interval to 1',
        () {
      final initialItem = ReviewItem(
        repetitionNumber: 0,
        easeFactor: 2.5,
        intervalDays: 0,
        nextReviewDate: now,
        lapseCount: 0,
      );

      final nextItem = scheduler
          .calculateNextReview(initialItem, ReviewRating.good, now: now);

      expect(nextItem.repetitionNumber, 1);
      expect(nextItem.intervalDays, 1);
      expect(nextItem.easeFactor,
          2.5); // q=4: EF = 2.5 + (0.1 - (1) * (0.08 + (1) * 0.02)) = 2.5
      expect(nextItem.nextReviewDate, now.add(const Duration(days: 1)));
      expect(nextItem.lapseCount, 0);
    });

    test('Second Good rating sets repetition to 2 and interval to 6', () {
      final item = ReviewItem(
        repetitionNumber: 1,
        easeFactor: 2.5,
        intervalDays: 1,
        nextReviewDate: now,
        lapseCount: 0,
      );

      final nextItem =
          scheduler.calculateNextReview(item, ReviewRating.good, now: now);

      expect(nextItem.repetitionNumber, 2);
      expect(nextItem.intervalDays, 6);
      expect(nextItem.easeFactor, 2.5);
      expect(nextItem.nextReviewDate, now.add(const Duration(days: 6)));
    });

    test('Third Good rating multiplies previous interval by ease factor', () {
      final item = ReviewItem(
        repetitionNumber: 2,
        easeFactor: 2.5,
        intervalDays: 6,
        nextReviewDate: now,
        lapseCount: 0,
      );

      final nextItem =
          scheduler.calculateNextReview(item, ReviewRating.good, now: now);

      expect(nextItem.repetitionNumber, 3);
      expect(nextItem.intervalDays, (6 * 2.5).round()); // 15
      expect(nextItem.easeFactor, 2.5);
      expect(nextItem.nextReviewDate, now.add(const Duration(days: 15)));
    });

    test('Easy rating increases ease factor', () {
      final item = ReviewItem(
        repetitionNumber: 1,
        easeFactor: 2.5,
        intervalDays: 1,
        nextReviewDate: now,
        lapseCount: 0,
      );

      final nextItem =
          scheduler.calculateNextReview(item, ReviewRating.easy, now: now);

      // q = 5 -> EF + (0.1 - 0) = 2.6
      expect(nextItem.easeFactor, moreOrLessEquals(2.6, epsilon: 0.001));
    });

    test('Hard rating decreases ease factor', () {
      final item = ReviewItem(
        repetitionNumber: 1,
        easeFactor: 2.5,
        intervalDays: 1,
        nextReviewDate: now,
        lapseCount: 0,
      );

      final nextItem =
          scheduler.calculateNextReview(item, ReviewRating.hard, now: now);

      // q = 3 -> EF + (0.1 - 2 * (0.08 + 2 * 0.02)) -> EF + (0.1 - 2 * 0.12) -> EF - 0.14 = 2.36
      expect(nextItem.easeFactor, moreOrLessEquals(2.36, epsilon: 0.001));
    });

    test('Ease factor never goes below 1.3', () {
      final item = ReviewItem(
        repetitionNumber: 1,
        easeFactor: 1.3,
        intervalDays: 1,
        nextReviewDate: now,
        lapseCount: 0,
      );

      final nextItem =
          scheduler.calculateNextReview(item, ReviewRating.again, now: now);

      // Even with lowest rating q=0, which would normally drop EF by 0.8
      expect(nextItem.easeFactor, 1.3);
    });

    test(
        'Again rating resets repetition, sets interval to 1, drops ease factor, increments lapse count',
        () {
      final item = ReviewItem(
        repetitionNumber: 5,
        easeFactor: 2.5,
        intervalDays: 20,
        nextReviewDate: now,
        lapseCount: 0,
      );

      final nextItem =
          scheduler.calculateNextReview(item, ReviewRating.again, now: now);

      expect(nextItem.repetitionNumber, 0);
      expect(nextItem.intervalDays, 1);
      expect(nextItem.lapseCount, 1);

      // q=0 -> EF + (0.1 - 5 * (0.08 + 5 * 0.02)) = EF + (0.1 - 5 * 0.18) = EF - 0.8 = 1.7
      expect(nextItem.easeFactor, moreOrLessEquals(1.7, epsilon: 0.001));
    });

    test('Recovery from lapse continues normally for next Good rating', () {
      // First, lapse happens
      final lapsedItem = ReviewItem(
        repetitionNumber: 0,
        easeFactor: 1.7,
        intervalDays: 1,
        nextReviewDate: now,
        lapseCount: 1,
      );

      // Then user rates Good on the recovery repetition
      final recoveredItem = scheduler
          .calculateNextReview(lapsedItem, ReviewRating.good, now: now);

      expect(recoveredItem.repetitionNumber, 1);
      expect(recoveredItem.intervalDays, 1);
      expect(recoveredItem.lapseCount, 1); // Lapse count preserved
      expect(recoveredItem.easeFactor, 1.7); // q=4 so EF unchanged
    });
  });
}
