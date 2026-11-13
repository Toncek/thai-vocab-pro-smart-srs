import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:sqlite3/sqlite3.dart' as ffi;
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';

void main() {
  group('AppDatabase v6 additive migration tests (T03)', () {
    test('Fresh v6 database initializes with schema version 6 and all 9 tables',
        () async {
      final db =
          AppDatabase.forTesting(DatabaseConnection(NativeDatabase.memory()));
      addTearDown(db.close);

      expect(db.schemaVersion, 6);

      // Verify all 9 tables can be selected
      expect(await db.select(db.chapters).get(), isEmpty);
      expect(await db.select(db.words).get(), isEmpty);
      expect(await db.select(db.cardProgress).get(), isEmpty);
      expect(await db.select(db.scriptProgress).get(), isEmpty);
      expect(await db.select(db.sentences).get(), isEmpty);
      expect(await db.select(db.sentenceProgress).get(), isEmpty);
      expect(await db.select(db.storyProgress).get(), isEmpty);
      expect(await db.select(db.npcAffinity).get(), isEmpty);
      expect(await db.select(db.storyJournalEntries).get(), isEmpty);
    });

    test(
        'v5 to v6 migration preserves all existing v5 data and adds new columns/tables safely',
        () async {
      // 1. Create an in-memory SQLite database at v5 schema using raw sqlite3 FFI
      final rawDb = ffi.sqlite3.openInMemory();
      addTearDown(rawDb.dispose);

      rawDb.execute('''
        PRAGMA user_version = 5;

        CREATE TABLE chapters (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          order_index INTEGER NOT NULL
        );

        CREATE TABLE words (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          chapter_id INTEGER NOT NULL REFERENCES chapters (id),
          cz TEXT NOT NULL,
          sk TEXT NOT NULL,
          th TEXT NOT NULL,
          czph TEXT NOT NULL,
          skph TEXT NOT NULL,
          syllables_json TEXT,
          en TEXT NOT NULL DEFAULT ''
        );

        CREATE TABLE card_progress (
          word_id INTEGER NOT NULL PRIMARY KEY REFERENCES words (id),
          ease_factor REAL NOT NULL,
          interval INTEGER NOT NULL,
          repetitions INTEGER NOT NULL,
          next_review_date INTEGER NOT NULL,
          is_hidden INTEGER NOT NULL DEFAULT 0,
          last_rating INTEGER,
          is_synced INTEGER NOT NULL DEFAULT 0
        );

        CREATE TABLE script_progress (
          char_id TEXT NOT NULL PRIMARY KEY,
          reading_ease_factor REAL NOT NULL DEFAULT 2.5,
          reading_interval INTEGER NOT NULL DEFAULT 0,
          reading_repetitions INTEGER NOT NULL DEFAULT 0,
          reading_next_review_date INTEGER NOT NULL,
          writing_ease_factor REAL NOT NULL DEFAULT 2.5,
          writing_interval INTEGER NOT NULL DEFAULT 0,
          writing_repetitions INTEGER NOT NULL DEFAULT 0,
          writing_next_review_date INTEGER NOT NULL
        );
      ''');

      // 2. Insert representative v5 test data
      final reviewDateMs =
          DateTime.utc(2026, 11, 11, 12, 0, 0).millisecondsSinceEpoch ~/ 1000;
      rawDb.execute('''
        INSERT INTO chapters (id, name, order_index) VALUES (1, 'Pozdravy', 0);
        
        INSERT INTO words (id, chapter_id, cz, sk, th, czph, skph, en, syllables_json)
        VALUES (1001, 1, 'dobrý den', 'dobrý deň', 'สวัสดี', 'sawat dii', 'sawat dii', 'hello', NULL);
        
        INSERT INTO words (id, chapter_id, cz, sk, th, czph, skph, en, syllables_json)
        VALUES (1002, 1, 'dobrý den (muži)', 'dobrý deň (muži)', 'สวัสดีครับ', 'sawat dii khrap', 'sawat dii khrap', 'hello (male)', NULL);

        INSERT INTO card_progress (word_id, ease_factor, interval, repetitions, next_review_date, is_hidden, last_rating, is_synced)
        VALUES (1001, 2.6, 6, 2, $reviewDateMs, 0, 4, 1);

        INSERT INTO script_progress (char_id, reading_next_review_date, writing_next_review_date)
        VALUES ('ก', $reviewDateMs, $reviewDateMs);
      ''');

      // 3. Open this database through Drift AppDatabase (which triggers onUpgrade from 5 to 6)
      final driftConnection = NativeDatabase.opened(rawDb);
      final db = AppDatabase.forTesting(DatabaseConnection(driftConnection));
      addTearDown(db.close);

      // Force migration execution
      await db.customSelect('SELECT 1').get();

      // 4. Assert schema version is now 6
      final versionResult =
          await db.customSelect('PRAGMA user_version').getSingle();
      expect(versionResult.read<int>('user_version'), 6);

      // 5. Assert existing Chapters and Words are untouched
      final chapters = await db.select(db.chapters).get();
      expect(chapters.length, 1);
      expect(chapters.first.id, 1);
      expect(chapters.first.name, 'Pozdravy');

      final words = await db.select(db.words).get();
      expect(words.length, 2);
      expect(words[0].id, 1001);
      expect(words[0].th, 'สวัสดี');
      expect(words[1].id, 1002);
      expect(words[1].th, 'สวัสดีครับ');

      // 6. Assert existing CardProgress is value-preserved with new columns populated with defaults
      final cardProgress = await db.select(db.cardProgress).get();
      expect(cardProgress.length, 1);
      final cp = cardProgress.first;
      expect(cp.wordId, 1001);
      expect(cp.easeFactor, 2.6);
      expect(cp.interval, 6);
      expect(cp.repetitions, 2);
      expect(cp.lastRating, 4);
      expect(cp.isHidden, isFalse);
      expect(cp.isSynced, isTrue);
      expect(cp.lapseCount, 0, reason: 'lapseCount should default to 0');
      expect(cp.lastReviewedAt, isNull,
          reason: 'lastReviewedAt should be null for legacy rows');

      // 7. Assert ScriptProgress is intact
      final scriptProgress = await db.select(db.scriptProgress).get();
      expect(scriptProgress.length, 1);
      expect(scriptProgress.first.charId, 'ก');

      // 8. Assert all new tables exist and are empty and ready for rows
      final sentences = await db.select(db.sentences).get();
      expect(sentences, isEmpty);
      final sentenceProgress = await db.select(db.sentenceProgress).get();
      expect(sentenceProgress, isEmpty);
      final storyProgress = await db.select(db.storyProgress).get();
      expect(storyProgress, isEmpty);
      final npcAffinity = await db.select(db.npcAffinity).get();
      expect(npcAffinity, isEmpty);
      final journal = await db.select(db.storyJournalEntries).get();
      expect(journal, isEmpty);
    });

    test('New v6 tables accept valid rows and enforce integrity constraints',
        () async {
      final db =
          AppDatabase.forTesting(DatabaseConnection(NativeDatabase.memory()));
      addTearDown(db.close);

      // Insert chapter first
      await db.into(db.chapters).insert(ChaptersCompanion.insert(
          id: const Value(1), name: 'Pozdravy', orderIndex: 0));

      // 1. Sentences insertion
      await db.into(db.sentences).insert(SentencesCompanion.insert(
            contentKey: 's_01_0',
            chapterId: 1,
            sourceId: 's_1_0',
            sortIndex: const Value(0),
            th: 'สวัสดีครับ',
            cz: 'Dobrý den.',
            sk: 'Dobrý deň.',
            en: const Value('Hello.'),
            czph: const Value('sawat dii khrap'),
            skph: const Value('sawat dii khrap'),
            segmentsJson: const Value('[{"text":"สวัสดีครับ","kind":"word"}]'),
            difficulty: const Value(1),
            reviewable: const Value(true),
          ));

      final insertedSentences = await db.select(db.sentences).get();
      expect(insertedSentences.length, 1);
      expect(insertedSentences.first.contentKey, 's_01_0');

      // Duplicate contentKey must throw exception
      expect(
        () => db.into(db.sentences).insert(SentencesCompanion.insert(
              contentKey: 's_01_0', // duplicate
              chapterId: 1,
              sourceId: 's_1_0_dup',
              th: 'สวัสดีครับ',
              cz: 'Dobrý den.',
              sk: 'Dobrý deň.',
            )),
        throwsA(isA<SqliteException>()),
      );

      // 2. SentenceProgress insertion
      final now = DateTime.now();
      await db
          .into(db.sentenceProgress)
          .insert(SentenceProgressCompanion.insert(
            sentenceId: Value(insertedSentences.first.id),
            easeFactor: const Value(2.5),
            interval: const Value(1),
            repetitions: const Value(1),
            nextReviewDate: now,
            lastRating: const Value(3),
            lapseCount: const Value(0),
          ));

      final insertedSP = await db.select(db.sentenceProgress).get();
      expect(insertedSP.length, 1);
      expect(insertedSP.first.sentenceId, insertedSentences.first.id);

      // 3. StoryProgress insertion
      await db.into(db.storyProgress).insert(StoryProgressCompanion.insert(
            chapterId: 1,
            nodeIndex: 0,
            status: const Value('completed'),
            sceneId: const Value('ch01_node0_arrival'),
            updatedAt: now,
          ));

      final insertedStory = await db.select(db.storyProgress).get();
      expect(insertedStory.length, 1);
      expect(insertedStory.first.chapterId, 1);
      expect(insertedStory.first.nodeIndex, 0);
      expect(insertedStory.first.status, 'completed');

      // Duplicate composite key (chapterId, nodeIndex) must throw exception
      expect(
        () => db.into(db.storyProgress).insert(StoryProgressCompanion.insert(
              chapterId: 1,
              nodeIndex: 0, // duplicate nodeIndex for chapter 1
              status: const Value('inProgress'),
              updatedAt: now,
            )),
        throwsA(isA<SqliteException>()),
      );

      // 4. NpcAffinity insertion
      await db.into(db.npcAffinity).insert(NpcAffinityCompanion.insert(
            npcId: 'mali',
            score: const Value(10),
            relationshipStage: const Value('friendly'),
            updatedAt: now,
          ));

      final insertedNpc = await db.select(db.npcAffinity).get();
      expect(insertedNpc.length, 1);
      expect(insertedNpc.first.npcId, 'mali');
      expect(insertedNpc.first.score, 10);

      // 5. StoryJournalEntries insertion
      await db
          .into(db.storyJournalEntries)
          .insert(StoryJournalEntriesCompanion.insert(
            artifactId: 'arrival_greeting_card',
            chapterId: 1,
            actId: 'act_01_first_footsteps',
            unlockedAt: now,
          ));

      final insertedJournal = await db.select(db.storyJournalEntries).get();
      expect(insertedJournal.length, 1);
      expect(insertedJournal.first.artifactId, 'arrival_greeting_card');
    });

    test(
        'Realistic v5 migration fixture test: migration + reconciliation preserves progress and is idempotent',
        () async {
      // 1. Create SQLite database at v5 schema with realistic legacy data
      final rawDb = ffi.sqlite3.openInMemory();
      addTearDown(rawDb.dispose);

      rawDb.execute('''
        PRAGMA user_version = 5;

        CREATE TABLE chapters (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          order_index INTEGER NOT NULL
        );

        CREATE TABLE words (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          chapter_id INTEGER NOT NULL REFERENCES chapters (id),
          cz TEXT NOT NULL,
          sk TEXT NOT NULL,
          th TEXT NOT NULL,
          czph TEXT NOT NULL,
          skph TEXT NOT NULL,
          syllables_json TEXT,
          en TEXT NOT NULL DEFAULT ''
        );

        CREATE TABLE card_progress (
          word_id INTEGER NOT NULL PRIMARY KEY REFERENCES words (id),
          ease_factor REAL NOT NULL,
          interval INTEGER NOT NULL,
          repetitions INTEGER NOT NULL,
          next_review_date INTEGER NOT NULL,
          is_hidden INTEGER NOT NULL DEFAULT 0,
          last_rating INTEGER,
          is_synced INTEGER NOT NULL DEFAULT 0
        );

        CREATE TABLE script_progress (
          char_id TEXT NOT NULL PRIMARY KEY,
          reading_ease_factor REAL NOT NULL DEFAULT 2.5,
          reading_interval INTEGER NOT NULL DEFAULT 0,
          reading_repetitions INTEGER NOT NULL DEFAULT 0,
          reading_next_review_date INTEGER NOT NULL,
          writing_ease_factor REAL NOT NULL DEFAULT 2.5,
          writing_interval INTEGER NOT NULL DEFAULT 0,
          writing_repetitions INTEGER NOT NULL DEFAULT 0,
          writing_next_review_date INTEGER NOT NULL
        );
      ''');

      // Populate realistic v5 state:
      // - Word 1001: Genuine vocabulary word with card progress
      // - Word 1002: Legacy sentence mis-modeled as a word with card progress
      // - Word 1003: Custom/unmatched vocabulary word with card progress
      // - Script progress: Character 'ก'
      final reviewDateSec =
          DateTime.utc(2026, 11, 12, 10, 0, 0).millisecondsSinceEpoch ~/ 1000;

      rawDb.execute('''
        INSERT INTO chapters (id, name, order_index) VALUES (1, 'Pozdravy', 0);

        INSERT INTO words (id, chapter_id, cz, sk, th, czph, skph, en, syllables_json)
        VALUES (1001, 1, 'dobrý den', 'dobrý deň', 'สวัสดี', 'sawat dii', 'sawat dii', 'hello', NULL);

        INSERT INTO words (id, chapter_id, cz, sk, th, czph, skph, en, syllables_json)
        VALUES (1002, 1, 'dobrý den (muži)', 'dobrý deň (muži)', 'สวัสดีครับ', 'sawat dii khrap', 'sawat dii khrap', 'hello (male)', NULL);

        INSERT INTO words (id, chapter_id, cz, sk, th, czph, skph, en, syllables_json)
        VALUES (1003, 1, 'vlastní slovo', 'vlastné slovo', 'คำศัพท์', 'kham sap', 'kham sap', 'custom word', NULL);

        INSERT INTO card_progress (word_id, ease_factor, interval, repetitions, next_review_date, is_hidden, last_rating, is_synced)
        VALUES (1001, 2.6, 6, 2, $reviewDateSec, 0, 4, 1);

        INSERT INTO card_progress (word_id, ease_factor, interval, repetitions, next_review_date, is_hidden, last_rating, is_synced)
        VALUES (1002, 2.3, 4, 3, $reviewDateSec, 0, 3, 1);

        INSERT INTO card_progress (word_id, ease_factor, interval, repetitions, next_review_date, is_hidden, last_rating, is_synced)
        VALUES (1003, 2.5, 1, 1, $reviewDateSec, 0, 4, 0);

        INSERT INTO script_progress (char_id, reading_next_review_date, writing_next_review_date)
        VALUES ('ก', $reviewDateSec, $reviewDateSec);
      ''');

      // 2. Open via AppDatabase to trigger v5 -> v6 migration
      final driftConnection = NativeDatabase.opened(rawDb);
      final db = AppDatabase.forTesting(DatabaseConnection(driftConnection));
      addTearDown(db.close);
      final repo = VocabRepository(db);

      // Verify schema migration to v6
      final versionResult =
          await db.customSelect('PRAGMA user_version').getSingle();
      expect(versionResult.read<int>('user_version'), 6);

      // Verify v5 card progress columns migrated with defaults
      final initialWord1001Progress = await (db.select(db.cardProgress)
            ..where((p) => p.wordId.equals(1001)))
          .getSingle();
      expect(initialWord1001Progress.lapseCount, 0);
      expect(initialWord1001Progress.lastReviewedAt, isNull);

      // 3. Upsert canonical chapter content with sentence definition
      const chapterJson = '''
      {
        "chapter_id": 1,
        "title_sk": "Pozdravy",
        "words": [
          { "id": 1001, "th": "สวัสดี", "cz": "dobrý den", "sk": "dobrý deň", "czph": "sawat dii", "skph": "sawat dii" }
        ],
        "sentences": [
          {
            "id": "s_1_0",
            "th": "สวัสดีครับ",
            "cz": "dobrý den (muži)",
            "sk": "dobrý deň (muži)",
            "czph": "sawat dii khrap",
            "skph": "sawat dii khrap"
          }
        ]
      }
      ''';
      await repo.upsertChapterFromJson(chapterJson);

      final sentences = await db.select(db.sentences).get();
      expect(sentences.length, 1);
      final canonicalSentence = sentences.first;
      expect(canonicalSentence.contentKey, 's_1_0');
      expect(canonicalSentence.th, 'สวัสดีครับ');

      // 4. Run reconciliation
      final report = await repo.reconcileLegacySentences();
      expect(report.reconciledCount, 1,
          reason: 'Legacy pseudo-word 1002 must be reconciled to sentence');

      // 5. Verify reconciliation outcomes
      // A. Legacy pseudo-word row 1002 removed from Words
      final wordsAfterReconcile = await db.select(db.words).get();
      final remainingWordIds = wordsAfterReconcile.map((w) => w.id).toSet();
      expect(remainingWordIds.contains(1002), isFalse,
          reason: 'Legacy pseudo-word row 1002 must be removed from Words');

      // B. Genuine word 1001 and custom word 1003 are preserved
      expect(remainingWordIds.contains(1001), isTrue);
      expect(remainingWordIds.contains(1003), isTrue);

      // C. Genuine word progress preserved
      final word1001Progress = (await repo.getProgressForWords([1001]))[1001];
      expect(word1001Progress?.easeFactor, 2.6);
      expect(word1001Progress?.interval, 6);
      expect(word1001Progress?.repetitions, 2);

      final word1003Progress = (await repo.getProgressForWords([1003]))[1003];
      expect(word1003Progress?.easeFactor, 2.5);
      expect(word1003Progress?.interval, 1);

      // D. Old CardProgress for 1002 is deleted
      final legacyCp = await (db.select(db.cardProgress)
            ..where((p) => p.wordId.equals(1002)))
          .getSingleOrNull();
      expect(legacyCp, isNull,
          reason: 'CardProgress for reconciled word 1002 must be deleted');

      // E. SentenceProgress created for canonical sentence with legacy progress
      final spMap =
          await repo.getProgressForSentences([canonicalSentence.id]);
      final sp = spMap[canonicalSentence.id];
      expect(sp, isNotNull);
      expect(sp!.easeFactor, 2.3);
      expect(sp.interval, 4);
      expect(sp.repetitions, 3);
      expect(sp.lastRating, 3);

      // F. Script progress preserved
      final scriptProgress = await db.select(db.scriptProgress).get();
      expect(scriptProgress.length, 1);
      expect(scriptProgress.first.charId, 'ก');

      // 6. Idempotency check: Rerunning reconciliation must not change anything
      final rerunReport = await repo.reconcileLegacySentences();
      expect(rerunReport.reconciledCount, 0,
          reason: 'Subsequent reconciliation run must be a no-op');

      final wordsAfterRerun = await db.select(db.words).get();
      expect(wordsAfterRerun.length, wordsAfterReconcile.length);

      final sentencesAfterRerun = await db.select(db.sentences).get();
      expect(sentencesAfterRerun.length, sentences.length);

      final spAfterRerun =
          await repo.getProgressForSentences([canonicalSentence.id]);
      expect(spAfterRerun[canonicalSentence.id]?.easeFactor, 2.3);
      expect(spAfterRerun[canonicalSentence.id]?.interval, 4);
    });
  });
}
