import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:thai_vocab_pro/data/database/app_database.dart';
import 'package:thai_vocab_pro/services/srs_service.dart';

double _easeAfterRating(double ease, int rating) {
  final q = 4 - rating;
  final delta = 0.1 - q * (0.08 + q * 0.02);
  return math.max(1.3, ease + delta);
}

void main() {
  final svc = SrsService();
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
    );
  }

  group('interval progression (rating 4)', () {
    test('first success: repetitions 1, interval 1', () {
      final a = svc.review(seed(), 4, now: base);
      expect(a.repetitions, 1);
      expect(a.interval, 1);
      expect(a.nextReviewDate, base.add(const Duration(days: 1)));
    });

    test('second success: repetitions 2, interval 6', () {
      final afterFirst = svc.review(seed(), 4, now: base);
      final b = svc.review(afterFirst, 4, now: base);
      expect(b.repetitions, 2);
      expect(b.interval, 6);
      expect(b.nextReviewDate, base.add(const Duration(days: 6)));
    });

    test('third success: interval = round(previous interval * new ease)', () {
      final s0 = seed();
      final s1 = svc.review(s0, 4, now: base);
      final s2 = svc.review(s1, 4, now: base);
      final easeAfterReview = _easeAfterRating(s2.easeFactor, 4);
      final expected = (6 * easeAfterReview).round();
      final s3 = svc.review(s2, 4, now: base);
      expect(s3.repetitions, 3);
      expect(s3.interval, expected);
      expect(s3.nextReviewDate, base.add(Duration(days: expected)));
    });
  });

  group('failure / lapse', () {
    test('rating 0 resets repetitions and interval for same-day review', () {
      final progressed = svc.review(svc.review(seed(), 4, now: base), 4, now: base);
      final lapse = svc.review(progressed, 0, now: base);
      expect(lapse.repetitions, 0);
      expect(lapse.interval, 0);
      expect(lapse.nextReviewDate, base.add(const Duration(minutes: 1)));
    });

    test('rating 1 resets repetitions and interval for same-day review', () {
      final lapse = svc.review(seed(repetitions: 2, interval: 6), 1, now: base);
      expect(lapse.repetitions, 0);
      expect(lapse.interval, 0);
      expect(lapse.nextReviewDate, base.add(const Duration(minutes: 5)));
    });

    test('rating 2 on learning card keeps it in short-term queue', () {
      final hard = svc.review(seed(repetitions: 0, interval: 0), 2, now: base);
      expect(hard.repetitions, 0);
      expect(hard.interval, 0);
      expect(hard.nextReviewDate, base.add(const Duration(minutes: 10)));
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
