import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart';
import 'package:thai_vocab_pro/data/database/app_database.dart';
import 'package:thai_vocab_pro/data/repositories/vocab_repository.dart';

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

  test('updateCardProgress updates existing correctly', () async {
    // Insert a fake word first for FK constraint
    await db.into(db.chapters).insert(ChaptersCompanion.insert(name: 'Ch1', orderIndex: 1));
    await db.into(db.words).insert(WordsCompanion.insert(
      chapterId: 1, cz: 'A', sk: 'A', th: 'A', czph: 'A', skph: 'A'
    ));

    final progress1 = CardProgressData(
      wordId: 1,
      easeFactor: 2.5,
      interval: 1,
      repetitions: 0,
      nextReviewDate: DateTime.now(),
      isHidden: false,
      lastRating: 4,
      isSynced: false,
    );
    await repo.updateCardProgress(progress1);

    var fetched = await db.select(db.cardProgress).get();
    expect(fetched.length, 1);
    expect(fetched.first.lastRating, 4);

    final progress2 = progress1.copyWith(lastRating: const Value(2), easeFactor: 2.0);
    await repo.updateCardProgress(progress2);

    fetched = await db.select(db.cardProgress).get();
    expect(fetched.length, 1);
    expect(fetched.first.lastRating, 2);
    expect(fetched.first.easeFactor, 2.0);
  });
}
