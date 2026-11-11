import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/services/deck_sync_service.dart';

void main() {
  group('DeckSyncService', () {
    late DeckSyncService service;
    final now = DateTime(2023, 1, 1, 12, 0, 0);

    setUp(() {
      service = const DeckSyncService();
    });

    test('reconcileCards adds new incoming cards', () {
      final localCards = <SyncCardRecord>[];
      final incomingCards = [
        SyncCardRecord(
          id: '1',
          word: 'apple',
          repetition: 1,
          easeFactor: 2.5,
          intervalDays: 1,
          lastReviewedAt: now,
        ),
      ];

      final result = service.reconcileCards(localCards, incomingCards);

      expect(result.updatedCount, 1);
      expect(result.conflictCount, 0);
      expect(result.mergedCards.length, 1);
      expect(result.mergedCards.first.id, '1');
    });

    test('reconcileCards ignores identical duplicates', () {
      final card = SyncCardRecord(
        id: '1',
        word: 'apple',
        repetition: 1,
        easeFactor: 2.5,
        intervalDays: 1,
        lastReviewedAt: now,
      );

      final result = service.reconcileCards([card], [card]);

      expect(result.updatedCount, 0);
      expect(result.conflictCount, 0);
      expect(result.mergedCards.length, 1);
      expect(result.mergedCards.first, card);
    });

    test('reconcileCards incoming wins by higher repetition', () {
      final local = SyncCardRecord(
        id: '1',
        word: 'apple',
        repetition: 1,
        easeFactor: 2.5,
        intervalDays: 1,
        lastReviewedAt: now,
      );
      final incoming = SyncCardRecord(
        id: '1',
        word: 'apple',
        repetition: 2,
        easeFactor: 2.6,
        intervalDays: 6,
        lastReviewedAt: now, // Same time, but higher reps
      );

      final result = service.reconcileCards([local], [incoming]);

      expect(result.updatedCount, 1);
      expect(result.conflictCount, 1);
      expect(result.mergedCards.length, 1);
      expect(result.mergedCards.first.repetition, 2);
    });

    test('reconcileCards incoming wins by later timestamp (equal repetitions)',
        () {
      final local = SyncCardRecord(
        id: '1',
        word: 'apple',
        repetition: 2,
        easeFactor: 2.5,
        intervalDays: 1,
        lastReviewedAt: now,
      );
      final incoming = SyncCardRecord(
        id: '1',
        word: 'apple',
        repetition: 2,
        easeFactor: 2.5,
        intervalDays: 1,
        lastReviewedAt: now.add(const Duration(minutes: 5)),
      );

      final result = service.reconcileCards([local], [incoming]);

      expect(result.updatedCount, 1);
      expect(result.conflictCount, 1);
      expect(result.mergedCards.length, 1);
      expect(result.mergedCards.first.lastReviewedAt, incoming.lastReviewedAt);
    });

    test('reconcileCards local wins by higher repetition', () {
      final local = SyncCardRecord(
        id: '1',
        word: 'apple',
        repetition: 3,
        easeFactor: 2.5,
        intervalDays: 1,
        lastReviewedAt: now,
      );
      final incoming = SyncCardRecord(
        id: '1',
        word: 'apple',
        repetition: 2,
        easeFactor: 2.6,
        intervalDays: 6,
        lastReviewedAt:
            now.add(const Duration(days: 1)), // Later, but fewer reps
      );

      final result = service.reconcileCards([local], [incoming]);

      expect(result.updatedCount, 0);
      expect(result.conflictCount, 1);
      expect(result.mergedCards.length, 1);
      expect(result.mergedCards.first.repetition, 3);
    });

    test('reconcileCards local wins by later timestamp (equal repetitions)',
        () {
      final local = SyncCardRecord(
        id: '1',
        word: 'apple',
        repetition: 2,
        easeFactor: 2.5,
        intervalDays: 1,
        lastReviewedAt: now.add(const Duration(minutes: 5)),
      );
      final incoming = SyncCardRecord(
        id: '1',
        word: 'apple',
        repetition: 2,
        easeFactor: 2.5,
        intervalDays: 1,
        lastReviewedAt: now,
      );

      final result = service.reconcileCards([local], [incoming]);

      expect(result.updatedCount, 0);
      expect(result.conflictCount, 1);
      expect(result.mergedCards.length, 1);
      expect(result.mergedCards.first.lastReviewedAt, local.lastReviewedAt);
    });

    test('reconcileCards processes clean updates without conflicts', () {
      final localCards = [
        SyncCardRecord(
          id: '1',
          word: 'apple',
          repetition: 1,
          easeFactor: 2.5,
          intervalDays: 1,
          lastReviewedAt: now,
        ),
      ];
      final incomingCards = [
        SyncCardRecord(
          id: '2',
          word: 'banana',
          repetition: 1,
          easeFactor: 2.5,
          intervalDays: 1,
          lastReviewedAt: now,
        ),
      ];

      final result = service.reconcileCards(localCards, incomingCards);

      expect(result.updatedCount, 1);
      expect(result.conflictCount, 0);
      expect(result.mergedCards.length, 2);
      expect(result.mergedCards.any((c) => c.id == '1'), isTrue);
      expect(result.mergedCards.any((c) => c.id == '2'), isTrue);
    });
  });
}
