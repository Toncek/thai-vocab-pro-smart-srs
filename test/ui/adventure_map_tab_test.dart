import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/ui/screens/tabs/adventure_map_tab.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/data/database/app_database.dart';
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
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(body: AdventureMapTabWidget()),
          ),
        ),
      );
      await tester.pumpAndSettle();
    });

    expect(find.text('Nenašli sa žiadne lekcie.'), findsOneWidget);
  });

  testWidgets('AdventureMapTabWidget renders dynamic crowns and quick-jump button',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'completed_adventure_nodes': ['chapter_1_node_0', 'chapter_1_node_1'],
    });

    final mockChapter = ChapterWithStats(
      chapter: const Chapter(id: 1, name: 'Test Chapter', orderIndex: 1),
      newCount: 0,
      learningCount: 0,
      learnedCount: 0,
      dueCount: 0,
      totalCount: 10,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeChaptersProvider.overrideWith((ref) => Stream.value([mockChapter])),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: AdventureMapTabWidget()),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // Check for the completed nodes count in the header (2 nodes completed).
    expect(find.text('2'), findsWidgets);

    // Verify quick jump button is present
    expect(find.text('Pokračovať v ceste'), findsOneWidget);

    // Verify the floating action button can be tapped
    await tester.tap(find.text('Pokračovať v ceste'));
    await tester.pump(const Duration(milliseconds: 500));
  });
}
