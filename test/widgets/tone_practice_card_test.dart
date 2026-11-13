import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/ui/widgets/drills/tone_practice_card.dart';

void main() {
  testWidgets('TonePracticeCard renders minimal pairs and handles callbacks',
      (WidgetTester tester) async {
    final pairs = [
      const ToneMinimalPair(
        word: 'เขา',
        tone: ToneContour.rising,
        romanization: 'khǎo',
        meaningEn: 'he/she/they',
        meaningSk: 'on/ona/oni',
      ),
      const ToneMinimalPair(
        word: 'เข่า',
        tone: ToneContour.low,
        romanization: 'khào',
        meaningEn: 'knee',
        meaningSk: 'koleno',
      ),
      const ToneMinimalPair(
        word: 'เข้า',
        tone: ToneContour.falling,
        romanization: 'khâo',
        meaningEn: 'to enter',
        meaningSk: 'vstúpiť',
      ),
    ];

    String? playedWord;
    String? selectedWord;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TonePracticeCard(
            pairs: pairs,
            onPlayWord: (word) => playedWord = word,
            onSelectWord: (word) => selectedWord = word,
          ),
        ),
      ),
    );

    // Verify pairs count
    expect(find.byType(ListTile), findsNWidgets(3));

    // Verify content
    expect(find.text('เขา'), findsOneWidget);
    expect(find.text('เข่า'), findsOneWidget);
    expect(find.text('เข้า'), findsOneWidget);

    expect(find.text('Rising - khǎo'), findsOneWidget);
    expect(find.text('he/she/they / on/ona/oni'), findsOneWidget);

    expect(find.text('Low - khào'), findsOneWidget);
    expect(find.text('knee / koleno'), findsOneWidget);

    expect(find.text('Falling - khâo'), findsOneWidget);
    expect(find.text('to enter / vstúpiť'), findsOneWidget);

    // Test play callback
    await tester.tap(find.byIcon(Icons.play_circle_outline).first);
    expect(playedWord, 'เขา');

    // Test select callback
    await tester.tap(find.text('เข่า'));
    expect(selectedWord, 'เข่า');
  });
}
