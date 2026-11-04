import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/ui/widgets/flashcard_widget.dart';
import 'package:thajcina/ui/widgets/study_workload_widget.dart';
import 'package:thajcina/models/study_workload.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/widgets/word_bottom_sheet.dart';

void main() {
  testWidgets(
      'FlashcardWidget displays front initially, then flips to back on tap',
      (WidgetTester tester) async {
    const word = Word(
      id: 1,
      chapterId: 1,
      cz: 'Front CZ',
      sk: 'Front SK',
      th: 'Back TH',
      czph: 'Back CZPH',
      skph: 'Back SKPH',
      en: '',
      );

    bool flippedState = false;

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(builder: (context, setState) {
              return FlashcardWidget(
                word: word,
                onFlip: (isFlipped) {
                  setState(() {
                    flippedState = isFlipped;
                  });
                },
              );
            }),
          ),
        ),
      ),
    );

    // Front should be visible initially
    expect(find.text('Front CZ'), findsOneWidget);
    expect(find.text('Front SK'), findsOneWidget);
    expect(find.text('Back TH'), findsNothing);

    // Tap to flip
    await tester.tap(find.byType(FlashcardWidget));
    await tester.pumpAndSettle();

    // Verify it flipped
    expect(flippedState, isTrue);
    expect(find.text('Back TH'), findsOneWidget);
    expect(find.text('Back CZPH'), findsOneWidget);
  });

  testWidgets('StudyWorkloadWidget renders correctly with data',
      (WidgetTester tester) async {
    final mockWorkload = StudyWorkload(
      dueCount: 5,
      newCount: 10,
      studiedToday: 15,
      streakDays: 3,
      dailyGoal: 20,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          studyWorkloadProvider
              .overrideWith((ref) => Future.value(mockWorkload)),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: StudyWorkloadWidget(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify workload stats render
    expect(find.textContaining('Streak'), findsWidgets);
  });

  testWidgets('WordBottomSheet renders correctly', (WidgetTester tester) async {
    const word = Word(
      id: 1,
      chapterId: 1,
      cz: 'Bottom CZ',
      sk: 'Bottom SK',
      th: 'Bottom TH',
      czph: 'Bottom CZPH',
      skph: 'Bottom SKPH',
      en: '',
      );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => ElevatedButton(
                onPressed: () {
                  WordBottomSheet.show(context, ref, word);
                },
                child: const Text('Show'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Show'));
    await tester.pumpAndSettle();

    expect(find.text('Bottom SKPH'), findsOneWidget);
    expect(find.text('Bottom TH'), findsOneWidget);
    expect(find.text('Bottom SK'), findsOneWidget);
    expect(find.text('Bottom CZ'), findsNothing);
  });
}
