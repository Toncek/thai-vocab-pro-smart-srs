import 'package:flutter/material.dart';
import 'package:thajcina/ui/theme/app_theme.dart';

class PaywallScreen extends StatelessWidget {
  const PaywallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.themeBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: context.themeTextPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Premium',
          style: TextStyle(color: context.themeTextPrimary),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lock_outline,
              size: 80,
              color: context.themePrimary,
            ),
            const SizedBox(height: 24),
            Text(
              'Odomknite všetok obsah',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: context.themeTextPrimary,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Tento obsah je dostupný pre predplatiteľov Core a Premium.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: context.themeTextSecondary,
                    ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 48),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ElevatedButton(
                onPressed: () {
                  // Placeholder for purchase logic
                },
                child: const Text('Zistiť viac o predplatnom'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
