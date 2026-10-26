import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/ui/widgets/syllable_builder_widget.dart';
import 'package:thajcina/data/models/syllable_breakdown.dart';

void main() {
  testWidgets('SyllableBuilderWidget renders components correctly',
      (WidgetTester tester) async {
    final breakdown = SyllableBreakdown(
        rawSyllable: "ส",
        initialConsonant: "ส",
        vowelPattern: "a",
        finalConsonant: "",
        toneMark: "",
        transcribedSyllable: "sa");

    var completed = false;

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: SyllableBuilderWidget(
              syllable: breakdown,
              onComplete: () {
                completed = true;
              },
            ),
          ),
        ),
      ),
    );

    expect(find.text('Poskladaj slabiku: sa'), findsOneWidget);
    expect(find.text('ส'), findsOneWidget);
    expect(find.text('a'), findsOneWidget);

    await tester.tap(find.text('Skontrolovať'));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(completed, isTrue);
  });
}
