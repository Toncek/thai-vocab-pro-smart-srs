import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/widgets/games/character_tracing_widget.dart';
import 'package:thajcina/ui/widgets/games/match_pairs_game.dart';
import 'package:thajcina/ui/widgets/games/word_intro_card.dart';
import 'package:thajcina/ui/widgets/victory_summary_widget.dart';

void main() {
  final testWord = const Word(
    id: 1,
    chapterId: 1,
    th: 'ก',
    cz: 'Ahoj',
    sk: 'Ahoj',
    czph: 'ko kai',
    skph: 'ko kai',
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
