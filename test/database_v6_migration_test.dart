import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:sqlite3/sqlite3.dart' as ffi;
import 'package:thajcina/data/database/app_database.dart';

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
  });
}
