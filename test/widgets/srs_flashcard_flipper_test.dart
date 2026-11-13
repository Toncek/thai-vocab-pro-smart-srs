import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/ui/widgets/drills/srs_flashcard_flipper.dart';

class MockTtsService extends Mock implements TtsService {
  @override
  Future<void> speak(String text, {double? rate}) async {}
}

void main() {
  final mockWord = Word(
    id: 1,
    chapterId: 1,
    cz: 'pes',
    sk: 'pes',
    th: 'หมา',
    czph: 'mǎa',
    skph: 'mǎa',
    syllablesJson:
        '[{"raw_syllable": "หมา", "initial_consonant": "หม (high)", "vowel_pattern": "า", "final_consonant": "", "tone_mark": "", "transcribed_syllable": "mǎa"}]',
    en: 'dog',
  );

  testWidgets('verifies flip state on tap', (WidgetTester tester) async {
    final mockTts = MockTtsService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ttsServiceProvider.overrideWithValue(mockTts),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: SrsFlashcardFlipper(
              word: mockWord,
              onRate: (rating) {},
            ),
          ),
        ),
      ),
    );

    // Front should be visible initially.
    expect(find.text('หมา'), findsOneWidget);
    // Rating bar shouldn't be visible on the front face.
    expect(find.text('Again'), findsNothing);

    // Tap the card to flip it
    await tester.tap(find.byType(GestureDetector).first);
    await tester.pumpAndSettle();

    // Now back face elements and rating bar should be visible
    expect(find.text('mǎa'), findsOneWidget);
    expect(find.text('pes'), findsOneWidget);
    expect(find.text('dog'), findsOneWidget);

    expect(find.text('Again'), findsOneWidget);
    expect(find.text('Hard'), findsOneWidget);
    expect(find.text('Good'), findsOneWidget);
    expect(find.text('Easy'), findsOneWidget);
  });

  testWidgets('verifies rating callbacks', (WidgetTester tester) async {
    ReviewRating? ratedValue;
    final mockTts = MockTtsService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ttsServiceProvider.overrideWithValue(mockTts),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: SrsFlashcardFlipper(
              word: mockWord,
              onRate: (rating) {
                ratedValue = rating;
              },
            ),
          ),
        ),
      ),
    );

    // Tap to flip so rating buttons appear
    await tester.tap(find.byType(GestureDetector).first);
    await tester.pumpAndSettle();

    // Test Again button
    await tester.tap(find.text('Again'));
    expect(ratedValue, ReviewRating.again);

    // Test Hard button
    await tester.tap(find.text('Hard'));
    expect(ratedValue, ReviewRating.hard);

    // Test Good button
    await tester.tap(find.text('Good'));
    expect(ratedValue, ReviewRating.good);

    // Test Easy button
    await tester.tap(find.text('Easy'));
    expect(ratedValue, ReviewRating.easy);
  });
}
