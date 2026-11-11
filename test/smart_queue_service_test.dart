import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/srs_service.dart';
import 'package:thajcina/services/smart_queue_service.dart';

void main() {
  late AppDatabase db;
  late VocabRepository repo;
  late SrsService srsService;
  late SmartQueueService queueService;

  setUp(() {
    db = AppDatabase.forTesting(DatabaseConnection(NativeDatabase.memory()));
    repo = VocabRepository(db);
    srsService = const SrsService();
    queueService =
        SmartQueueService(repo: repo, srsService: srsService, chapterIds: [1]);
  });

  tearDown(() async {
    await db.close();
  });

  test('generates queue with new and due words', () async {
    await db
        .into(db.chapters)
        .insert(ChaptersCompanion.insert(name: 'Ch1', orderIndex: 1));
    for (int i = 0; i < 10; i++) {
      await db.into(db.words).insert(WordsCompanion.insert(
          chapterId: 1, cz: 'A', sk: 'A', th: 'A', czph: 'A', skph: 'A'));
    }

    // Set word 1 as due
    await repo.updateCardProgress(CardProgressData(
      wordId: 1,
      easeFactor: 2.5,
      interval: 1,
      repetitions: 1, // repetitions > 0 means not new
      nextReviewDate: DateTime.now().subtract(const Duration(days: 1)),
      isHidden: false,
      lastRating: 3,
      isSynced: false,
      lapseCount: 0,
    ));

    await queueService.initialize();
    expect(queueService.hasCards, isTrue);

    // 1 due card + 5 new cards (limited to 5 in SmartQueueService)
    int dueCount = 0;
    int newCount = 0;
    for (int i = 0; i < 6; i++) {
      // just check the first 6 cards (1 due + 5 new)
      if (!queueService.hasCards) break;
      if (queueService.currentCard?.type == QueueItemType.review) dueCount++;
      if (queueService.currentCard?.type == QueueItemType.newCard) newCount++;
      await queueService.advance(3); // Rate OK
    }
    expect(dueCount, 1);
    expect(
        newCount,
        greaterThanOrEqualTo(
            5)); // Will replenish over time, so it can be more than 5
  });

  test('reviewedCount correctly tracks non-new cards', () async {
    await db
        .into(db.chapters)
        .insert(ChaptersCompanion.insert(name: 'Ch1', orderIndex: 1));
    // Word 1: Due review
    await db.into(db.words).insert(WordsCompanion.insert(
        id: const Value(1),
        chapterId: 1,
        cz: 'A',
        sk: 'A',
        th: 'A',
        czph: 'A',
        skph: 'A'));
    await repo.updateCardProgress(CardProgressData(
      wordId: 1,
      easeFactor: 2.5,
      interval: 1,
      repetitions: 1,
      nextReviewDate: DateTime.now().subtract(const Duration(days: 1)),
      isHidden: false,
      lastRating: 3,
      isSynced: false,
      lapseCount: 0,
    ));
    // Word 2: New card
    await db.into(db.words).insert(WordsCompanion.insert(
        id: const Value(2),
        chapterId: 1,
        cz: 'B',
        sk: 'B',
        th: 'B',
        czph: 'B',
        skph: 'B'));

    await queueService.initialize();

    // Find and rate the review card
    while (queueService.currentCard?.word.id != 1) {
      await queueService.advance(3);
    }
    expect(queueService.currentCard?.type, QueueItemType.review);
    final initialReviewedCount = queueService.stats.reviewedCount;
    await queueService.advance(3); // Rate OK
    expect(queueService.stats.reviewedCount, initialReviewedCount + 1);

    // Find and rate the new card
    while (queueService.currentCard?.word.id != 2) {
      await queueService.advance(3);
    }
    expect(queueService.currentCard?.type, QueueItemType.newCard);
    final countBeforeNew = queueService.stats.reviewedCount;
    await queueService.advance(3);
    expect(queueService.stats.reviewedCount, countBeforeNew,
        reason: 'newCard should not increment reviewedCount on first pass');
  });

  test(
      'discardSession reverts changes except those explicitly removed from original progress',
      () async {
    await db
        .into(db.chapters)
        .insert(ChaptersCompanion.insert(name: 'Ch1', orderIndex: 1));
    await db.into(db.words).insert(WordsCompanion.insert(
        id: const Value(1),
        chapterId: 1,
        cz: 'A',
        sk: 'A',
        th: 'A',
        czph: 'A',
        skph: 'A'));
    await db.into(db.words).insert(WordsCompanion.insert(
        id: const Value(2),
        chapterId: 1,
        cz: 'B',
        sk: 'B',
        th: 'B',
        czph: 'B',
        skph: 'B'));

    await queueService.initialize();

    // 1. Regular advance - should be reverted
    final firstCardId = queueService.currentCard!.word.id;
    final otherCardId = firstCardId == 1 ? 2 : 1;
    await queueService.advance(4);

    // 2. Hide other card and remove from original progress
    while (queueService.currentCard?.word.id != otherCardId) {
      await queueService.advance(3);
    }
    final otherCard = queueService.currentCard!;
    await repo.updateCardProgress(otherCard.progress.copyWith(isHidden: true));
    await queueService.skipAndHideCurrent();
    queueService.removeFromOriginalProgress(otherCardId);

    await queueService.discardSession();

    final p1 = await repo.getProgressForWords([firstCardId]);
    expect(p1[firstCardId]?.repetitions, 0,
        reason: 'First card progress should have been reverted');

    final p2 = await repo.getProgressForWords([otherCardId]);
    expect(p2[otherCardId]?.isHidden, isTrue,
        reason: 'Other card hidden status should have been preserved');
  });
}
