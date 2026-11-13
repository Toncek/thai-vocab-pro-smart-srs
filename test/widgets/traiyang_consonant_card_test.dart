import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/data/models/script_element.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/widgets/drills/traiyang_consonant_card.dart';

void main() {
  Widget buildTestWidget(ScriptConsonant consonant) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(
        body: Center(
          child: TraiyangConsonantCard(consonant: consonant),
        ),
      ),
    );
  }

  testWidgets('Displays consonant glyph, name, sound, and class badge',
      (WidgetTester tester) async {
    final midConsonant = ScriptConsonant(
      char: 'ก',
      name: 'ko kai',
      meaning: 'chicken',
      consonantClass: 'Mid',
      toneClass: 'Mid',
      initial: 'k',
      finalSound: 'k',
      hint: '',
      explanation: '',
      freq: 1,
    );

    await tester.pumpWidget(buildTestWidget(midConsonant));
    await tester.pumpAndSettle();

    // Check glyph
    expect(find.text('ก'), findsOneWidget);
    // Check name
    expect(find.text('ko kai'), findsOneWidget);
    // Check sound (initial)
    expect(find.text('k'), findsOneWidget);
    // Check class badge
    expect(find.text('Mid'), findsOneWidget);
  });

  testWidgets('Color coding matches High class specifications',
      (WidgetTester tester) async {
    final highConsonant = ScriptConsonant(
      char: 'ข',
      name: 'kho khai',
      meaning: 'egg',
      consonantClass: 'High',
      toneClass: 'High',
      initial: 'kh',
      finalSound: 'k',
      hint: '',
      explanation: '',
      freq: 1,
    );

    await tester.pumpWidget(buildTestWidget(highConsonant));
    await tester.pumpAndSettle();

    final badgeTextFinder = find.text('High');
    expect(badgeTextFinder, findsOneWidget);

    final textWidget = tester.widget<Text>(badgeTextFinder);
    expect(textWidget.style?.color, Colors.orange.shade600);
  });

  testWidgets('Color coding matches Low class specifications',
      (WidgetTester tester) async {
    final lowConsonant = ScriptConsonant(
      char: 'ค',
      name: 'kho khwai',
      meaning: 'buffalo',
      consonantClass: 'Low',
      toneClass: 'Low',
      initial: 'kh',
      finalSound: 'k',
      hint: '',
      explanation: '',
      freq: 1,
    );

    await tester.pumpWidget(buildTestWidget(lowConsonant));
    await tester.pumpAndSettle();

    final badgeTextFinder = find.text('Low');
    expect(badgeTextFinder, findsOneWidget);

    final textWidget = tester.widget<Text>(badgeTextFinder);
    expect(textWidget.style?.color, Colors.blue.shade600);
  });

  testWidgets('Color coding matches Mid class specifications',
      (WidgetTester tester) async {
    final midConsonant = ScriptConsonant(
      char: 'ก',
      name: 'ko kai',
      meaning: 'chicken',
      consonantClass: 'Mid',
      toneClass: 'Mid',
      initial: 'k',
      finalSound: 'k',
      hint: '',
      explanation: '',
      freq: 1,
    );

    await tester.pumpWidget(buildTestWidget(midConsonant));
    await tester.pumpAndSettle();

    final badgeTextFinder = find.text('Mid');
    expect(badgeTextFinder, findsOneWidget);

    final textWidget = tester.widget<Text>(badgeTextFinder);
    expect(textWidget.style?.color, Colors.green.shade600);
  });

  testWidgets('Displays tone rule hint when provided',
      (WidgetTester tester) async {
    final hintConsonant = ScriptConsonant(
      char: 'ง',
      name: 'ngo ngu',
      meaning: 'snake',
      consonantClass: 'Low',
      toneClass: 'Low',
      initial: 'ng',
      finalSound: 'ng',
      hint: '',
      explanation: '',
      freq: 1,
      traiyangMnemonicHint: 'Sonorant sound',
    );

    await tester.pumpWidget(buildTestWidget(hintConsonant));
    await tester.pumpAndSettle();

    expect(find.text('Sonorant sound'), findsOneWidget);
    expect(find.byIcon(Icons.lightbulb_outline), findsOneWidget);
  });
}
