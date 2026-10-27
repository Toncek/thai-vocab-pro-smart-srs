import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/onboarding_service.dart';
import 'package:thajcina/ui/screens/home_screen.dart';
import 'package:thajcina/ui/screens/onboarding_screen.dart';
import 'package:thajcina/ui/widgets/kamzik_mascot_widget.dart';

class WelcomeSplashScreen extends ConsumerStatefulWidget {
  const WelcomeSplashScreen({super.key});
  @override
  ConsumerState<WelcomeSplashScreen> createState() => _WelcomeSplashScreenState();
}

class _WelcomeSplashScreenState extends ConsumerState<WelcomeSplashScreen> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await ref.read(vocabRepositoryProvider).initializeFromAssets();
    if (mounted) {
      final hasSeen = await ref.read(onboardingProvider.future);
      Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => hasSeen ? const HomeScreen() : const OnboardingScreen(),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            KamzikMascotWidget(state: MascotState.bow),
            SizedBox(height: 24),
            Text('สวัสดี • Sawasdee!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text('Thajčina Hrou', style: TextStyle(fontSize: 18)),
            SizedBox(height: 32),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
