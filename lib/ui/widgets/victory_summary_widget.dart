import 'package:flutter/material.dart';
import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/services/sound_effects_service.dart';
import 'package:thajcina/ui/theme/app_theme.dart';

class VictorySummaryWidget extends ConsumerStatefulWidget {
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

  @override
  ConsumerState<VictorySummaryWidget> createState() =>
      _VictorySummaryWidgetState();
}

class _VictorySummaryWidgetState extends ConsumerState<VictorySummaryWidget> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(soundEffectsServiceProvider).playVictory());
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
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
          Text(AppTexts.victoryGoodJob(lang),
              style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.amber)),
          const SizedBox(height: 8),
          Text(AppTexts.victorySubtext(lang),
              style: const TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              itemCount: widget.practicedWords.length,
              itemBuilder: (context, index) {
                final word = widget.practicedWords[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.themeSurface,
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                    boxShadow: const [
                      BoxShadow(
                          color: Colors.black12,
                          blurRadius: 2,
                          offset: Offset(0, 2))
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(word.th,
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                            Text(AppTexts.wordPhonetic(lang, word),
                                style: const TextStyle(
                                    fontSize: 14, color: Colors.grey)),
                            const SizedBox(height: 4),
                            Text(
                                AppTexts.primaryText(
                                    lang, word.sk, word.cz, word.en),
                                style: const TextStyle(fontSize: 16)),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon:
                                const Icon(Icons.volume_up, color: Colors.blue),
                            onPressed: () =>
                                ref.read(ttsServiceProvider).speak(word.th),
                          ),
                          IconButton(
                            icon: const Icon(Icons.pets, color: Colors.green),
                            onPressed: () => ref
                                .read(ttsServiceProvider)
                                .speak(word.th, rate: 0.6),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: widget.onContinue,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 56),
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(AppTexts.continueButton(lang),
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
