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

  test('upsertChapterFromJson handles string IDs correctly', () async {
    const jsonString = '''
    {
      "chapter_id": 1,
      "title_sk": "Pozdravy",
      "words": [
        {
          "id": "w_1_0",
          "th": "สวัสดี",
          "cz": "dobrý den",
          "sk": "dobrý deň",
          "czph": "savat dý",
          "skph": "savat dý"
        }
      ],
      "sentences": [
        {
          "id": "s_1_0",
          "th": "สวัสดีครับ",
          "cz": "dobrý den (muži)",
          "sk": "dobrý deň (muži)",
          "czph": "savat dý khrap",
          "skph": "savat dý khrap"
        }
      ]
    }
    ''';

    await repo.upsertChapterFromJson(jsonString);

    final chapters = await db.select(db.chapters).get();
    expect(chapters.length, 1);
    expect(chapters.first.id, 1);
    expect(chapters.first.name, "Pozdravy");

    final words = await db.select(db.words).get();
    expect(words.length, 2);
    // Fallback ID generation should be used for string IDs
    expect(words[0].id, 1001); // 1 * 1000 + 1
    expect(words[1].id, 1002); // 1 * 1000 + 2
  });

  test('updateCardProgress updates existing correctly', () async {
    // Insert a fake word first for FK constraint
    await db
        .into(db.chapters)
        .insert(ChaptersCompanion.insert(name: 'Ch1', orderIndex: 1));
    await db.into(db.words).insert(WordsCompanion.insert(
        chapterId: 1, cz: 'A', sk: 'A', th: 'A', czph: 'A', skph: 'A'));

    final progress1 = CardProgressData(
      wordId: 1,
      easeFactor: 2.5,
      interval: 1,
      repetitions: 0,
      nextReviewDate: DateTime.now(),
      isHidden: false,
      lastRating: 4,
      isSynced: false,
      lapseCount: 0,
    );
    await repo.updateCardProgress(progress1);

    var fetched = await db.select(db.cardProgress).get();
    expect(fetched.length, 1);
    expect(fetched.first.lastRating, 4);

    final progress2 =
        progress1.copyWith(lastRating: const Value(2), easeFactor: 2.0);
    await repo.updateCardProgress(progress2);

    fetched = await db.select(db.cardProgress).get();
    expect(fetched.length, 1);
    expect(fetched.first.lastRating, 2);
    expect(fetched.first.easeFactor, 2.0);
  });
}
