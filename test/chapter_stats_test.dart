import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';

void main() {
  late AppDatabase db;
  late VocabRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(DatabaseConnection(NativeDatabase.memory()));
    repo = VocabRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('calculates chapter stats correctly', () async {
    await db
        .into(db.chapters)
        .insert(ChaptersCompanion.insert(name: 'Ch1', orderIndex: 1));
    for (int i = 1; i <= 6; i++) {
      await db.into(db.words).insert(WordsCompanion.insert(
          chapterId: 1, cz: 'A', sk: 'A', th: 'A', czph: 'A', skph: 'A'));
    }

    // word 1: hidden
    await repo.updateCardProgress(CardProgressData(
      wordId: 1,
      easeFactor: 2.5,
      interval: 1,
      repetitions: 0,
      nextReviewDate: DateTime.now(),
      isHidden: true,
      isSynced: false,
      lapseCount: 0,
    ));

    // word 2: new
    // progress map gives default which is repetitions = 0

    // word 3: learning, not due
    await repo.updateCardProgress(CardProgressData(
      wordId: 3,
      easeFactor: 2.5,
      interval: 3,
      repetitions: 1,
      nextReviewDate: DateTime.now().add(const Duration(days: 1)),
      isHidden: false,
      lastRating: 3,
      isSynced: false,
      lapseCount: 0,
    ));

    // word 4: learning, due
    await repo.updateCardProgress(CardProgressData(
      wordId: 4,
      easeFactor: 2.5,
      interval: 3,
      repetitions: 1,
      nextReviewDate: DateTime.now().subtract(const Duration(days: 1)),
      isHidden: false,
      lastRating: 3,
      isSynced: false,
      lapseCount: 0,
    ));

    // word 5: learned, not due
    await repo.updateCardProgress(CardProgressData(
      wordId: 5,
      easeFactor: 2.5,
      interval: 10,
      repetitions: 3,
      nextReviewDate: DateTime.now().add(const Duration(days: 1)),
      isHidden: false,
      lastRating: 4,
      isSynced: false,
      lapseCount: 0,
    ));

    // word 6: learned, due
    await repo.updateCardProgress(CardProgressData(
      wordId: 6,
      easeFactor: 2.5,
      interval: 10,
      repetitions: 3,
      nextReviewDate: DateTime.now().subtract(const Duration(days: 1)),
      isHidden: false,
      lastRating: 4,
      isSynced: false,
      lapseCount: 0,
    ));

    final stats = await repo.getChapterStats(1);

    expect(stats.hidden, 1);
    expect(stats.newWords, 1);
    expect(stats.learning, 2);
    expect(stats.learned, 2);
    expect(stats.due, 2); // word 4 and 6
    expect(stats.total, 5); // total non-hidden words
  });
}
