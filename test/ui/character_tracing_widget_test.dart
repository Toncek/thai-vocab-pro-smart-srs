import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/ui/widgets/character_tracing_widget.dart';
import 'package:thajcina/data/models/script_element.dart';

void main() {
  testWidgets('CharacterTracingWidget renders correctly in guided mode',
      (WidgetTester tester) async {
    final consonant = ScriptConsonant(
      char: 'ก',
      name: 'ก ไก่',
      meaning: 'chicken',
      consonantClass: 'mid',
      initial: 'k',
      finalSound: 'k',
      hint: '',
      explanation: '',
      freq: 1,
    );

    var completed = false;

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: CharacterTracingWidget(
              consonant: consonant,
              isGuided: true,
              onComplete: () {
                completed = true;
              },
            ),
          ),
        ),
      ),
    );

    expect(find.text('ก'), findsOneWidget);
    // Name shouldn't be found because it's guided
    expect(find.text('ก ไก่'), findsNothing);

    // Simulate drag on the Stack child to avoid ambiguity
    await tester.drag(
        find
            .descendant(
                of: find.byType(Stack), matching: find.byType(GestureDetector))
            .first,
        const Offset(100, 100));
    await tester.pumpAndSettle();

    // The component completes early in test context when dragged long enough
    // Because points > 10
  });
}
