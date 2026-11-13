import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart' show Value;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/models/cloud_backup_model.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/cloud_backup_service.dart';
import 'package:thajcina/services/google_auth_service.dart';
import 'package:thajcina/utils/language_helper.dart';

class MockGoogleAuthService implements GoogleAuthService {
  @override
  Future<Map<String, String>> getAuthHeaders() async => {};

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('T10: CloudBackupModel Schema v2 & v1 Compatibility', () {
    test('schemaVersion 2 round-trips all tables and settings', () {
      final now = '2026-11-11T12:00:00.000Z';
      final model = CloudBackupModel(
        schemaVersion: 2,
        timestamp: now,
        cardProgress: [
          {
            'wordId': 101,
            'easeFactor': 2.5,
            'interval': 3,
            'repetitions': 2,
            'nextReviewDate': now,
            'isHidden': false,
            'lastRating': 3,
            'isSynced': false,
            'lapseCount': 4,
            'lastReviewedAt': now,
          }
        ],
        sentenceProgress: [
          {
            'sentenceId': 501,
            'easeFactor': 2.5,
            'interval': 6,
            'repetitions': 3,
            'nextReviewDate': now,
            'lastRating': 4,
            'lapseCount': 0,
            'isHidden': false,
          }
        ],
        scriptProgress: [
          {
            'charId': 'ก',
            'readingEaseFactor': 2.6,
            'readingInterval': 6,
            'readingRepetitions': 2,
            'readingNextReviewDate': now,
            'writingEaseFactor': 2.5,
            'writingInterval': 1,
            'writingRepetitions': 1,
            'writingNextReviewDate': now,
          }
        ],
        storyProgress: [
          {
            'chapterId': 1,
            'nodeIndex': 0,
            'status': 'completed',
            'dialogueTurnIndex': 3,
            'attemptCount': 1,
            'xpAwarded': 25,
            'updatedAt': now,
          }
        ],
        npcAffinity: [
          {
            'npcId': 'somchai',
            'score': 35,
            'relationshipStage': 'acquaintance',
            'updatedAt': now,
          }
        ],
        storyJournalEntries: [
          {
            'artifactId': 'art_01_amulet',
            'chapterId': 1,
            'actId': 'act_1',
            'unlockedAt': now,
          }
        ],
        streak: {
          'streak_count': 7,
          'last_study_date': '2026-11-11',
          'cards_today': 15,
          'cards_today_date': '2026-11-11',
        },
        settings: {
          AppSettingsState.autoPlayKey: true,
          AppSettingsState.showPhoneticsKey: false,
          AppSettingsState.reverseCardDirectionKey: true,
          AppSettingsState.soundEffectsKey: true,
          AppSettingsState.hapticsKey: true,
          AppSettingsState.completedNodesKey: [
            'chapter_1_node_0',
            'chapter_1_node_1'
          ],
        },
      );

      final json = model.toJson();
      expect(json['schemaVersion'], equals(2));
      expect(json['cardProgress'].length, equals(1));
      expect(json['sentenceProgress'].length, equals(1));
      expect(json['scriptProgress'].length, equals(1));
      expect(json['storyProgress'].length, equals(1));
      expect(json['npcAffinity'].length, equals(1));
      expect(json['storyJournalEntries'].length, equals(1));

      final restored = CloudBackupModel.fromJson(json);
      expect(restored.schemaVersion, equals(2));
      expect(restored.cardProgress.first['lapseCount'], equals(4));
      expect(restored.sentenceProgress.first['sentenceId'], equals(501));
      expect(restored.storyProgress.first['status'], equals('completed'));
      expect(restored.npcAffinity.first['score'], equals(35));
      expect(restored.storyJournalEntries.first['artifactId'],
          equals('art_01_amulet'));
      expect(restored.settings[AppSettingsState.completedNodesKey],
          equals(['chapter_1_node_0', 'chapter_1_node_1']));
    });

    test('schemaVersion 1 legacy backup restores safely without data loss', () {
      final legacyJson = {
        'schemaVersion': 1,
        'timestamp': '2023-10-27T10:00:00.000Z',
        'cardProgress': [
          {
            'wordId': 1,
            'easeFactor': 2.5,
            'interval': 1,
            'repetitions': 1,
            'nextReviewDate': '2023-10-28T10:00:00.000Z',
            'isHidden': false,
            'lastRating': 3,
          }
        ],
        'scriptProgress': [
          {
            'charId': 'ก',
            'readingEaseFactor': 2.5,
            'readingInterval': 1,
            'readingRepetitions': 1,
            'readingNextReviewDate': '2023-10-28T10:00:00.000Z',
            'writingEaseFactor': 2.5,
            'writingInterval': 1,
            'writingRepetitions': 1,
            'writingNextReviewDate': '2023-10-28T10:00:00.000Z',
          }
        ],
        'streak': {'streak_count': 3},
        'settings': {
          'auto_play_thai': true,
          'show_phonetics': true,
          'reverse_card': false,
          'completed_adventure_nodes': '["chapter_1_node_0"]',
        },
      };

      final restored = CloudBackupModel.fromJson(legacyJson);
      expect(restored.schemaVersion, equals(1));
      expect(restored.cardProgress.length, equals(1));
      expect(restored.sentenceProgress, isEmpty);
      expect(restored.storyProgress, isEmpty);
      expect(restored.npcAffinity, isEmpty);
      expect(restored.storyJournalEntries, isEmpty);
      expect(restored.settings['completed_adventure_nodes'],
          equals('["chapter_1_node_0"]'));
    });
  });

