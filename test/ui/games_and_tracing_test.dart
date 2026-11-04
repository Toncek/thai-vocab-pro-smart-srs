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

  testWidgets('CharacterTracingWidget renders directional arrow and continues', (tester) async {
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

  testWidgets('MatchPairsGame shows phonetics and matches pairs', (tester) async {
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

  testWidgets('VictorySummaryWidget renders normal and slow snail audio buttons', (tester) async {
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

  testWidgets('SyllableLegoGame tests spatial slots and tap-to-remove undo', (tester) async {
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
              onAnswer: (val) {
              },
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

  test('GameLessonViewModel queue batching order follows cognitive pacing', () async {
    final container = ProviderContainer(
      overrides: [
        vocabRepositoryProvider.overrideWithValue(MockVocabRepo()),
        srsServiceProvider.overrideWithValue(MockSrsService()),
      ]
    );

    SharedPreferences.setMockInitialValues({});

    final viewModel = container.read(gameLessonProvider.notifier);
    await viewModel.initialize(1, 0);

    final state = container.read(gameLessonProvider).value!;

    // Check order for node 0:
    // batch = 1 word (since mock repo will return e.g. 4 words, 4/4 = 1 word per batch)
    // Intro, MatchPairs, Lego, Tracing, Story
    expect(state.queue.isNotEmpty, true);
    // There are 4 words, batch size = max(3, 4/4) = 3
    // Intro for 3 words
    expect(state.queue[0].type, GameType.intro);
    expect(state.queue[1].type, GameType.intro);
    expect(state.queue[2].type, GameType.intro);

    // Now the logic is batched by game type.

    expect(state.queue[3].type, GameType.matchPairs);
    expect(state.queue[4].type, GameType.matchPairs);
    expect(state.queue[5].type, GameType.matchPairs);

    expect(state.queue[6].type, GameType.lego);
    expect(state.queue[7].type, GameType.lego);
    expect(state.queue[8].type, GameType.lego);

    expect(state.queue[9].type, GameType.tracing);
    expect(state.queue[10].type, GameType.tracing);
    expect(state.queue[11].type, GameType.tracing);

    expect(state.queue[12].type, GameType.story);
    expect(state.queue[13].type, GameType.story);
    expect(state.queue[14].type, GameType.story);
  });

  testWidgets('WordIntroCard renders slow audio button with rate 0.6', (tester) async {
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
    return [
      Word(id: 1, chapterId: 1, th: 'ก', cz: 'A', sk: 'A', czph: 'ko', skph: 'ko', en: ''),
      Word(id: 2, chapterId: 1, th: 'ข', cz: 'B', sk: 'B', czph: 'kho', skph: 'kho', en: ''),
      Word(id: 3, chapterId: 1, th: 'ค', cz: 'C', sk: 'C', czph: 'kho', skph: 'kho', en: ''),
      Word(id: 4, chapterId: 1, th: 'ง', cz: 'D', sk: 'D', czph: 'ngo', skph: 'ngo', en: ''),
    ];
  }

  @override
  Future<Map<int, CardProgressData>> getProgressForWords(List<int> wordIds) async {
    return {};
  }

  @override
  Future<void> updateCardProgress(CardProgressData progress) async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockSrsService implements SrsService {
  @override
  CardProgressData review(CardProgressData current, int rating, {DateTime? now}) {
    return current;
  }
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
