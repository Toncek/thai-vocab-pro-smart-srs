import 'package:flutter/material.dart';
import 'package:thajcina/ui/widgets/kamzik_mascot_widget.dart';

class WelcomeSplashScreen extends StatelessWidget {
  const WelcomeSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            KamzikMascotWidget(state: MascotState.bow),
            SizedBox(height: 24),
            Text(
              'สวัสดี • Sawasdee!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 24),
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Načítavam slovník...'),
          ],
        ),
      ),
    );
  }
}
