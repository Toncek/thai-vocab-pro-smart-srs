import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/services/onboarding_service.dart';
import 'package:thajcina/ui/screens/onboarding_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  test('OnboardingNotifier correctly updates state and SharedPreferences',
      () async {
    SharedPreferences.setMockInitialValues({'hasSeenOnboarding': false});

    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Initial state
    var state = await container.read(onboardingProvider.future);
    expect(state, false);

    // Complete onboarding
    await container.read(onboardingProvider.notifier).completeOnboarding();

    state = await container.read(onboardingProvider.future);
    expect(state, true);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('hasSeenOnboarding'), true);

    // Reset onboarding
    await container.read(onboardingProvider.notifier).resetOnboarding();

    state = await container.read(onboardingProvider.future);
    expect(state, false);
    expect(prefs.getBool('hasSeenOnboarding'), false);
  });

  testWidgets(
      'OnboardingScreen lets user choose default language and persists preference',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'hasSeenOnboarding': false});

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: OnboardingScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Slovenčina'), findsOneWidget);
    expect(find.text('Čeština'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('ไทย'), findsOneWidget);
    expect(find.text('Vitaj v Thajčine'), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding_lang_en')));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Thai'), findsOneWidget);
    expect(find.text('Default language'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('language_preference'), 'en');

    await tester.tap(find.byKey(const Key('onboarding_lang_cs')));
    await tester.pumpAndSettle();

    expect(find.text('Vítej v Thajštině'), findsOneWidget);
    expect(prefs.getString('language_preference'), 'cs');
  });
}
