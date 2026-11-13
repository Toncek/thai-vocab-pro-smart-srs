import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/ui/widgets/tone_discrimination_game_widget.dart';
import 'package:thajcina/ui/theme/app_theme.dart';

void main() {
  Widget createTestWidget(
      List<TonePairQuestion> questions, Function(int, int) onGameComplete) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(
        body: ToneDiscriminationGameWidget(
          questions: questions,
          onGameComplete: onGameComplete,
        ),
      ),
    );
  }

  testWidgets('displays first question correctly', (WidgetTester tester) async {
    final questions = [
      const TonePairQuestion(
        id: '1',
        promptWord: 'ปา',
        toneA: 'mid',
        wordA: 'ปา',
        toneB: 'low',
        wordB: 'ป่า',
        correctWordIndex: 0,
      ),
    ];

    await tester.pumpWidget(createTestWidget(questions, (s, t) {}));

    expect(find.text('Question 1 of 1'), findsOneWidget);
    expect(find.text('Score: 0'), findsOneWidget);
    expect(find.text('ปา'), findsNWidgets(2)); // Prompt + WordA
    expect(find.text('ป่า'), findsOneWidget); // WordB
    expect(find.text('mid'), findsOneWidget);
    expect(find.text('low'), findsOneWidget);
  });

  testWidgets(
      'selects correct option increments score and shows positive feedback',
      (WidgetTester tester) async {
    final questions = [
      const TonePairQuestion(
        id: '1',
        promptWord: 'ปา',
        toneA: 'mid',
        wordA: 'ปา',
        toneB: 'low',
        wordB: 'ป่า',
        correctWordIndex: 0,
      ),
    ];

    await tester.pumpWidget(createTestWidget(questions, (s, t) {}));

    // Select correct option

    // Tap the specific option card (wordA)
    final optionCard = find.widgetWithText(InkWell, 'ปา');
    await tester.tap(optionCard);
    await tester.pumpAndSettle();

    expect(find.text('Score: 1'), findsOneWidget);
    expect(find.text('Correct!'), findsOneWidget);
    expect(find.text('Next Question'), findsNothing);
    expect(find.text('Finish Game'), findsOneWidget);
  });

  testWidgets('selects wrong option shows negative feedback',
      (WidgetTester tester) async {
    final questions = [
      const TonePairQuestion(
        id: '1',
        promptWord: 'ปา',
        toneA: 'mid',
        wordA: 'ปา',
        toneB: 'low',
        wordB: 'ป่า',
        correctWordIndex: 0,
      ),
    ];

    await tester.pumpWidget(createTestWidget(questions, (s, t) {}));

    // Select wrong option
    final optionCard = find.widgetWithText(InkWell, 'ป่า');
    await tester.tap(optionCard);
    await tester.pumpAndSettle();

    expect(find.text('Score: 0'), findsOneWidget);
    expect(find.text('Incorrect!'), findsOneWidget);
    expect(find.text('The correct answer is ปา'), findsOneWidget);
    expect(find.text('Finish Game'), findsOneWidget);
  });

  testWidgets('advances to next question', (WidgetTester tester) async {
    final questions = [
      const TonePairQuestion(
        id: '1',
        promptWord: 'ปา',
        toneA: 'mid',
        wordA: 'ปา',
        toneB: 'low',
        wordB: 'ป่า',
        correctWordIndex: 0,
      ),
      const TonePairQuestion(
        id: '2',
        promptWord: 'ป้า',
        toneA: 'low',
        wordA: 'ป่า',
        toneB: 'falling',
        wordB: 'ป้า',
        correctWordIndex: 1,
      ),
    ];

    await tester.pumpWidget(createTestWidget(questions, (s, t) {}));

    // Select first option
    final optionCard1 = find.widgetWithText(InkWell, 'ปา');
    await tester.tap(optionCard1);
    await tester.pumpAndSettle();

    // Tap Next Question
    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();

    expect(find.text('Question 2 of 2'), findsOneWidget);
    expect(find.text('Score: 1'), findsOneWidget);
    expect(find.text('ป้า'), findsNWidgets(2)); // Prompt + WordB
  });

  testWidgets('calls onGameComplete with correct score',
      (WidgetTester tester) async {
    final questions = [
      const TonePairQuestion(
        id: '1',
        promptWord: 'ปา',
        toneA: 'mid',
        wordA: 'ปา',
        toneB: 'low',
        wordB: 'ป่า',
        correctWordIndex: 0,
      ),
      const TonePairQuestion(
        id: '2',
        promptWord: 'ป้า',
        toneA: 'low',
        wordA: 'ป่า',
        toneB: 'falling',
        wordB: 'ป้า',
        correctWordIndex: 1,
      ),
    ];

    int finalScore = -1;
    int totalQuestions = -1;

    await tester.pumpWidget(createTestWidget(questions, (s, t) {
      finalScore = s;
      totalQuestions = t;
    }));

    // Question 1: correct
    await tester.tap(find.widgetWithText(InkWell, 'ปา'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();

    // Question 2: wrong
    await tester.tap(find.widgetWithText(InkWell, 'ป่า'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish Game'));
    await tester.pumpAndSettle();

    expect(finalScore, 1);
    expect(totalQuestions, 2);
  });
}
