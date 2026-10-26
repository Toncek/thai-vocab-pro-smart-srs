import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/services/onboarding_service.dart';

void main() {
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
}
