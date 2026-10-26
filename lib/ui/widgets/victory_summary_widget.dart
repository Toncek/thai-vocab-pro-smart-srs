import 'package:flutter/material.dart';

class VictorySummaryWidget extends StatelessWidget {
  final int xp;
  final int streak;
  final VoidCallback onContinue;

  const VictorySummaryWidget({
    super.key,
    required this.xp,
    required this.streak,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Dokončené!', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Text('XP: $xp', style: const TextStyle(fontSize: 24, color: Colors.green)),
          Text('Streak: $streak', style: const TextStyle(fontSize: 24, color: Colors.orange)),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: onContinue,
            child: const Text('Pokračovať na mape'),
          )
        ],
      ),
    );
  }
}
