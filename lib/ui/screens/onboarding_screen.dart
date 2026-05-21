import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/services/onboarding_service.dart';
import 'package:thajcina/ui/theme/app_theme.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Icon(
                Icons.school_outlined,
                size: 100,
                color: context.themePrimary,
              ),
              const SizedBox(height: 32),
              Text(
                'Vitajte v Thajčine',
                style: context.textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Efektívne učenie thajskej slovnej zásoby pomocou metódy rozloženého opakovania.',
                style: context.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    ref.read(onboardingProvider.notifier).completeOnboarding();
                  },
                  child: const Text('Začať'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
