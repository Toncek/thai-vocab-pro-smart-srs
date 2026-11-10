class SyncCardRecord {
  final String id;
  final String word;
  final int repetition;
  final double easeFactor;
  final int intervalDays;
  final DateTime lastReviewedAt;

  const SyncCardRecord({
    required this.id,
    required this.word,
    required this.repetition,
    required this.easeFactor,
    required this.intervalDays,
    required this.lastReviewedAt,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SyncCardRecord &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          word == other.word &&
          repetition == other.repetition &&
          easeFactor == other.easeFactor &&
          intervalDays == other.intervalDays &&
          lastReviewedAt == other.lastReviewedAt;

  @override
  int get hashCode =>
      id.hashCode ^
      word.hashCode ^
      repetition.hashCode ^
      easeFactor.hashCode ^
      intervalDays.hashCode ^
      lastReviewedAt.hashCode;
}

class SyncReconciliationResult {
  final List<SyncCardRecord> mergedCards;
  final int updatedCount;
  final int conflictCount;

  const SyncReconciliationResult({
    required this.mergedCards,
    required this.updatedCount,
    required this.conflictCount,
  });
}

class DeckSyncService {
  const DeckSyncService();

  SyncReconciliationResult reconcileCards(
    List<SyncCardRecord> localCards,
    List<SyncCardRecord> incomingCards,
  ) {
    int updatedCount = 0;
    int conflictCount = 0;

    final Map<String, SyncCardRecord> mergedMap = {
      for (final card in localCards) card.id: card
    };

    for (final incoming in incomingCards) {
      final local = mergedMap[incoming.id];

      if (local == null) {
        // New card from remote
        mergedMap[incoming.id] = incoming;
        updatedCount++;
      } else if (local != incoming) {
        // Conflict
        conflictCount++;
        
        bool incomingWins = false;
        
        if (incoming.repetition > local.repetition) {
          incomingWins = true;
        } else if (incoming.repetition == local.repetition) {
          if (incoming.lastReviewedAt.isAfter(local.lastReviewedAt)) {
            incomingWins = true;
          }
        }

        if (incomingWins) {
          mergedMap[incoming.id] = incoming;
          updatedCount++;
        }
      }
    }

    return SyncReconciliationResult(
      mergedCards: mergedMap.values.toList(),
      updatedCount: updatedCount,
      conflictCount: conflictCount,
    );
  }
}
