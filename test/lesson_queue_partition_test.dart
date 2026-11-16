import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/story_content_repository.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/story_service.dart';
import 'package:thajcina/ui/view_models/game_lesson_view_model.dart';
import 'package:thajcina/ui/widgets/games/sentence_word_bank_game.dart';
import 'package:flutter/material.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('T06: Balanced Four-Way Vocabulary Partitioning', () {
    test(
        'Partitions deterministic edge cases: 0, 1, 2, 3, 4, 5, 17, 20, 25, 30',
        () {
      final testCases = [0, 1, 2, 3, 4, 5, 17, 20, 25, 30];

      for (final total in testCases) {
        final items = List.generate(total, (i) => i);
        final partitions = GameLessonViewModel.partitionFourWay(items);

        expect(partitions.length, equals(4),
            reason:
                'Should always produce exactly 4 partitions for total=$total');

        final union = <int>{};
        int sumSizes = 0;
        for (int node = 0; node < 4; node++) {
          final part = partitions[node];
          sumSizes += part.length;
          for (final item in part) {
            final added = union.add(item);
            expect(added, isTrue,
                reason:
                    'Item $item should appear at most once (no duplicates)');
          }
        }

        expect(sumSizes, equals(total),
            reason:
                'Sum of partition sizes should equal total for total=$total');
        expect(union.length, equals(total),
            reason: 'Every item 0..total-1 should be present (no omissions)');

        // Check balance: max size and min size should differ by at most 1
        final sizes = partitions.map((p) => p.length).toList();
        final minSize = sizes.reduce((a, b) => a < b ? a : b);
        final maxSize = sizes.reduce((a, b) => a > b ? a : b);
        expect(maxSize - minSize, lessThanOrEqualTo(1),
            reason: 'Partitions must be balanced (diff <= 1) for total=$total');
      }
    });

    test('Specific partition sizes match mathematical expectation', () {
      // Total 5 -> sizes: 2, 1, 1, 1
      final p5 =
          GameLessonViewModel.partitionFourWay(List.generate(5, (i) => i));
      expect(p5.map((p) => p.length).toList(), equals([2, 1, 1, 1]));

      // Total 17 -> base 4, rem 1 -> sizes: 5, 4, 4, 4
      final p17 =
          GameLessonViewModel.partitionFourWay(List.generate(17, (i) => i));
      expect(p17.map((p) => p.length).toList(), equals([5, 4, 4, 4]));

      // Total 20 -> base 5, rem 0 -> sizes: 5, 5, 5, 5
      final p20 =
          GameLessonViewModel.partitionFourWay(List.generate(20, (i) => i));
      expect(p20.map((p) => p.length).toList(), equals([5, 5, 5, 5]));

      // Total 25 -> base 6, rem 1 -> sizes: 7, 6, 6, 6
      final p25 =
          GameLessonViewModel.partitionFourWay(List.generate(25, (i) => i));
      expect(p25.map((p) => p.length).toList(), equals([7, 6, 6, 6]));

      // Total 30 -> base 7, rem 2 -> sizes: 8, 8, 7, 7
      final p30 =
          GameLessonViewModel.partitionFourWay(List.generate(30, (i) => i));
      expect(p30.map((p) => p.length).toList(), equals([8, 8, 7, 7]));
    });
  });

  group('T06: Sentence SRS & Question Routing', () {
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
      await db.into(db.chapters).insert(ChaptersCompanion.insert(
            id: const Value(1),
            name: 'Kapitola 1',
            orderIndex: 0,
          ));

      // Seed 4 words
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

      // Seed 1 reviewed sentence with valid segments
      await db.into(db.sentences).insert(SentencesCompanion.insert(
            id: const Value(1),
            contentKey: 's_01_01',
            chapterId: 1,
            sourceId: 's_01_01',
            th: 'สวัสดีครับ',
            cz: 'Dobrý den',
            sk: 'Dobrý deň',
            czph: const Value('sawatdii khrap'),
            skph: const Value('sawatdii khrap'),
            segmentsJson: const Value('["สวัสดี", "ครับ"]'),
          ));

      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          vocabRepositoryProvider.overrideWithValue(vocabRepo),
          storyServiceProvider.overrideWithValue(storyService),
        ],
      );

      // Ensure appSettings is initialized before lesson execution
      await container.read(appSettingsStateProvider.future);
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test('Sentences never appear in Words table queries', () async {
      final words = await vocabRepo.getWordsForChapter(1);
      expect(words.length, equals(4));
      expect(words.any((w) => w.th == 'สวัสดีครับ'), isFalse);

      final sentences = await vocabRepo.getSentencesForChapter(1);
      expect(sentences.length, equals(1));
      expect(sentences.first.th, equals('สวัสดีครับ'));
    });

    test('Node 3 includes SentenceQuestion from reviewed Sentences table',
        () async {
      final vm = container.read(gameLessonProvider.notifier);
      await vm.initialize(1, 3);

      final state = container.read(gameLessonProvider).value!;
      expect(state.queue.isNotEmpty, isTrue);

      final sentenceQuestions =
          state.queue.whereType<SentenceQuestion>().toList();
      expect(sentenceQuestions.length, equals(1));
      expect(sentenceQuestions.first.sentence.th, equals('สวัสดีครับ'));
      expect(sentenceQuestions.first.segments, equals(['สวัสดี', 'ครับ']));
    });

    test(
        'Sentence answer updates SentenceProgress and never writes CardProgress',
        () async {
      final vm = container.read(gameLessonProvider.notifier);
      await vm.initialize(1, 3);

      final state = container.read(gameLessonProvider).value!;
      // Find index of sentence question
      final sIndex = state.queue.indexWhere((q) => q is SentenceQuestion);
      expect(sIndex, greaterThanOrEqualTo(0));

      // Fast forward to sentence question if needed
      for (int i = 0; i < sIndex; i++) {
        vm.submitAnswer(true);
        await Future.delayed(const Duration(milliseconds: 10));
      }

      // Submit correct answer to sentence question
      vm.submitAnswer(true);
      await Future.delayed(const Duration(milliseconds: 50));

      // Verify SentenceProgress was persisted in database
      final dbSentenceRows = await (db.select(db.sentenceProgress)
            ..where((p) => p.sentenceId.equals(1)))
          .get();
      expect(dbSentenceRows.length, equals(1));
      final sProg = dbSentenceRows.first;
      expect(sProg.repetitions, equals(1));
      expect(sProg.interval, equals(1));
      expect(sProg.lastRating, equals(3));

      // Assert no CardProgress was created for this sentence ID
      final dbCardRows = await (db.select(db.cardProgress)
            ..where((p) => p.wordId.equals(100)))
          .get();
      expect(dbCardRows, isEmpty);
    });

    test(
        'Node completion persists to StoryProgress and completedAdventureNodes',
        () async {
      final vm = container.read(gameLessonProvider.notifier);
      await vm.initialize(1, 0);

      var state = container.read(gameLessonProvider).value!;
      // Answer all questions correctly to complete lesson
      while (!state.isFinished) {
        vm.submitAnswer(true);
        await Future.delayed(const Duration(milliseconds: 10));
        state = container.read(gameLessonProvider).value!;
      }

      expect(state.isFinished, isTrue);

      // Verify StoryProgress persistence
      final storyProg = await storyService.getStoryProgress(1, 0);
      expect(storyProg, isNotNull);
      expect(storyProg!.status, equals('completed'));
      expect(storyProg.completedAt, isNotNull);

      // Verify SharedPreferences legacy compatibility
      final settings = await container.read(appSettingsStateProvider.future);
      expect(settings.completedAdventureNodes, contains('chapter_1_node_0'));
    });

    test('1x MatchPairs: Node 0 queues exactly 1 MatchPairs question per batch',
        () async {
      for (int i = 5; i <= 14; i++) {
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

      final vm = container.read(gameLessonProvider.notifier);
      await vm.initialize(1, 0);

      final state = container.read(gameLessonProvider).value!;
      final matchPairsQuestions =
          state.queue.where((q) => q.type == GameType.matchPairs).toList();
      expect(matchPairsQuestions.length, equals(1));
    });
  });

  group('T06: SentenceWordBankGame Widget Verification', () {
    testWidgets(
        'SentenceWordBankGame uses segments and reconstructs exact target',
        (tester) async {
      bool? answeredCorrectly;

      const sentence = Sentence(
        id: 1,
        contentKey: 's_01_01',
        chapterId: 1,
        sourceId: 's_01_01',
        th: 'สวัสดีครับ',
        cz: 'Dobrý den',
        sk: 'Dobrý deň',
        en: 'Hello',
        czph: 'sawatdii khrap',
        skph: 'sawatdii khrap',
        sortIndex: 0,
        difficulty: 1,
        reviewable: true,
      );

      final segments = ['สวัสดี', 'ครับ'];

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SentenceWordBankGame(
                sentence: sentence,
                segments: segments,
                chapterWords: const [],
                onAnswer: (val) {
                  answeredCorrectly = val;
                },
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tokens should be rendered as chips
      expect(find.text('สวัสดี'), findsWidgets);
      expect(find.text('ครับ'), findsWidgets);

      // Tap first token: 'สวัสดี'
      await tester.tap(find.text('สวัสดี').last);
      await tester.pumpAndSettle();

      // Tap second token: 'ครับ'
      await tester.tap(find.text('ครับ').last);
      await tester.pumpAndSettle();

      // Check button should now be enabled and tap it
      final checkButton = find.widgetWithText(ElevatedButton, 'Skontrolovať');
      expect(checkButton, findsOneWidget);
      await tester.tap(checkButton);
      await tester.pumpAndSettle();

      expect(answeredCorrectly, isTrue);
    });
  });
}
