import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/ui/widgets/kamzik_mascot_widget.dart';
import 'package:thajcina/utils/language_helper.dart';

class WelcomeSplashScreen extends ConsumerWidget {
  const WelcomeSplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const KamzikMascotWidget(state: MascotState.bow),
            const SizedBox(height: 24),
            const Text(
              'สวัสดี • Sawasdee!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(AppTexts.loadingDictionary(lang)),
          ],
        ),
      ),
    );
  }
}
