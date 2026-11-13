import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/ui/widgets/drills/speed_quiz_widget.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      'language_preference': 'sk',
    });
  });

  Widget buildTestWidget(List<Word> words, Function(int, int) onComplete) {
    return ProviderScope(
      child: MaterialApp(
        home: Scaffold(
          body: SpeedQuizWidget(
            chapterWords: words,
            onComplete: onComplete,
          ),
        ),
      ),
    );
  }

  final sampleWords = [
    Word(
      id: 1,
      chapterId: 1,
      th: 'แมว',
      cz: 'kočka',
      sk: 'mačka',
      czph: 'määo',
      skph: 'määo',
      en: 'cat',
    ),
    Word(
      id: 2,
      chapterId: 1,
      th: 'หมา',
      cz: 'pes',
      sk: 'pes',
      czph: 'mǎa',
      skph: 'mǎa',
      en: 'dog',
    ),
    Word(
      id: 3,
      chapterId: 1,
      th: 'นก',
      cz: 'pták',
      sk: 'vták',
      czph: 'nók',
      skph: 'nók',
      en: 'bird',
    ),
    Word(
      id: 4,
      chapterId: 1,
      th: 'ปลา',
      cz: 'ryba',
      sk: 'ryba',
      czph: 'plaa',
      skph: 'plaa',
      en: 'fish',
    ),
  ];

  testWidgets('Renders correctly with timer, score, and card',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildTestWidget(sampleWords, (score, streak) {}));
    await tester.pump();

    expect(find.text('60'), findsOneWidget); // Initial timer
    expect(find.text('Score: 0'), findsOneWidget); // Initial score

    // One of the Thai words should be displayed
    final wordText = find.byWidgetPredicate((widget) =>
        widget is Text && sampleWords.map((w) => w.th).contains(widget.data));
    expect(wordText, findsOneWidget);

    // The options should be displayed
    expect(find.byType(ElevatedButton), findsWidgets);
  });

  testWidgets('Timer counts down correctly', (WidgetTester tester) async {
    await tester.pumpWidget(buildTestWidget(sampleWords, (score, streak) {}));
    await tester.pump();

    expect(find.text('60'), findsOneWidget);

    // Advance time by 2 seconds
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('58'), findsOneWidget);
  });

  testWidgets(
      'Correct answer increases streak and score, incorrect resets streak',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildTestWidget(sampleWords, (score, streak) {}));
    await tester.pump();

    // Find the displayed Thai word
    final wordWidgets = tester.widgetList<Text>(find.byType(Text)).toList();
    final displayedThai = wordWidgets
        .firstWhere((w) => sampleWords.map((word) => word.th).contains(w.data))
        .data;

    final currentWord = sampleWords.firstWhere((w) => w.th == displayedThai);
    final correctSk = currentWord.sk;

    // Tap the correct answer
    await tester.tap(find.text(correctSk));
    await tester.pump();

    // Score should be 10, Streak should be 1
    expect(find.text('Score: 10'), findsOneWidget);

    // Tap an incorrect answer
    final newWordWidgets = tester.widgetList<Text>(find.byType(Text)).toList();
    final newDisplayedThai = newWordWidgets
        .firstWhere((w) => sampleWords.map((word) => word.th).contains(w.data))
        .data;

    final nextWord = sampleWords.firstWhere((w) => w.th == newDisplayedThai);
    final incorrectSk = sampleWords.firstWhere((w) => w.th != nextWord.th).sk;

    await tester.tap(find.text(incorrectSk));
    await tester.pump();

    // Score remains 10 (incorrect answer), Streak should be reset (no multiplier shown since streak is 0)
    expect(find.text('Score: 10'), findsOneWidget);
    expect(find.textContaining('Multiplier'), findsNothing);
  });

  testWidgets('Completes and calls callback when timer reaches 0',
      (WidgetTester tester) async {
    int finalScore = -1;
    int finalStreak = -1;

    await tester.pumpWidget(buildTestWidget(sampleWords, (score, streak) {
      finalScore = score;
      finalStreak = streak;
    }));
    await tester.pump();

    // Fast-forward slightly past 60 seconds to ensure the timer ticks down completely
    for (int i = 0; i <= 60; i++) {
      await tester.pump(const Duration(seconds: 1));
    }

    expect(finalScore, 0);
    expect(finalStreak, 0);
  });
}
