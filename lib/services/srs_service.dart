import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thai_vocab_pro/data/database/app_database.dart';

final srsServiceProvider = Provider<SrsService>((ref) {
  return const SrsService();
});

/// SM-2–style scheduling with discrete quality ratings 0–4.
class SrsService {
  const SrsService();

  /// Applies one review and returns new [CardProgressData].
  ///
  /// [rating]: 0 Blackout, 1 Wrong, 2 Hard, 3 Good, 4 Easy.
  /// [now] defaults to [DateTime.now]; inject in tests.
  CardProgressData review(
    CardProgressData current,
    int rating, {
    DateTime? now,
  }) {
    final clock = now ?? DateTime.now();
    final newEase = _nextEaseFactor(current.easeFactor, rating);

    int newReps = current.repetitions;
    int newInterval = current.interval;
    DateTime newNextReviewDate = current.nextReviewDate;

    if (rating < 2) {
      // Znovu / Blackout or Wrong. Reset into learning/relearning.
      newReps = 0;
      newInterval = 0;
      // Requeue in 1 min for 0, 5 mins for 1
      final minutes = rating == 0 ? 1 : 5;
      newNextReviewDate = clock.add(Duration(minutes: minutes));
    } else if (rating == 2) {
      // Náročné / Hard.
      if (current.repetitions == 0) {
        // Still in learning, keep it in short-term queue
        newReps = 0;
        newInterval = 0;
        newNextReviewDate = clock.add(const Duration(minutes: 10));
      } else {
        // Already learned/learning, just increase interval a bit
        newReps = current.repetitions + 1;
        newInterval = math.max(1, (current.interval * 1.2).round());
        newNextReviewDate = clock.add(Duration(days: newInterval));
      }
    } else {
      // OK or Easy
      newReps = current.repetitions + 1;
      if (newReps == 1) {
        newInterval = 1;
      } else if (newReps == 2) {
        newInterval = 6;
      } else {
        newInterval = (current.interval * newEase).round();
      }
      newNextReviewDate = clock.add(Duration(days: newInterval));
    }

    return CardProgressData(
      wordId: current.wordId,
      easeFactor: newEase,
      interval: newInterval,
      repetitions: newReps,
      nextReviewDate: newNextReviewDate,
      isHidden: current.isHidden,
      lastRating: rating,
      isSynced: false,
    );
  }

  double _nextEaseFactor(double easeFactor, int rating) {
    final q = 4 - rating;
    final delta = 0.1 - q * (0.08 + q * 0.02);
    return math.max(1.3, easeFactor + delta);
  }
}
