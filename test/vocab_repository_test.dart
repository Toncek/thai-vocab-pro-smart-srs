import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart' hide isNull;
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

  test('upsertChapterFromJson splits words and sentences into distinct tables',
      () async {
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

    // Words table must ONLY contain vocabulary words, not sentences
    final words = await db.select(db.words).get();
    expect(words.length, 1);
    expect(words.first.id, 1001);
    expect(words.first.th, "สวัสดี");

    // Sentences table must contain the sentence
    final sentences = await db.select(db.sentences).get();
    expect(sentences.length, 1);
    expect(sentences.first.contentKey, "s_1_0");
    expect(sentences.first.sourceId, "s_1_0");
    expect(sentences.first.th, "สวัสดีครับ");
  });

  test('upsertChapterFromJson is idempotent and preserves stable content keys',
      () async {
    const jsonString = '''
    {
      "chapter_id": 1,
      "title_sk": "Pozdravy",
      "words": [
        { "id": "w_1_0", "th": "สวัสดี", "cz": "dobrý den", "sk": "dobrý deň", "czph": "savat dý", "skph": "savat dý" }
      ],
      "sentences": [
        { "id": "s_1_0", "th": "สวัสดีครับ", "cz": "dobrý den (muži)", "sk": "dobrý deň (muži)" }
      ]
    }
    ''';

    await repo.upsertChapterFromJson(jsonString);
    await repo.upsertChapterFromJson(jsonString);

    expect((await db.select(db.chapters).get()).length, 1);
    expect((await db.select(db.words).get()).length, 1);
    expect((await db.select(db.sentences).get()).length, 1);
  });

  test('Sentence APIs query and update sentence progress correctly', () async {
    const jsonString = '''
    {
      "chapter_id": 2,
      "title_sk": "Čísla",
      "words": [],
      "sentences": [
        { "id": "s_2_0", "th": "มีสองอันครับ", "cz": "Mám dva.", "sk": "Mám dva.", "reviewable": true }
      ]
    }
    ''';
    await repo.upsertChapterFromJson(jsonString);

    final sentences = await repo.getSentencesForChapter(2);
    expect(sentences.length, 1);
    final sId = sentences.first.id;

    final newSentences = await repo.getAllNewSentences();
    expect(newSentences.any((s) => s.id == sId), isTrue);

    final now = DateTime.now();
    await repo.updateSentenceProgress(SentenceProgressData(
      sentenceId: sId,
      easeFactor: 2.5,
      interval: 1,
      repetitions: 1,
      nextReviewDate: now.subtract(const Duration(hours: 1)),
      lastRating: 3,
      lapseCount: 0,
      isHidden: false,
    ));

    final progressMap = await repo.getProgressForSentences([sId]);
    expect(progressMap[sId]?.lastRating, 3);
    expect(progressMap[sId]?.repetitions, 1);

    final dueSentences = await repo.getAllDueSentences();
    expect(dueSentences.any((s) => s.id == sId), isTrue);
  });

  test(
      'reconcileLegacySentences converts legacy sentence pseudo-words and preserves progress',
      () async {
    // 1. Set up a chapter and genuine word
    await db.into(db.chapters).insert(ChaptersCompanion.insert(
        id: const Value(1), name: 'Pozdravy', orderIndex: 0));
    await db.into(db.words).insert(WordsCompanion.insert(
          id: const Value(1001),
          chapterId: 1,
          th: 'สวัสดี',
          cz: 'dobrý den',
          sk: 'dobrý deň',
          czph: 'sawat dý',
          skph: 'sawat dý',
        ));
    await repo.updateCardProgress(CardProgressData(
      wordId: 1001,
      easeFactor: 2.6,
      interval: 4,
      repetitions: 2,
      nextReviewDate: DateTime.now(),
      isHidden: false,
      lastRating: 3,
      isSynced: false,
      lapseCount: 0,
    ));

    // 2. Insert a legacy sentence-as-word row (ID 1002) with CardProgress
    await db.into(db.words).insert(WordsCompanion.insert(
          id: const Value(1002),
          chapterId: 1,
          th: 'สวัสดีครับ',
          cz: 'dobrý den (muži)',
          sk: 'dobrý deň (muži)',
          czph: 'sawat dý khrap',
          skph: 'sawat dý khrap',
        ));
    await repo.updateCardProgress(CardProgressData(
      wordId: 1002,
      easeFactor: 2.4,
      interval: 7,
      repetitions: 3,
      nextReviewDate: DateTime.now(),
      isHidden: false,
      lastRating: 4,
      isSynced: true,
      lapseCount: 1,
    ));

    // 3. Insert an unmatched custom word that should NOT be deleted
    await db.into(db.words).insert(WordsCompanion.insert(
          id: const Value(1099),
          chapterId: 1,
          th: 'คำพิเศษ',
          cz: 'speciální slovo',
          sk: 'špeciálne slovo',
          czph: 'kham phisét',
          skph: 'kham phisét',
        ));

    // 4. Insert canonical sentence in Sentences table
    await db.into(db.sentences).insert(SentencesCompanion.insert(
          id: const Value(501),
          contentKey: 's_1_0',
          chapterId: 1,
          sourceId: 's_1_0',
          th: 'สวัสดีครับ',
          cz: 'dobrý den (muži)',
          sk: 'dobrý deň (muži)',
        ));

    // 5. Run reconciliation
    final report = await repo.reconcileLegacySentences();
    expect(report.reconciledCount, 1,
        reason: 'Exactly one legacy sentence row should be reconciled');

    // 6. Assert legacy row 1002 was removed from Words and its CardProgress was migrated
    final remainingWords = await db.select(db.words).get();
    expect(remainingWords.map((w) => w.id), containsAll([1001, 1099]));
    expect(remainingWords.map((w) => w.id), isNot(contains(1002)));

    // CardProgress for word 1001 preserved
    final cp1001 = (await repo.getProgressForWords([1001]))[1001];
    expect(cp1001?.easeFactor, 2.6);
    expect(cp1001?.interval, 4);

    // Old CardProgress for 1002 deleted
    final rawCP = await (db.select(db.cardProgress)
          ..where((p) => p.wordId.equals(1002)))
        .getSingleOrNull();
    expect(rawCP, isNull);

    // SentenceProgress for sentence 501 created with legacy schedule
    final sp501 = (await repo.getProgressForSentences([501]))[501];
    expect(sp501?.easeFactor, 2.4);
    expect(sp501?.interval, 7);
    expect(sp501?.repetitions, 3);
    expect(sp501?.lastRating, 4);
    expect(sp501?.lapseCount, 1);

    // 7. Running reconciliation again is idempotent (0 further reconciliations)
    final rerunReport = await repo.reconcileLegacySentences();
    expect(rerunReport.reconciledCount, 0);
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
