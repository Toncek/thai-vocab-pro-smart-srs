import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/database/app_database.dart';

final srsAnalyticsServiceProvider = Provider<SrsAnalyticsService>((ref) {
  return const SrsAnalyticsService();
});

class SrsAnalyticsService {
  const SrsAnalyticsService();

  /// Calculates predicted retention probability (0.0 to 1.0)
  /// using the Ebbinghaus forgetting curve.
  double calculateRetentionProbability(int elapsedDays, int intervalDays) {
    if (elapsedDays <= 0) return 1.0;
    if (intervalDays <= 0) return 0.0;
    // R = e^(-t/S) where t is elapsed days and S is interval days
    return math.exp(-elapsedDays / intervalDays);
  }

  /// Categorizes cards into mastery tiers: New, Learning, Review, Mastered.
  Map<String, int> computeMasteryDistribution(List<CardProgressData> cards) {
    int newCards = 0;
    int learning = 0;
    int review = 0;
    int mastered = 0;

    for (final card in cards) {
      if (card.repetitions == 0 && card.interval == 0) {
        newCards++;
      } else if (card.interval < 21) {
        learning++;
      } else if (card.interval >= 21 && card.interval < 90) {
        review++;
      } else {
        mastered++;
      }
    }

    return {
      'New': newCards,
      'Learning': learning,
      'Review': review,
      'Mastered': mastered,
    };
  }

  /// Projects study streak. A simple projection mapping current streak to future.
  int projectStudyStreak(int currentStreak, int daysToProject) {
      if (currentStreak < 0) return 0;
      if (daysToProject < 0) return currentStreak;
      return currentStreak + daysToProject;
  }
  
  /// Mock mapping item IDs or items to CEFR/HSK/OBEC bands, since the real vocabulary data model doesn't explicitly store these.
  /// Here we just group them generally if such a method is required by acceptance criteria.
  Map<String, Map<String, int>> computeBandMasteryDistribution(List<CardProgressData> cards, {
    Map<int, String> cefrMapping = const {},
    Map<int, String> hskMapping = const {},
    Map<int, String> obecMapping = const {}
  }) {
      
      final Map<String, int> cefrCounts = {};
      final Map<String, int> hskCounts = {};
      final Map<String, int> obecCounts = {};
      
      for (final card in cards) {
          if (card.interval >= 21) { // consider it mastered or advanced
              
              if (cefrMapping.containsKey(card.wordId)) {
                  final band = cefrMapping[card.wordId]!;
                  cefrCounts[band] = (cefrCounts[band] ?? 0) + 1;
              }
              if (hskMapping.containsKey(card.wordId)) {
                  final band = hskMapping[card.wordId]!;
                  hskCounts[band] = (hskCounts[band] ?? 0) + 1;
              }
              if (obecMapping.containsKey(card.wordId)) {
                  final band = obecMapping[card.wordId]!;
                  obecCounts[band] = (obecCounts[band] ?? 0) + 1;
              }
          }
      }
      return {
          'CEFR': cefrCounts,
          'HSK': hskCounts,
          'OBEC': obecCounts,
      };
  }
}
