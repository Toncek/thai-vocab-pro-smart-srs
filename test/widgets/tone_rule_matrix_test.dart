import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/ui/widgets/tone_rule_matrix_widget.dart';

void main() {
  group('calculateTone', () {
    test('Mid class rules', () {
      expect(
          calculateTone(
              consonantClass: ConsonantClass.mid,
              syllableType: SyllableType.live,
              vowelLength: VowelLength.long,
              toneMark: ToneMark.none),
          ThaiTone.mid);
      expect(
          calculateTone(
              consonantClass: ConsonantClass.mid,
              syllableType: SyllableType.live,
              vowelLength: VowelLength.short,
              toneMark: ToneMark.none),
          ThaiTone.mid);
      expect(
          calculateTone(
              consonantClass: ConsonantClass.mid,
              syllableType: SyllableType.dead,
              vowelLength: VowelLength.long,
              toneMark: ToneMark.none),
          ThaiTone.low);
      expect(
          calculateTone(
              consonantClass: ConsonantClass.mid,
              syllableType: SyllableType.dead,
              vowelLength: VowelLength.short,
              toneMark: ToneMark.none),
          ThaiTone.low);

      expect(
          calculateTone(
              consonantClass: ConsonantClass.mid,
              syllableType: SyllableType.live,
              vowelLength: VowelLength.long,
              toneMark: ToneMark.maiEk),
          ThaiTone.low);
      expect(
          calculateTone(
              consonantClass: ConsonantClass.mid,
              syllableType: SyllableType.live,
              vowelLength: VowelLength.long,
              toneMark: ToneMark.maiTho),
          ThaiTone.falling);
      expect(
          calculateTone(
              consonantClass: ConsonantClass.mid,
              syllableType: SyllableType.live,
              vowelLength: VowelLength.long,
              toneMark: ToneMark.maiTri),
          ThaiTone.high);
      expect(
          calculateTone(
              consonantClass: ConsonantClass.mid,
              syllableType: SyllableType.live,
              vowelLength: VowelLength.long,
              toneMark: ToneMark.maiChattawa),
          ThaiTone.rising);
    });

    test('High class rules', () {
      expect(
          calculateTone(
              consonantClass: ConsonantClass.high,
              syllableType: SyllableType.live,
              vowelLength: VowelLength.long,
              toneMark: ToneMark.none),
          ThaiTone.rising);
      expect(
          calculateTone(
              consonantClass: ConsonantClass.high,
              syllableType: SyllableType.live,
              vowelLength: VowelLength.short,
              toneMark: ToneMark.none),
          ThaiTone.rising);
      expect(
          calculateTone(
              consonantClass: ConsonantClass.high,
              syllableType: SyllableType.dead,
              vowelLength: VowelLength.long,
              toneMark: ToneMark.none),
          ThaiTone.low);
      expect(
          calculateTone(
              consonantClass: ConsonantClass.high,
              syllableType: SyllableType.dead,
              vowelLength: VowelLength.short,
              toneMark: ToneMark.none),
          ThaiTone.low);

      expect(
          calculateTone(
              consonantClass: ConsonantClass.high,
              syllableType: SyllableType.live,
              vowelLength: VowelLength.long,
              toneMark: ToneMark.maiEk),
          ThaiTone.low);
      expect(
          calculateTone(
              consonantClass: ConsonantClass.high,
              syllableType: SyllableType.live,
              vowelLength: VowelLength.long,
              toneMark: ToneMark.maiTho),
          ThaiTone.falling);
    });

    test('Low class rules', () {
      expect(
          calculateTone(
              consonantClass: ConsonantClass.low,
              syllableType: SyllableType.live,
              vowelLength: VowelLength.long,
              toneMark: ToneMark.none),
          ThaiTone.mid);
      expect(
          calculateTone(
              consonantClass: ConsonantClass.low,
              syllableType: SyllableType.live,
              vowelLength: VowelLength.short,
              toneMark: ToneMark.none),
          ThaiTone.mid);
      expect(
          calculateTone(
              consonantClass: ConsonantClass.low,
              syllableType: SyllableType.dead,
              vowelLength: VowelLength.short,
              toneMark: ToneMark.none),
          ThaiTone.high);
      expect(
          calculateTone(
              consonantClass: ConsonantClass.low,
              syllableType: SyllableType.dead,
              vowelLength: VowelLength.long,
              toneMark: ToneMark.none),
          ThaiTone.falling);

      expect(
          calculateTone(
              consonantClass: ConsonantClass.low,
              syllableType: SyllableType.live,
              vowelLength: VowelLength.long,
              toneMark: ToneMark.maiEk),
          ThaiTone.falling);
      expect(
          calculateTone(
              consonantClass: ConsonantClass.low,
              syllableType: SyllableType.live,
              vowelLength: VowelLength.long,
              toneMark: ToneMark.maiTho),
          ThaiTone.high);
    });
  });

  group('ToneRuleMatrixWidget', () {
    testWidgets('renders and updates correctly (English)',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ToneRuleMatrixWidget(language: 'en'),
          ),
        ),
      );

      // Verify initial state: Mid, Live, Long, None -> Mid
      expect(find.text('Tone Calculator'), findsOneWidget);
      expect(find.text('MID'), findsOneWidget);

      // Open class dropdown
      await tester.tap(find.text('Mid').first);
      await tester.pumpAndSettle();

      // Select High
      await tester.tap(find.text('High').last);
      await tester.pumpAndSettle();

      // Open syllable dropdown
      await tester.tap(find.text('Live').first);
      await tester.pumpAndSettle();

      // Select Dead
      await tester.tap(find.text('Dead').last);
      await tester.pumpAndSettle();

      // Verify updated state: High, Dead, Long, None -> Low
      expect(find.text('LOW'), findsOneWidget);
    });

    testWidgets('renders and updates correctly (Slovak)',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ToneRuleMatrixWidget(language: 'sk'),
          ),
        ),
      );

      // Verify initial state
      expect(find.text('Kalkulačka Tónov'), findsOneWidget);
      expect(find.text('STREDNÝ'), findsOneWidget);

      // Test tone marks with low class
      await tester.tap(find.text('Stredná (Mid)').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nízka (Low)').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Žiadna (None)').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mai Ek ( ่ )').last);
      await tester.pumpAndSettle();

      // Low class + Mai Ek -> Falling (KLESAVÝ in Slovak)
      expect(find.text('KLESAVÝ'), findsOneWidget);
    });
  });
}
