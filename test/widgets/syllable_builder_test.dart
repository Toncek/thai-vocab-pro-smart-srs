import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/ui/widgets/drills/syllable_builder_widget.dart';

void main() {
  group('SyllableBuilderWidget Tests', () {
    testWidgets('renders available tiles and slots',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SyllableBuilderWidget(
              availableTiles: ['ช', '้า', 'ง'], // 'ช้าง'
              targetWord: 'ช้าง',
              onWordCompleted: (isCorrect) {},
            ),
          ),
        ),
      );

      // Verify slots are present by their initial placeholder character (I, V, F, T)
      // or we can test by finding the GestureDetectors inside the slots.
      // There should be 4 slots.
      expect(find.text('I'), findsOneWidget); // Initial
      expect(find.text('V'), findsOneWidget); // Vowel
      expect(find.text('F'), findsOneWidget); // Final
      expect(find.text('T'), findsOneWidget); // Tone Mark

      // Verify all tiles are present
      expect(find.text('ช'), findsOneWidget);
      expect(find.text('้า'),
          findsOneWidget); // Wait, Thai script might separate vowel and tone, but here they are combined as a tile.
      // Let's refine the test with simple separable tiles:
    });

    testWidgets('placing tiles triggers completion callback correctly (True)',
        (WidgetTester tester) async {
      bool? isCorrectResult;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SyllableBuilderWidget(
              // Let's build 'กิน' (kin - to eat)
              // Initial: ก, Vowel: ิ, Final: น
              availableTiles: ['ก', 'ิ', 'น'],
              targetWord: 'กิน',
              onWordCompleted: (isCorrect) {
                isCorrectResult = isCorrect;
              },
            ),
          ),
        ),
      );

      // Tap tile then tap slot
      // Slots: Initial (I), Vowel (V), Final (F), ToneMark (T).

      // Tap 'ก' then tap 'I' slot
      await tester.tap(find.text('ก'));
      await tester.pump();
      await tester.tap(find.text('I'));
      await tester.pump();

      // Tap 'ิ' then tap 'V' slot
      await tester.tap(find.text('ิ'));
      await tester.pump();
      await tester.tap(find.text('V'));
      await tester.pump();

      // Tap 'น' then tap 'F' slot
      await tester.tap(find.text('น'));
      await tester.pump();
      await tester.tap(find.text('F'));
      await tester.pump();

      // Wait, there are 4 slots. If we only have 3 tiles, the completion might not trigger
      // if it requires all slots filled or all tiles used.
      // Our logic: `if (slots.every((s) => s.tile != null) || remainingTiles.isEmpty)`
      // Since remainingTiles is empty, it should trigger.

      expect(isCorrectResult, isTrue);
    });

    testWidgets('placing tiles triggers completion callback correctly (False)',
        (WidgetTester tester) async {
      bool? isCorrectResult;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SyllableBuilderWidget(
              availableTiles: ['น', 'ิ', 'ก'],
              targetWord: 'กิน',
              onWordCompleted: (isCorrect) {
                isCorrectResult = isCorrect;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('น'));
      await tester.pump();
      await tester.tap(find.text('I'));
      await tester.pump();

      await tester.tap(find.text('ิ'));
      await tester.pump();
      await tester.tap(find.text('V'));
      await tester.pump();

      await tester.tap(find.text('ก'));
      await tester.pump();
      await tester.tap(find.text('F'));
      await tester.pump();

      expect(isCorrectResult, isFalse);
    });

    testWidgets('Reset button clears slots', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SyllableBuilderWidget(
              availableTiles: ['ก', 'ิ', 'น'],
              targetWord: 'กิน',
              onWordCompleted: (isCorrect) {},
            ),
          ),
        ),
      );

      await tester.tap(find.text('ก'));
      await tester.pump();
      await tester.tap(find.text('I'));
      await tester.pump();

      // Slot should now have 'ก' instead of 'I'
      expect(find.text('ก'), findsOneWidget);
      expect(find.text('I'), findsNothing);

      // Tap reset
      await tester.tap(find.text('Reset'));
      await tester.pump();

      // Should be back to 'I'
      expect(find.text('I'), findsOneWidget);
      expect(
          find.text('ก'), findsOneWidget); // Tile is back in the available list
    });

    testWidgets('Tapping a slot removes the tile back to available',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SyllableBuilderWidget(
              availableTiles: ['ก'],
              targetWord: 'ก',
              onWordCompleted: (isCorrect) {},
            ),
          ),
        ),
      );

      // Tap tile then tap slot
      await tester.tap(find.text('ก'));
      await tester.pump();
      await tester.tap(find.text('I'));
      await tester.pump();

      // Verify in slot
      expect(find.text('I'), findsNothing);
      // 'ก' is in the slot, the wrap tile list shouldn't have 'ก'
      // To strictly verify, we can check how many 'ก' texts there are. It should be 1.
      expect(find.text('ก'), findsOneWidget);

      // Tap the slot
      await tester.tap(find.text('ก'));
      await tester.pump();

      // Should be back to 'I'
      expect(find.text('I'), findsOneWidget);
    });
  });
}
