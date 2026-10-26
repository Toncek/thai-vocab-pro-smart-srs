import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/ui/screens/tabs/adventure_map_tab.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';
import 'package:thajcina/services/streak_service.dart';
import 'package:thajcina/data/models/chapter_with_stats.dart';

void main() {
  testWidgets('AdventureMapTabWidget renders correctly when loading',
      (WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            homeChaptersProvider.overrideWith((ref) => Stream.value([])),
          ],
          child: const MaterialApp(
            home: Scaffold(body: AdventureMapTabWidget()),
          ),
        ),
      );
      await tester.pumpAndSettle();
    });

    // We expect either loading or empty state. Since we passed empty list, we should see empty state text.
    expect(find.text('Nenašli sa žiadne lekcie.'), findsOneWidget);
  });
}
