import 'package:thajcina/ui/widgets/syllable_xray_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/word_extension.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/services/app_settings_service.dart';

class WordIntroCard extends ConsumerWidget {
  final Word word;
  final VoidCallback onContinue;

  const WordIntroCard(
      {super.key, required this.word, required this.onContinue});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showPhonetics =
        ref.watch(appSettingsStateProvider).value?.showPhoneticsInGames ?? true;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Nové slovo! Ťukni pre prehratie',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.blue.withValues(alpha: 0.1)
                : Colors.blue.shade50,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.blue.withValues(alpha: 0.3), width: 2),
            boxShadow: const [
              BoxShadow(
                  color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))
            ],
          ),
          child: Column(
            children: [
              const Icon(Icons.school, size: 60, color: Colors.blue),
              const SizedBox(height: 16),
              Text(
                word.th,
                style: const TextStyle(
                    fontSize: 40, fontWeight: FontWeight.bold, height: 1.5),
                textAlign: TextAlign.center,
              ),
              if (showPhonetics) ...[
                const SizedBox(height: 8),
                Text(
                  word.skph.isNotEmpty ? word.skph : word.czph,
                  style: const TextStyle(
                      fontSize: 22,
                      color: Colors.grey,
                      fontStyle: FontStyle.italic),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 16),
              Text(
                word.sk.isNotEmpty ? word.sk : word.cz,
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              if (word.parsedSyllables.isNotEmpty) ...[
                const Divider(),
                const SizedBox(height: 16),
                const Text('Rozklad slova:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
                const SizedBox(height: 12),
                SyllableXRayWidget(word: word),
                const SizedBox(height: 24),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    iconSize: 48,
                    icon: const Icon(Icons.volume_up, color: Colors.blue),
                    onPressed: () =>
                        ref.read(ttsServiceProvider).speak(word.th),
                  ),
                  const SizedBox(width: 32),
                  IconButton(
                    iconSize: 48,
                    icon: const Icon(Icons.pest_control_rodent,
                        color: Colors.green),
                    onPressed: () => ref
                        .read(ttsServiceProvider)
                        .speak(word.th, rate: 0.2), // slower rate
                  ),
                ],
              ),
            ],
          ),
        ),
        const Spacer(),
        ElevatedButton(
          onPressed: onContinue,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 56),
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: const Text('Pokračovať',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
