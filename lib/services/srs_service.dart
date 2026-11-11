import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/database/app_database.dart';

final srsServiceProvider = Provider<SrsService>((ref) {
  return const SrsService();
});

/// SM-2–style scheduling with discrete quality ratings 0–4.
class SrsService {
  const SrsService();

  /// Applies one review and returns new [CardProgressData].
  ///
  /// [rating]: 0 Znovu, 2 Náročné, 3 OK, 4 Ľahké.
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

    if (rating == 0) {
      // Znovu. Reset into learning/relearning.
      newReps = 0;
      newInterval = 0;
      // Requeue in 1 min
      newNextReviewDate = clock.add(const Duration(minutes: 1));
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
      if (rating == 4) {
        newInterval = (newInterval * 1.3).round();
      }
      newNextReviewDate = clock.add(Duration(days: newInterval));
    }

    final bool isLapse = rating == 0 || (rating == 2 && current.interval >= 7);
    final int newLapseCount =
        isLapse ? current.lapseCount + 1 : current.lapseCount;

    return CardProgressData(
      wordId: current.wordId,
      easeFactor: newEase,
      interval: newInterval,
      repetitions: newReps,
      nextReviewDate: newNextReviewDate,
      isHidden: current.isHidden,
      lastRating: rating,
      isSynced: false,
      lapseCount: newLapseCount,
      lastReviewedAt: clock,
    );
  }

  /// Applies one review to a [SentenceProgressData] using the same canonical scheduling policy.
  SentenceProgressData reviewSentence(
    SentenceProgressData current,
    int rating, {
    DateTime? now,
  }) {
    final cardEquivalent = CardProgressData(
      wordId: current.sentenceId,
      easeFactor: current.easeFactor,
      interval: current.interval,
      repetitions: current.repetitions,
      nextReviewDate: current.nextReviewDate,
      isHidden: current.isHidden,
      lastRating: current.lastRating,
      isSynced: false,
      lapseCount: current.lapseCount,
      lastReviewedAt: current.lastReviewedAt,
    );
    final reviewed = review(cardEquivalent, rating, now: now);
    return SentenceProgressData(
      sentenceId: current.sentenceId,
      easeFactor: reviewed.easeFactor,
      interval: reviewed.interval,
      repetitions: reviewed.repetitions,
      nextReviewDate: reviewed.nextReviewDate,
      isHidden: reviewed.isHidden,
      lastRating: reviewed.lastRating,
      lapseCount: reviewed.lapseCount,
      lastReviewedAt: reviewed.lastReviewedAt,
    );
  }

  double _nextEaseFactor(double easeFactor, int rating) {
    final q = 4 - rating;
    final delta = 0.1 - q * (0.08 + q * 0.02);
    return math.max(1.3, easeFactor + delta);
  }
}
