import 'dart:math' as math;

enum ReviewRating { again, hard, good, easy }

class ReviewItem {
  final int repetitionNumber;
  final double easeFactor;
  final int intervalDays;
  final DateTime nextReviewDate;
  final int lapseCount;

  const ReviewItem({
    required this.repetitionNumber,
    required this.easeFactor,
    required this.intervalDays,
    required this.nextReviewDate,
    required this.lapseCount,
  });

  ReviewItem copyWith({
    int? repetitionNumber,
    double? easeFactor,
    int? intervalDays,
    DateTime? nextReviewDate,
    int? lapseCount,
  }) {
    return ReviewItem(
      repetitionNumber: repetitionNumber ?? this.repetitionNumber,
      easeFactor: easeFactor ?? this.easeFactor,
      intervalDays: intervalDays ?? this.intervalDays,
      nextReviewDate: nextReviewDate ?? this.nextReviewDate,
      lapseCount: lapseCount ?? this.lapseCount,
    );
  }
}

class Sm2Scheduler {
  const Sm2Scheduler();

  ReviewItem calculateNextReview(ReviewItem item, ReviewRating rating,
      {DateTime? now}) {
    now ??= DateTime.now();

    int q;
    switch (rating) {
      case ReviewRating.again:
        q = 0;
        break;
      case ReviewRating.hard:
        q = 3;
        break;
      case ReviewRating.good:
        q = 4;
        break;
      case ReviewRating.easy:
        q = 5;
        break;
    }

    double newEaseFactor =
        item.easeFactor + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02));
    newEaseFactor = math.max(1.3, newEaseFactor);

    int newRepetitionNumber;
    int newIntervalDays;
    int newLapseCount = item.lapseCount;

    if (q < 3) {
      // Again
      newRepetitionNumber = 0;
      newIntervalDays = 1;
      newLapseCount += 1;
    } else {
      // Hard, Good, Easy
      newRepetitionNumber = item.repetitionNumber + 1;

      if (newRepetitionNumber == 1) {
        newIntervalDays = 1;
      } else if (newRepetitionNumber == 2) {
        newIntervalDays = 6;
      } else {
        newIntervalDays = (item.intervalDays * item.easeFactor).round();
      }
    }

    DateTime newNextReviewDate = now.add(Duration(days: newIntervalDays));

    return ReviewItem(
      repetitionNumber: newRepetitionNumber,
      easeFactor: newEaseFactor,
      intervalDays: newIntervalDays,
      nextReviewDate: newNextReviewDate,
      lapseCount: newLapseCount,
    );
  }
}
