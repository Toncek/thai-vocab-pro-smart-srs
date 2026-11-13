import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/story_content_repository.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/ui/screens/about_screen.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/utils/language_helper.dart';

class _MockVocabRepository extends VocabRepository {
  _MockVocabRepository(super.db);

  @override
  Future<CurriculumSyncReport> resyncFromAssets() async {
    return const CurriculumSyncReport(
      chaptersCount: 10,
      wordsCount: 150,
      sentencesCount: 50,
      scriptCount: 44,
      preservedCardProgressCount: 5,
      preservedSentenceProgressCount: 3,
    );
  }
}

class _TestStoryContentRepository extends StoryContentRepository {
  @override
  Future<void> load({String? jsonString}) async {}
}

class _FailingVocabRepository extends VocabRepository {
  _FailingVocabRepository(super.db);

  @override
  Future<CurriculumSyncReport> resyncFromAssets() async {
    throw Exception('Simulated curriculum asset read failure (TASK-003)');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late VocabRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(DatabaseConnection(NativeDatabase.memory()));
    repo = VocabRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('VocabRepository resyncFromAssets unit tests (TASK-003)', () {
    test(
        'resyncFromAssets populates curriculum and preserves CardProgress, SentenceProgress, ScriptProgress',
        () async {
      // 1. Pre-seed database with a word, sentence, and script entry with user SRS progress
      await db.into(db.chapters).insert(
            ChaptersCompanion.insert(
              id: const Value(1),
              name: 'Old Name',
              orderIndex: 1,
            ),
          );

      await db.into(db.words).insert(
            WordsCompanion.insert(
              id: const Value(1001),
              chapterId: 1,
              cz: 'ahoj',
              sk: 'ahoj',
              th: 'สวัสดี',
              czph: 'sawatdee',
              skph: 'sawatdee',
            ),
          );

      await db.into(db.cardProgress).insert(
            CardProgressCompanion.insert(
              wordId: const Value(1001),
              interval: 14,
              easeFactor: 2.8,
              repetitions: 6,
              nextReviewDate: DateTime.now().add(const Duration(days: 14)),
              lapseCount: const Value(1),
            ),
          );

      await db.into(db.sentences).insert(
            SentencesCompanion.insert(
              id: const Value(1),
              contentKey: 's_1_0',
              chapterId: 1,
              sourceId: 's_1_0',
              th: 'สวัสดีครับ',
              cz: 'dobrý den',
              sk: 'dobrý deň',
              czph: const Value('sawatdee khrap'),
              skph: const Value('sawatdee khrap'),
            ),
          );

      await db.into(db.sentenceProgress).insert(
            SentenceProgressCompanion.insert(
              sentenceId: const Value(1),
              interval: const Value(10),
              easeFactor: const Value(2.7),
              repetitions: const Value(4),
              nextReviewDate: DateTime.now().add(const Duration(days: 10)),
              lapseCount: const Value(0),
            ),
          );

      await db.into(db.scriptProgress).insert(
            ScriptProgressCompanion.insert(
              charId: 'ก',
              readingInterval: const Value(21),
              writingInterval: const Value(14),
              readingEaseFactor: const Value(2.9),
              readingNextReviewDate:
                  DateTime.now().add(const Duration(days: 21)),
              writingNextReviewDate:
                  DateTime.now().add(const Duration(days: 14)),
            ),
          );

      // 2. Perform resync
      final report = await repo.resyncFromAssets();

      // 3. Verify report counts
      expect(report.chaptersCount, greaterThanOrEqualTo(1));
      expect(report.wordsCount, greaterThanOrEqualTo(1));
      expect(report.sentencesCount, greaterThanOrEqualTo(1));
      expect(report.scriptCount, greaterThanOrEqualTo(1));
      expect(report.preservedCardProgressCount, 1);
      expect(report.preservedSentenceProgressCount, 1);

      // 4. Verify user SRS progress on words was preserved intact
      final cardProgress = await (db.select(db.cardProgress)
            ..where((p) => p.wordId.equals(1001)))
          .getSingle();
      expect(cardProgress.interval, 14);
      expect(cardProgress.easeFactor, 2.8);
      expect(cardProgress.repetitions, 6);
      expect(cardProgress.lapseCount, 1);

      // 5. Verify user SRS progress on sentences was preserved intact
      final sentenceProgress = await (db.select(db.sentenceProgress)
            ..where((p) => p.sentenceId.equals(1)))
          .getSingle();
      expect(sentenceProgress.interval, 10);
      expect(sentenceProgress.easeFactor, 2.7);
      expect(sentenceProgress.repetitions, 4);

      // 6. Verify user SRS progress on script elements was preserved intact
      final scriptProgress = await (db.select(db.scriptProgress)
            ..where((p) => p.charId.equals('ก')))
          .getSingle();
      expect(scriptProgress.readingInterval, 21);
      expect(scriptProgress.writingInterval, 14);
      expect(scriptProgress.readingEaseFactor, 2.9);
    });
  });

  group('AboutScreen curriculum re-sync widget tests (TASK-003)', () {
    testWidgets(
        'renders localized re-sync button and shows inline success feedback with updated version',
        (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({
        'synced_content_version': '1.0.0',
        'language_preference': 'sk',
      });

      final mockRepo = _MockVocabRepository(db);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            vocabRepositoryProvider.overrideWithValue(mockRepo),
            storyContentRepositoryProvider
                .overrideWith((ref) => _TestStoryContentRepository()),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const AboutScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify re-sync button is visible with localized text
      final buttonFinder =
          find.byKey(const ValueKey('resync_curriculum_button'));
      expect(buttonFinder, findsOneWidget);
      expect(
          find.text(AppTexts.resyncCurriculumButton('sk')), findsOneWidget);

      // Initially, no inline feedback box
      expect(
          find.byKey(const ValueKey('resync_feedback_box')), findsNothing);

      // Scroll to button and tap it
      await tester.ensureVisible(buttonFinder);
      await tester.tap(buttonFinder);
      await tester.pump(); // Start async work
      for (int i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (find
            .byKey(const ValueKey('resync_feedback_box'))
            .evaluate()
            .isNotEmpty) {
          break;
        }
      }

      // Verify inline feedback appears with success text
      expect(
          find.byKey(const ValueKey('resync_feedback_box')), findsOneWidget);
      expect(find.textContaining(AppTexts.resyncCurriculumSuccess('sk')),
          findsWidgets);

      // Verify SharedPreferences synced_content_version was updated
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('synced_content_version'), kCurrentContentVersion);
    });

    testWidgets(
        'handles re-sync failure safely with localized error and zero raw exception leak',
        (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({
        'synced_content_version': '1.0.0',
        'language_preference': 'en',
      });

      final failingRepo = _FailingVocabRepository(db);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            vocabRepositoryProvider.overrideWithValue(failingRepo),
            storyContentRepositoryProvider
                .overrideWith((ref) => _TestStoryContentRepository()),
            languageProvider.overrideWith(() => LanguageNotifier()),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const AboutScreen(),
          ),
        ),
      );

      // Allow language preference to load
      await tester.pumpAndSettle();

      final buttonFinder =
          find.byKey(const ValueKey('resync_curriculum_button'));
      expect(buttonFinder, findsOneWidget);

      // Tap re-sync button
      await tester.ensureVisible(buttonFinder);
      await tester.tap(buttonFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      // Verify inline feedback box shows safe localized error
      expect(
          find.byKey(const ValueKey('resync_feedback_box')), findsOneWidget);
      expect(find.text(AppTexts.resyncCurriculumError('en')), findsWidgets);

      // Verify ZERO raw exception text is exposed in the UI
      expect(
          find.textContaining('Simulated curriculum asset read failure'),
          findsNothing);
      expect(find.textContaining('Exception:'), findsNothing);
    });
  });
}
