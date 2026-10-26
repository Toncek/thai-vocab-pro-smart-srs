import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/ui/screens/tabs/alphabet_studio_tab.dart';
import 'package:thajcina/services/tts_service.dart';

void main() {
  testWidgets('AlphabetStudioTabWidget renders correctly with 3 tabs',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(body: AlphabetStudioTabWidget()),
        ),
      ),
    );

    // Initial render
    await tester.pumpAndSettle();

    expect(find.text('Spoluhlásky (44)'), findsOneWidget);
    expect(find.text('Samohlásky (32)'), findsOneWidget);
    expect(find.text('Tréning'), findsOneWidget);

    // Tap second tab
    await tester.tap(find.text('Samohlásky (32)'));
    await tester.pumpAndSettle();
    expect(find.text('Samohlásky (32)'), findsOneWidget);
  });
}
