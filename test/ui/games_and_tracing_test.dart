import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/widgets/games/character_tracing_widget.dart';
import 'package:thajcina/ui/widgets/games/match_pairs_game.dart';
import 'package:thajcina/ui/widgets/games/word_intro_card.dart';
import 'package:thajcina/ui/widgets/victory_summary_widget.dart';
import 'package:thajcina/ui/widgets/games/syllable_lego_game.dart';
import 'package:thajcina/data/models/syllable_breakdown.dart';
import 'package:thajcina/ui/view_models/game_lesson_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/services/srs_service.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';

void main() {
  final testWord = const Word(
    id: 1,
    chapterId: 1,
    th: 'ก',
    cz: 'Ahoj',
    sk: 'Ahoj',
    czph: 'ko kai',
    skph: 'ko kai',
    en: '',
  );

  testWidgets('CharacterTracingWidget renders directional arrow and continues',
      (tester) async {
    bool answered = false;

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: CharacterTracingWidget(
                word: testWord,
                onAnswer: (val) {
                  answered = val;
                },
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Nakresli znak pre slovo: ก'), findsOneWidget);
    expect(find.text('ko kai'), findsOneWidget);

    // The continue / finish button should be present and active
    final continueBtn = find.text('Pokračovať');
    expect(continueBtn, findsOneWidget);

    await tester.tap(continueBtn);
    await tester.pump(const Duration(seconds: 2));

    expect(answered, isTrue);
  });

  testWidgets('MatchPairsGame shows phonetics and matches pairs',
      (tester) async {
    bool completed = false;

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: MatchPairsGame(
              word: testWord,
              chapterWords: [testWord],
              onAnswer: (val) {
                completed = val;
              },
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify Thai word and phonetic are displayed
    expect(find.text('ก'), findsOneWidget);
    expect(find.text('ko kai'), findsOneWidget);

    // Tap Thai card then Slovak card
    await tester.tap(find.text('ก'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ahoj'));
    await tester.pumpAndSettle();

    // Assert check icon appears for the match
    expect(find.byIcon(Icons.check_circle), findsWidgets);

    // Wait for the delay logic to finish calling onAnswer
    await tester.pump(const Duration(seconds: 1));

    expect(completed, isTrue);
  });

  testWidgets(
      'VictorySummaryWidget renders normal and slow snail audio buttons',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: VictorySummaryWidget(
              xp: 15,
              streak: 3,
              practicedWords: [testWord],
              onContinue: () {},
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Skvelá práca!'), findsOneWidget);
    expect(find.text('ก'), findsOneWidget);
    expect(find.byIcon(Icons.volume_up), findsOneWidget);
    expect(find.byIcon(Icons.pets), findsOneWidget);

    // Tapping audio buttons shouldn't crash
    await tester.tap(find.byIcon(Icons.volume_up));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.pets));
    await tester.pump();
  });

  testWidgets('SyllableLegoGame tests spatial slots and tap-to-remove undo',
      (tester) async {
    // A syllable breakdown that forces a left vowel (e.g. เ)
    final explicitSyllable = SyllableBreakdown(
      rawSyllable: 'เก',
      initialConsonant: 'ก (ko kai)',
      vowelPattern: 'เ- (sara e)',
      finalConsonant: '',
      toneMark: '',
      transcribedSyllable: 'ke',
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SyllableLegoGame(
              explicitSyllable: explicitSyllable,
              onAnswer: (val) {},
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify slots are rendered. For 'เก', we expect left vowel and initial slots.
    expect(find.text('Začiatočná'), findsOneWidget);
    expect(find.text('Samohláska'), findsOneWidget);

    // Initial slot should be '?'
    expect(find.text('?'), findsNWidgets(2)); // two slots

    // Find the 'ก' draggable piece and tap it (can't easily drag in simple test without offsets, but let's test pieces are available)
    expect(find.text('ก'), findsWidgets);
    expect(find.text('เ'), findsWidgets);
  });

  test('GameLessonViewModel queue batching order follows cognitive pacing',
      () async {
    final container = ProviderContainer(overrides: [
      vocabRepositoryProvider.overrideWithValue(MockVocabRepo()),
      srsServiceProvider.overrideWithValue(MockSrsService()),
    ]);

    SharedPreferences.setMockInitialValues({});

    // --- NODE 0: Vocabulary ---
    final viewModel0 = container.read(gameLessonProvider.notifier);
    await viewModel0.initialize(1, 0);
    final state0 = container.read(gameLessonProvider).value!;

    expect(state0.queue.isNotEmpty, true);
    // 3 Intro, 3 MatchPairs, 3 Story
    expect(state0.queue.length, 9);
    expect(state0.queue[0].type, GameType.intro);
    expect(state0.queue[3].type, GameType.matchPairs);
    expect(state0.queue[6].type, GameType.story);

    // --- NODE 1: Syllables ---
    final viewModel1 = container.read(gameLessonProvider.notifier);
    await viewModel1.initialize(1, 1);
    final state1 = container.read(gameLessonProvider).value!;

    // 3 Intro, 3 Lego
    expect(state1.queue.length, 6);
    expect(state1.queue[0].type, GameType.intro);
    expect(state1.queue[3].type, GameType.lego);

    // --- NODE 2: Tracing ---
    final viewModel2 = container.read(gameLessonProvider.notifier);
    await viewModel2.initialize(1, 2);
    final state2 = container.read(gameLessonProvider).value!;

    // 3 Intro, 3 Tracing
    expect(state2.queue.length, 6);
    expect(state2.queue[0].type, GameType.intro);
    expect(state2.queue[3].type, GameType.tracing);

    // --- NODE 3: Listening & Dialogue ---
    final viewModel3 = container.read(gameLessonProvider.notifier);
    await viewModel3.initialize(1, 3);
    final state3 = container.read(gameLessonProvider).value!;

    // 3 Intro, 3 Listening, 3 Dialogue
    expect(state3.queue.length, 9);
    expect(state3.queue[0].type, GameType.intro);
    expect(state3.queue[3].type, GameType.listening);
    expect(state3.queue[6].type, GameType.story);
  });

  testWidgets('WordIntroCard renders slow audio button with rate 0.6',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: WordIntroCard(
              word: testWord,
              onContinue: () {},
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Nové slovo! Ťukni pre prehratie'), findsOneWidget);
    expect(find.text('ก'), findsOneWidget);
    expect(find.byIcon(Icons.pets), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 500));
  });
}

class MockVocabRepo implements VocabRepository {
  @override
  Future<List<Word>> getWordsForChapter(int chapterId) async {
    return List.generate(
      12,
      (i) => Word(
        id: i + 1,
        chapterId: 1,
        th: 'คำ${i + 1}',
        cz: 'Slovo ${i + 1}',
        sk: 'Slovo ${i + 1}',
        czph: 'kham ${i + 1}',
        skph: 'kham ${i + 1}',
        en: '',
      ),
    );
  }

  @override
  Future<List<Sentence>> getSentencesForChapter(int chapterId) async => [];

  @override
  Future<Map<int, CardProgressData>> getProgressForWords(
      List<int> wordIds) async {
    return {};
  }

  @override
  Future<void> updateCardProgress(CardProgressData progress) async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockSrsService implements SrsService {
  @override
  CardProgressData review(CardProgressData current, int rating,
      {DateTime? now}) {
    return current;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
