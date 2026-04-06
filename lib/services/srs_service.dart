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

    final int newReps;
    final int newInterval;

    if (rating < 2) {
      newReps = 0;
      newInterval = 1;
    } else {
      newReps = current.repetitions + 1;
      if (newReps == 1) {
        newInterval = 1;
      } else if (newReps == 2) {
        newInterval = 6;
      } else {
        newInterval = (current.interval * newEase).round();
      }
    }

    return CardProgressData(
      wordId: current.wordId,
      easeFactor: newEase,
      interval: newInterval,
      repetitions: newReps,
      nextReviewDate: clock.add(Duration(days: newInterval)),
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
