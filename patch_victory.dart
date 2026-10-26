import 'dart:io';

void main() {
  var file = File('lib/ui/widgets/victory_summary_widget.dart');
  var contents = file.readAsStringSync();

  contents = contents.replaceFirst('import \'package:flutter/material.dart\';', 'import \'package:flutter/material.dart\';\nimport \'package:thajcina/data/database/app_database.dart\';\nimport \'package:flutter_riverpod/flutter_riverpod.dart\';\nimport \'package:thajcina/services/tts_service.dart\';');

  contents = contents.replaceFirst('class VictorySummaryWidget extends StatelessWidget {', 'class VictorySummaryWidget extends ConsumerWidget {');

  contents = contents.replaceFirst(
    '''
  final int xp;
  final int streak;
  final VoidCallback onContinue;

  const VictorySummaryWidget({
    super.key,
    required this.xp,
    required this.streak,
    required this.onContinue,
  });
''',
    '''
  final int xp;
  final int streak;
  final VoidCallback onContinue;
  final List<Word> practicedWords;

  const VictorySummaryWidget({
    super.key,
    required this.xp,
    required this.streak,
    required this.onContinue,
    this.practicedWords = const [],
  });
'''
  );

  contents = contents.replaceFirst(
    '''
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Dokončené!', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Text('XP: \$xp', style: const TextStyle(fontSize: 24, color: Colors.green)),
          Text('Streak: \$streak', style: const TextStyle(fontSize: 24, color: Colors.orange)),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: onContinue,
            child: const Text('Pokračovať na mape'),
          )
        ],
      ),
    );
  }
''',
    '''
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.emoji_events, size: 48, color: Colors.amber.shade400),
              Container(width: 40, height: 4, color: Colors.amber.shade200),
              Icon(Icons.emoji_events, size: 64, color: Colors.amber.shade500),
              Container(width: 40, height: 4, color: Colors.amber.shade200),
              Icon(Icons.emoji_events, size: 48, color: Colors.amber.shade400),
            ],
          ),
          const SizedBox(height: 32),
          const Text('Skvelá práca!', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.amber)),
          const SizedBox(height: 8),
          const Text('Pozri sa, čo si sa dnes naučil', style: TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 24),

          Expanded(
            child: ListView.builder(
              itemCount: practicedWords.length,
              itemBuilder: (context, index) {
                final word = practicedWords[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 2))],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(word.th, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            Text(word.skph.isNotEmpty ? word.skph : word.czph, style: const TextStyle(fontSize: 14, color: Colors.grey)),
                            const SizedBox(height: 4),
                            Text(word.sk.isNotEmpty ? word.sk : word.cz, style: const TextStyle(fontSize: 16)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.volume_up, color: Colors.blue),
                        onPressed: () => ref.read(ttsServiceProvider).speak(word.th),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: onContinue,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 56),
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text('Pokračovať', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
'''
  );

  file.writeAsStringSync(contents);
}