  group('T10: CloudBackupService DB & Settings Integration', () {
    late AppDatabase db;
    late CloudBackupService backupService;

    setUp(() async {
      SharedPreferences.setMockInitialValues({
        AppSettingsState.autoPlayKey: true,
        AppSettingsState.showPhoneticsKey: false,
        AppSettingsState.completedNodesKey: [
          'chapter_1_node_0',
          'chapter_1_node_1'
        ],
        'streak_count': 5,
      });

      db = AppDatabase.forTesting(NativeDatabase.memory());

      // Seed valid chapter and word
      await db.into(db.chapters).insert(
            const ChaptersCompanion(
              id: Value(1),
              name: Value('Chapter 1'),
              orderIndex: Value(1),
            ),
          );
      await db.into(db.words).insert(
            const WordsCompanion(
              id: Value(101),
              chapterId: Value(1),
              th: Value('สวัสดี'),
              cz: Value('ahoj'),
              sk: Value('ahoj'),
              czph: Value('sawatdee'),
              skph: Value('sawatdee'),
            ),
          );
      await db.into(db.cardProgress).insert(
            CardProgressCompanion(
              wordId: const Value(101),
              easeFactor: const Value(2.5),
              interval: const Value(3),
              repetitions: const Value(2),
              nextReviewDate: Value(DateTime.now()),
              lapseCount: const Value(4),
              lastReviewedAt: Value(DateTime.now()),
            ),
          );

      backupService = CloudBackupService(db, MockGoogleAuthService());
    });

    tearDown(() async {
      await db.close();
    });

    test('createBackupModel generates schemaVersion 2 model with all tables',
        () async {
      final model = await backupService.createBackupModel();

      expect(model.schemaVersion, equals(2));
      expect(model.cardProgress.length, equals(1));
      expect(model.cardProgress.first['wordId'], equals(101));
      expect(model.cardProgress.first['lapseCount'], equals(4));
      expect(model.settings[AppSettingsState.completedNodesKey],
          equals(['chapter_1_node_0', 'chapter_1_node_1']));
      expect(model.streak['streak_count'], equals(5));
    });

    test(
        'restoreFromBackupModel restores v1 format into v2 canonical keys and DB safely',
        () async {
      final v1Model = CloudBackupModel(
        schemaVersion: 1,
        timestamp: '2023-10-27T10:00:00.000Z',
        cardProgress: [
          {
            'wordId': 101,
            'easeFactor': 2.8,
            'interval': 10,
            'repetitions': 4,
            'nextReviewDate': DateTime.now().toIso8601String(),
            'isHidden': false,
            'lastRating': 4,
          }
        ],
        scriptProgress: [],
        streak: {'streak_count': 12},
        settings: {
          'auto_play_thai': false,
          'show_phonetics': true,
          'completed_adventure_nodes': jsonEncode(
              ['chapter_1_node_0', 'chapter_1_node_1', 'chapter_1_node_2']),
        },
      );

      final report = await backupService.restoreFromBackupModel(v1Model);
      expect(report.restoredCount, equals(1));
      expect(report.skippedCount, equals(0));

      // Verify DB progress updated
      final updatedProg = await (db.select(db.cardProgress)
            ..where((p) => p.wordId.equals(101)))
          .getSingle();
      expect(updatedProg.repetitions, equals(4));
      expect(updatedProg.interval, equals(10));

      // Verify SharedPreferences migrated to canonical keys
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('streak_count'), equals(12));
      expect(prefs.getBool(AppSettingsState.autoPlayKey), isFalse);
      expect(prefs.getBool(AppSettingsState.showPhoneticsKey), isTrue);
      expect(prefs.getStringList(AppSettingsState.completedNodesKey),
          equals(['chapter_1_node_0', 'chapter_1_node_1', 'chapter_1_node_2']));
    });

    test(
        'restoreFromBackupModel handles malformed and invalid FK records accurately',
        () async {
      await db.into(db.sentences).insert(
            const SentencesCompanion(
              id: Value(501),
              contentKey: Value('s_01_501'),
              sourceId: Value('s_01_501'),
              chapterId: Value(1),
              th: Value('สวัสดีครับ'),
              cz: Value('ahoj'),
              sk: Value('ahoj'),
            ),
          );

      final modelWithCorruptRecords = CloudBackupModel(
        schemaVersion: 2,
        timestamp: '2026-11-13T10:00:00.000Z',
        cardProgress: [
          // 1. Valid card (wordId 101 exists)
          {
            'wordId': 101,
            'easeFactor': 2.5,
            'interval': 5,
            'repetitions': 3,
            'nextReviewDate': DateTime.now().toIso8601String(),
            'isHidden': false,
            'lastRating': 3,
          },
          // 2. Malformed card
          {
            'wordId': 'not_an_int',
            'easeFactor': 'invalid',
          },
          // 3. Orphaned / invalid FK card (wordId 9999 does not exist)
          {
            'wordId': 9999,
            'easeFactor': 2.5,
            'interval': 1,
            'repetitions': 1,
            'nextReviewDate': DateTime.now().toIso8601String(),
          },
        ],
        sentenceProgress: [
          // 4. Valid sentence (sentenceId 501 exists)
          {
            'sentenceId': 501,
            'easeFactor': 2.5,
            'interval': 2,
            'repetitions': 1,
            'nextReviewDate': DateTime.now().toIso8601String(),
          },
          // 5. Malformed sentence
          {
            'sentenceId': 'invalid',
          },
          // 6. Invalid FK sentence (sentenceId 9999 does not exist)
          {
            'sentenceId': 9999,
            'easeFactor': 2.5,
            'interval': 1,
            'repetitions': 1,
            'nextReviewDate': DateTime.now().toIso8601String(),
          },
        ],
        scriptProgress: [
          // 7. Malformed script progress
          {
            'charId': 12345,
            'readingEaseFactor': 'not_a_double',
          },
        ],
        storyProgress: [
          // 8. Invalid FK story progress (chapterId 9999 does not exist)
          {
            'chapterId': 9999,
            'nodeIndex': 0,
            'status': 'completed',
          },
        ],
        npcAffinity: [],
        storyJournalEntries: [],
        streak: {'streak_count': 7},
        settings: {
          // 9. Malformed completed_nodes JSON
          AppSettingsState.completedNodesKey: '{invalid json',
        },
      );

      final report =
          await backupService.restoreFromBackupModel(modelWithCorruptRecords);

      expect(report.restoredCount, equals(2));
      expect(report.skippedCount, equals(7));
      expect(report.warnings.length, equals(7));

      // Preserved valid rows in DB
      final card = await (db.select(db.cardProgress)
            ..where((p) => p.wordId.equals(101)))
          .getSingle();
      expect(card.interval, equals(5));
      expect(card.repetitions, equals(3));

      final sentence = await (db.select(db.sentenceProgress)
            ..where((p) => p.sentenceId.equals(501)))
          .getSingle();
      expect(sentence.interval, equals(2));
      expect(sentence.repetitions, equals(1));

      // Invalid rows never made it into DB
      final cardOrphan = await (db.select(db.cardProgress)
            ..where((p) => p.wordId.equals(9999)))
          .getSingleOrNull();
      expect(cardOrphan, isNull);

      final sentenceOrphan = await (db.select(db.sentenceProgress)
            ..where((p) => p.sentenceId.equals(9999)))
          .getSingleOrNull();
      expect(sentenceOrphan, isNull);
    });
  });

  group('T10: AppTexts Clean Localization in All Four Locales', () {
    test(
        'Returns appropriate language for all 4 supported locales and safe default',
        () {
      for (final locale in ['sk', 'cz', 'en', 'th']) {
        expect(AppTexts.tabAdventure(locale), isNotEmpty);
        expect(AppTexts.tabAlphabet(locale), isNotEmpty);
        expect(AppTexts.tabFlashcards(locale), isNotEmpty);
        expect(AppTexts.correct(locale), isNotEmpty);
        expect(AppTexts.wrong(locale), isNotEmpty);
        expect(AppTexts.continueButton(locale), isNotEmpty);
      }

      // Exact matches
      expect(AppTexts.tabAdventure('sk'), equals('Dobrodružstvo'));
      expect(AppTexts.tabAdventure('cz'), equals('Dobrodružství'));
      expect(AppTexts.tabAdventure('en'), equals('Adventure'));
      expect(AppTexts.tabAdventure('th'), equals('การผจญภัย'));

      // Unknown fallback defaults safely to Slovak
      expect(AppTexts.tabAdventure('de'), equals('Dobrodružstvo'));
      expect(AppTexts.tabAdventure('fr'), equals('Dobrodružstvo'));
    });
  });
}
