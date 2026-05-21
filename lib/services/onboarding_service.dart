import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'onboarding_service.g.dart';

@riverpod
class OnboardingNotifier extends _$OnboardingNotifier {
  static const _onboardingPrefKey = 'hasSeenOnboarding';

  @override
  FutureOr<bool> build() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingPrefKey) ?? false;
  }

  Future<void> completeOnboarding() async {
    state = const AsyncLoading();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingPrefKey, true);
    state = const AsyncData(true);
  }

  Future<void> resetOnboarding() async {
    state = const AsyncLoading();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingPrefKey, false);
    state = const AsyncData(false);
  }
}
