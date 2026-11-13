import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/ui/widgets/tone_rule_calculator_interactive_widget.dart';
import 'package:thajcina/ui/theme/app_theme.dart';

void main() {
  group('ToneRuleCalculatorInteractiveWidget', () {
    Widget createWidgetUnderTest({
      Function(String toneName, String ruleRationale)? onToneCalculated,
    }) {
      return MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: ToneRuleCalculatorInteractiveWidget(
            onToneCalculated: onToneCalculated,
          ),
        ),
      );
    }

    testWidgets('renders all selectors correctly', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Check sections
      expect(find.text('Consonant Class'), findsOneWidget);
      expect(find.text('Vowel Length'), findsOneWidget);
      expect(find.text('Tone Mark'), findsOneWidget);
      expect(find.text('Syllable Ending'), findsOneWidget);
      expect(find.text('Resulting Tone'), findsOneWidget);

      // Check chips for Consonant Class
      expect(find.text('Mid (กลาง)'), findsOneWidget);
      expect(find.text('High (สูง)'), findsOneWidget);
      expect(find.text('Low (ต่ำ)'), findsOneWidget);

      // Check chips for Vowel Length
      expect(find.text('Short (สั้น)'), findsOneWidget);
      expect(find.text('Long (ยาว)'), findsOneWidget);

      // Check chips for Tone Mark
      expect(find.text('None'), findsOneWidget);
      expect(find.text('Mai Ek (่)'), findsOneWidget);
      expect(find.text('Mai Tho (้)'), findsOneWidget);
      expect(find.text('Mai Tri (๊)'), findsOneWidget);
      expect(find.text('Mai Chattawa (๋)'), findsOneWidget);

      // Check chips for Syllable Ending
      expect(find.text('Live (คำเป็น)'), findsOneWidget);
      expect(find.text('Dead (คำตาย)'), findsOneWidget);
    });

    testWidgets('calculates mid + none + live correctly',
        (WidgetTester tester) async {
      String? resultTone;
      String? resultRationale;

      await tester.pumpWidget(createWidgetUnderTest(
        onToneCalculated: (toneName, rationale) {
          resultTone = toneName;
          resultRationale = rationale;
        },
      ));

      // Default is mid + long + none + live. Wait for initial calculation.
      await tester.pumpAndSettle();

      expect(resultTone, 'MID');
      expect(resultRationale,
          'Live Syllable Rule: mid class consonant in a live syllable = mid tone.');
      expect(find.text('MID'), findsOneWidget);
    });

    testWidgets('calculates mid + mai ek correctly',
        (WidgetTester tester) async {
      String? resultTone;
      String? resultRationale;

      await tester.pumpWidget(createWidgetUnderTest(
        onToneCalculated: (toneName, rationale) {
          resultTone = toneName;
          resultRationale = rationale;
        },
      ));

      await tester.tap(find.text('Mai Ek (่)'));
      await tester.pumpAndSettle();

      expect(resultTone, 'LOW');
      expect(resultRationale,
          'Tone Mark Rule: mid class consonant + maiEk mark = low tone.');
      expect(find.text('LOW'), findsOneWidget);
    });

    testWidgets('calculates high + none + live correctly',
        (WidgetTester tester) async {
      String? resultTone;
      String? resultRationale;

      await tester.pumpWidget(createWidgetUnderTest(
        onToneCalculated: (toneName, rationale) {
          resultTone = toneName;
          resultRationale = rationale;
        },
      ));

      await tester.tap(find.text('High (สูง)'));
      await tester.pumpAndSettle();

      expect(resultTone, 'RISING');
      expect(resultRationale,
          'Live Syllable Rule: high class consonant in a live syllable = rising tone.');
      expect(find.text('RISING'), findsOneWidget);
    });

    testWidgets('calculates low + mai tho correctly',
        (WidgetTester tester) async {
      String? resultTone;
      String? resultRationale;

      await tester.pumpWidget(createWidgetUnderTest(
        onToneCalculated: (toneName, rationale) {
          resultTone = toneName;
          resultRationale = rationale;
        },
      ));

      await tester.tap(find.text('Low (ต่ำ)'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mai Tho (้)'));
      await tester.pumpAndSettle();

      expect(resultTone, 'HIGH');
      expect(resultRationale,
          'Tone Mark Rule: low class consonant + maiTho mark = high tone.');
      expect(find.text('HIGH'), findsOneWidget);
    });

    testWidgets('calculates low + short + dead correctly',
        (WidgetTester tester) async {
      String? resultTone;
      String? resultRationale;

      await tester.pumpWidget(createWidgetUnderTest(
        onToneCalculated: (toneName, rationale) {
          resultTone = toneName;
          resultRationale = rationale;
        },
      ));

      await tester.tap(find.text('Low (ต่ำ)'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Dead (คำตาย)'));
      await tester.tap(find.text('Dead (คำตาย)'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Short (สั้น)'));
      await tester.tap(find.text('Short (สั้น)'));
      await tester.pumpAndSettle();

      expect(resultTone, 'HIGH');
      expect(resultRationale,
          'Dead Syllable Rule: low class consonant + short vowel in a dead syllable = high tone.');
      expect(find.text('HIGH'), findsOneWidget);
    });
  });
}
