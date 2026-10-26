import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/ui/screens/tabs/adventure_map_tab.dart';
import 'package:thajcina/ui/screens/tabs/alphabet_studio_tab.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';

void main() {
  testWidgets('AdventureMapTabWidget renders', (tester) async {
    final mockProvider = ProviderScope(
      overrides: [
        homeChaptersProvider.overrideWith((ref) => const Stream.empty()),
        streakProvider.overrideWith((ref) => Future.value(0)),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: AdventureMapTabWidget(),
        ),
      ),
    );

    await tester.pumpWidget(mockProvider);
    expect(find.byType(AdventureMapTabWidget), findsOneWidget);
  });

  testWidgets('AlphabetStudioTabWidget renders', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: AlphabetStudioTabWidget(),
          ),
        ),
      ),
    );

    expect(find.byType(AlphabetStudioTabWidget), findsOneWidget);
    expect(find.text('Spoluhlásky (44)'), findsOneWidget);
  });
}
