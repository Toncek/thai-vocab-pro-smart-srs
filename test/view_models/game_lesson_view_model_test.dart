import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/chapter_with_stats.dart';
import 'package:thajcina/data/repositories/story_content_repository.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/story_service.dart';
import 'package:thajcina/ui/screens/tabs/adventure_map_tab.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/view_models/game_lesson_view_model.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';
import 'package:thajcina/utils/language_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('TASK-010: Schedule-aware SentenceProgress SRS selection in GameLessonViewModel', () {
    late AppDatabase db;
    late VocabRepository vocabRepo;
    late StoryContentRepository storyRepo;
    late StoryService storyService;
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase.forTesting(NativeDatabase.memory());
      vocabRepo = VocabRepository(db);
      storyRepo = StoryContentRepository();
      storyService = StoryService(db, storyRepo);

      // Seed chapter 1
      await db.into(db.chapters).insert(
            const ChaptersCompanion(
              id: Value(1),
              name: Value('Chapter 1'),
              orderIndex: Value(1),
            ),
          );

      // Seed 4 words for node partitioning
      for (int i = 1; i <= 4; i++) {
        await db.into(db.words).insert(WordsCompanion.insert(
              id: Value(i),
              chapterId: 1,
              th: 'คำ$i',
              cz: 'Slovo $i',
              sk: 'Slovo $i',
              czph: 'kham $i',
              skph: 'kham $i',
            ));
      }

      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          vocabRepositoryProvider.overrideWithValue(vocabRepo),
          storyServiceProvider.overrideWithValue(storyService),
        ],
      );

      await container.read(appSettingsStateProvider.future);
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test('Node 3 orders sentences: due first, new second, future/active fallback third, hidden excluded', () async {
      final now = DateTime.now();

      // Seed 4 sentences in chapter 1:
      // Sentence 10: Due
      await db.into(db.sentences).insert(SentencesCompanion.insert(
            id: const Value(10),
            contentKey: 's_01_10',
            chapterId: 1,
            sourceId: 's_01_10',
            th: 'ประโยคที่หนึ่ง',
            cz: 'Věta 1',
            sk: 'Veta 1',
            segmentsJson: const Value('["ประโยค", "ที่หนึ่ง"]'),
          ));
      await db.into(db.sentenceProgress).insert(SentenceProgressCompanion.insert(
            sentenceId: const Value(10),
            easeFactor: const Value(2.5),
            interval: const Value(1),
            repetitions: const Value(1),
            nextReviewDate: now.subtract(const Duration(days: 2)),
            lastRating: const Value(3),
            isHidden: const Value(false),
          ));

      // Sentence 20: Future / Active fallback
      await db.into(db.sentences).insert(SentencesCompanion.insert(
            id: const Value(20),
            contentKey: 's_01_20',
            chapterId: 1,
            sourceId: 's_01_20',
            th: 'ประโยคที่สอง',
            cz: 'Věta 2',
            sk: 'Veta 2',
            segmentsJson: const Value('["ประโยค", "ที่สอง"]'),
          ));
      await db.into(db.sentenceProgress).insert(SentenceProgressCompanion.insert(
            sentenceId: const Value(20),
            easeFactor: const Value(2.5),
            interval: const Value(5),
            repetitions: const Value(2),
            nextReviewDate: now.add(const Duration(days: 4)),
            lastRating: const Value(4),
            isHidden: const Value(false),
          ));

      // Sentence 30: New (no progress record or lastRating == null)
      await db.into(db.sentences).insert(SentencesCompanion.insert(
            id: const Value(30),
            contentKey: 's_01_30',
            chapterId: 1,
            sourceId: 's_01_30',
            th: 'ประโยคที่สาม',
            cz: 'Věta 3',
            sk: 'Veta 3',
            segmentsJson: const Value('["ประโยค", "ที่สาม"]'),
          ));

      // Sentence 40: Hidden (must be excluded)
      await db.into(db.sentences).insert(SentencesCompanion.insert(
            id: const Value(40),
            contentKey: 's_01_40',
            chapterId: 1,
            sourceId: 's_01_40',
            th: 'ประโยคที่สี่',
            cz: 'Věta 4',
            sk: 'Veta 4',
            segmentsJson: const Value('["ประโยค", "ที่สี่"]'),
          ));
      await db.into(db.sentenceProgress).insert(SentenceProgressCompanion.insert(
            sentenceId: const Value(40),
            easeFactor: const Value(2.5),
            interval: const Value(1),
            repetitions: const Value(1),
            nextReviewDate: now.subtract(const Duration(days: 3)),
            lastRating: const Value(3),
            isHidden: const Value(true),
          ));

      final vm = container.read(gameLessonProvider.notifier);
      await vm.initialize(1, 3);

      final state = container.read(gameLessonProvider).value!;
      final sentenceQuestions =
          state.queue.whereType<SentenceQuestion>().toList();

      // Only 3 sentences: sentence 40 is hidden and excluded
      expect(sentenceQuestions.length, equals(3));

      // Sentence 10 (due) should be first
      expect(sentenceQuestions[0].sentence.id, equals(10));
      expect(sentenceQuestions[0].sentence.th, equals('ประโยคที่หนึ่ง'));

      // Sentence 30 (new) should be second
      expect(sentenceQuestions[1].sentence.id, equals(30));
      expect(sentenceQuestions[1].sentence.th, equals('ประโยคที่สาม'));

      // Sentence 20 (future active fallback) should be third
      expect(sentenceQuestions[2].sentence.id, equals(20));
      expect(sentenceQuestions[2].sentence.th, equals('ประโยคที่สอง'));
    });

    test('Lesson completion centralizes storyService.completeNode and persists status', () async {
      // Seed 1 sentence for node 2
      await db.into(db.sentences).insert(SentencesCompanion.insert(
            id: const Value(1),
            contentKey: 's_01_01',
            chapterId: 1,
            sourceId: 's_01_01',
            th: 'สวัสดีครับ',
            cz: 'Dobrý den',
            sk: 'Dobrý deň',
            segmentsJson: const Value('["สวัสดี", "ครับ"]'),
          ));

      final vm = container.read(gameLessonProvider.notifier);
      await vm.initialize(1, 2);

      var state = container.read(gameLessonProvider).value!;
      expect(state.isFinished, isFalse);

      // Answer all questions in queue
      while (!state.isFinished) {
        vm.submitAnswer(true);
        await Future.delayed(const Duration(milliseconds: 10));
        state = container.read(gameLessonProvider).value!;
      }

      expect(state.isFinished, isTrue);

      // Verify storyService.completeNode updated DB storyProgress
      final storyProg = await storyService.getStoryProgress(1, 2);
      expect(storyProg, isNotNull);
      expect(storyProg!.status, equals('completed'));

      // Verify appSettings recorded completedAdventureNodes
      final completedNodes = container
              .read(appSettingsStateProvider)
              .value
              ?.completedAdventureNodes ??
          [];
      expect(completedNodes.contains('chapter_1_node_2'), isTrue);
    });

    test('Node 2 generates situational DialogueQuestion and answering updates SentenceProgress',
        () async {
      await db.into(db.sentences).insert(SentencesCompanion.insert(
            id: const Value(101),
            contentKey: 's_01_101',
            chapterId: 1,
            sourceId: 's_01_101',
            th: 'คุณชื่ออะไร',
            cz: 'Jak se jmenuješ',
            sk: 'Ako sa voláš',
            segmentsJson: const Value('["คุณ", "ชื่อ", "อะไร"]'),
          ));
      await db.into(db.sentences).insert(SentencesCompanion.insert(
            id: const Value(102),
            contentKey: 's_01_102',
            chapterId: 1,
            sourceId: 's_01_102',
            th: 'ผมชื่อสมชาย',
            cz: 'Jmenuji se Somchai',
            sk: 'Volám sa Somchai',
            segmentsJson: const Value('["ผม", "ชื่อ", "สมชาย"]'),
          ));

      final vm = container.read(gameLessonProvider.notifier);
      await vm.initialize(1, 2);

      final state = container.read(gameLessonProvider).value!;
      final dialogueQuestions =
          state.queue.whereType<DialogueQuestion>().toList();
      expect(dialogueQuestions.isNotEmpty, isTrue);

      final firstDialogue = dialogueQuestions.first;
      expect(firstDialogue.dialogueBundle, isNotNull);
      expect(firstDialogue.dialogueBundle!.lines.isNotEmpty, isTrue);
      expect(firstDialogue.dialogueBundle!.sourceSentenceId, equals(101));

      // practicedWords should include DialogueQuestion.focusWord
      expect(state.practicedWords.isNotEmpty, isTrue);

      // Fast-forward to the dialogue question
      final dIndex = state.queue.indexOf(firstDialogue);
      for (int i = 0; i < dIndex; i++) {
        vm.submitAnswer(true);
        await Future.delayed(const Duration(milliseconds: 10));
      }

      // Submit answer for DialogueQuestion with sourceSentenceId
      vm.submitAnswer(true);
      await Future.delayed(const Duration(milliseconds: 50));

      final sentenceProgRows = await (db.select(db.sentenceProgress)
            ..where((p) => p.sentenceId.equals(101)))
          .get();
      expect(sentenceProgRows.length, equals(1));
      expect(sentenceProgRows.first.repetitions, equals(1));
      expect(sentenceProgRows.first.lastRating, equals(3));
    });
  });

  group('TASK-014: Scoped Adventure Map lock feedback', () {
    testWidgets('Tapping locked node shows dismissible scoped banner and no global SnackBar', (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final mockChapter = ChapterWithStats(
        chapter: const Chapter(id: 1, name: 'Chapter 1', orderIndex: 1),
        newCount: 0,
        learningCount: 0,
        learnedCount: 0,
        dueCount: 0,
        totalCount: 10,
      );

      // Node 0 is not completed, so Node 1 is locked
      SharedPreferences.setMockInitialValues({
        'completed_adventure_nodes': <String>[],
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            homeChaptersProvider.overrideWith((ref) => Stream.value([mockChapter])),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(body: AdventureMapTabWidget()),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      // Initially no banner and no SnackBar
      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(Dismissible), findsNothing);

      // Node 1 (stepping stone 1) is locked because node 0 is not completed
      final node1Finder = find.text(AppTexts.node2('sk'));
      expect(node1Finder, findsOneWidget);

      await tester.ensureVisible(node1Finder);
      await tester.pump();
      await tester.tap(node1Finder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // No global SnackBar shown
      expect(find.byType(SnackBar), findsNothing);

      // Dismissible inline banner is displayed
      expect(find.byType(Dismissible), findsOneWidget);
      expect(find.textContaining('uzol 1'), findsOneWidget);

      // Dismiss the banner using close button
      final closeButtonFinder = find.byTooltip('Zavrieť');
      expect(closeButtonFinder, findsOneWidget);
      await tester.tap(closeButtonFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Banner is removed
      expect(find.byType(Dismissible), findsNothing);
    });
  });
}
