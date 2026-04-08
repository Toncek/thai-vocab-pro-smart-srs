import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart';
import 'package:thai_vocab_pro/data/database/app_database.dart';
import 'package:thai_vocab_pro/data/repositories/vocab_repository.dart';
import 'package:thai_vocab_pro/services/srs_service.dart';
import 'package:thai_vocab_pro/services/smart_queue_service.dart';

void main() {
  late AppDatabase db;
  late VocabRepository repo;
  late SrsService srsService;
  late SmartQueueService queueService;

  setUp(() {
    db = AppDatabase.forTesting(DatabaseConnection(NativeDatabase.memory()));
    repo = VocabRepository(db);
    srsService = SrsService();
    queueService = SmartQueueService(repo: repo, srsService: srsService, chapterIds: [1]);
  });

  tearDown(() async {
    await db.close();
  });

  test('generates queue with new and due words', () async {
    await db.into(db.chapters).insert(ChaptersCompanion.insert(name: 'Ch1', orderIndex: 1));
    for(int i = 0; i < 10; i++) {
        await db.into(db.words).insert(WordsCompanion.insert(
          chapterId: 1, cz: 'A', sk: 'A', th: 'A', czph: 'A', skph: 'A'
        ));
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
    ));

    await queueService.initialize();
    expect(queueService.hasCards, isTrue);

    // 1 due card + 5 new cards (limited to 5 in SmartQueueService)
    int dueCount = 0;
    int newCount = 0;
    for (int i=0; i<6; i++) { // just check the first 6 cards (1 due + 5 new)
      if (!queueService.hasCards) break;
      if (queueService.currentCard?.type == QueueItemType.review) dueCount++;
      if (queueService.currentCard?.type == QueueItemType.newCard) newCount++;
      await queueService.advance(3); // Rate OK
    }
    expect(dueCount, 1);
    expect(newCount, greaterThanOrEqualTo(5)); // Will replenish over time, so it can be more than 5
  });
}
