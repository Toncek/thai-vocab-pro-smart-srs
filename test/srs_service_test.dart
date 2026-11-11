import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/services/srs_service.dart';

double _easeAfterRating(double ease, int rating) {
  final q = 4 - rating;
  final delta = 0.1 - q * (0.08 + q * 0.02);
  return math.max(1.3, ease + delta);
}

void main() {
  const svc = SrsService();
  final base = DateTime.utc(2026, 4, 6, 12);

  CardProgressData seed({
    int repetitions = 0,
    int interval = 1,
    double easeFactor = 2.5,
  }) {
    return CardProgressData(
      wordId: 1,
      easeFactor: easeFactor,
      interval: interval,
      repetitions: repetitions,
      nextReviewDate: base,
      isHidden: false,
      lastRating: null,
      isSynced: true,
      lapseCount: 0,
    );
  }

  group('interval progression (rating 4)', () {
    test('first success: repetitions 1, interval 1', () {
      final a = svc.review(seed(), 4, now: base);
      expect(a.repetitions, 1);
      expect(a.interval, 1);
      expect(a.nextReviewDate, base.add(const Duration(days: 1)));
    });

    test('second success: repetitions 2, interval 8 (6 * 1.3)', () {
      final afterFirst = svc.review(seed(), 4, now: base);
      final b = svc.review(afterFirst, 4, now: base);
      expect(b.repetitions, 2);
      expect(b.interval, 8); // 6 * 1.3
      expect(b.nextReviewDate, base.add(const Duration(days: 8)));
    });

    test(
        'third success: interval = round(round(previous interval * new ease) * 1.3)',
        () {
      final s0 = seed();
      final s1 = svc.review(s0, 4, now: base);
      final s2 = svc.review(s1, 4, now: base);
      final easeAfterReview = _easeAfterRating(s2.easeFactor, 4);
      // Previous interval was 8. It gets multiplied by easeAfterReview, rounded, then * 1.3, rounded.
      final expectedBase = (8 * easeAfterReview).round();
      final expected = (expectedBase * 1.3).round();
      final s3 = svc.review(s2, 4, now: base);
      expect(s3.repetitions, 3);
      expect(s3.interval, expected);
      expect(s3.nextReviewDate, base.add(Duration(days: expected)));
    });
  });

  group('failure / lapse', () {
    test('rating 0 resets repetitions and interval for same-day review', () {
      final progressed =
          svc.review(svc.review(seed(), 4, now: base), 4, now: base);
      final lapse = svc.review(progressed, 0, now: base);
      expect(lapse.repetitions, 0);
      expect(lapse.interval, 0);
      expect(lapse.nextReviewDate, base.add(const Duration(minutes: 1)));
    });

    test('rating 2 on learning card keeps it in short-term queue', () {
      final hard = svc.review(seed(repetitions: 0, interval: 0), 2, now: base);
      expect(hard.repetitions, 0);
      expect(hard.interval, 0);
      expect(hard.nextReviewDate, base.add(const Duration(minutes: 10)));
    });

    test('rating 2 on learned card increases interval by 1.2x', () {
      final hard = svc.review(seed(repetitions: 3, interval: 10), 2, now: base);
      expect(hard.repetitions, 4);
      expect(hard.interval, 12);
      expect(hard.nextReviewDate, base.add(const Duration(days: 12)));
    });
  });

  group('ease factor changes', () {
    test('rating 4 increases ease factor', () {
      final initial = seed();
      final review = svc.review(initial, 4, now: base);
      expect(review.easeFactor, greaterThan(initial.easeFactor));
    });

    test('rating 0 decreases ease factor', () {
      final initial = seed();
      final review = svc.review(initial, 0, now: base);
      expect(review.easeFactor, lessThan(initial.easeFactor));
    });

    test('rating 2 decreases ease factor more than rating 3', () {
      final initial = seed();
      final r2 = svc.review(initial, 2, now: base);
      final r3 = svc.review(initial, 3, now: base);
      expect(r2.easeFactor, lessThan(r3.easeFactor));
    });
  });

  group('learning steps', () {
    test('interval correctly moves from 0 to 1', () {
      final a = svc.review(seed(repetitions: 0, interval: 0), 3, now: base);
      expect(a.repetitions, 1);
      expect(a.interval, 1); // Moves to 1 after first OK
    });
  });
}
