import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/services/app_settings_service.dart';

class ListeningEarsGame extends ConsumerStatefulWidget {
  final Word word;
  final List<Word> chapterWords;
  final Function(bool) onAnswer;

  const ListeningEarsGame(
      {super.key,
      required this.word,
      required this.chapterWords,
      required this.onAnswer});

  @override
  ConsumerState<ListeningEarsGame> createState() => _ListeningEarsGameState();
}

class _ListeningEarsGameState extends ConsumerState<ListeningEarsGame> {
  bool _audioPlayed = false;
  late List<String> _choices;

  @override
  void initState() {
    super.initState();
    _setupChoices();
  }

  @override
  void didUpdateWidget(covariant ListeningEarsGame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.word.id != oldWidget.word.id) {
      _audioPlayed = false;
      _setupChoices();
    }
  }

  void _setupChoices() {
    final lang = ref.read(languageProvider);
    final correct =
        (ref.read(languageProvider) == 'en' && widget.word.en.isNotEmpty)
            ? widget.word.en
            : (widget.word.sk.isNotEmpty ? widget.word.sk : widget.word.cz);

    final distractors = widget.chapterWords
        .where((w) => w.id != widget.word.id)
        .map((w) => AppTexts.primaryText(lang, w.sk, w.cz, w.en))
        .where((s) => s.isNotEmpty && s != correct)
        .toSet()
        .toList();

    distractors.shuffle();

    _choices = [correct];
    for (int i = 0; i < distractors.length && i < 3; i++) {
      _choices.add(distractors[i]);
    }

    _choices.shuffle();
  }

  void _playAudio({double rate = 1.0}) {
    if (widget.word.th.isNotEmpty) {
      ref.read(ttsServiceProvider).speak(widget.word.th, rate: rate);
      _audioPlayed = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final autoPlay =
        ref.watch(appSettingsStateProvider).value?.autoPlayThaiOnReveal ?? true;
    if (!_audioPlayed && autoPlay) {
      Future.delayed(
          const Duration(milliseconds: 300), () => _playAudio(rate: 1.0));
    } else if (!_audioPlayed) {
      _audioPlayed = true;
    }

    final correctAns =
        (ref.read(languageProvider) == 'en' && widget.word.en.isNotEmpty)
            ? widget.word.en
            : (widget.word.sk.isNotEmpty ? widget.word.sk : widget.word.cz);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(AppTexts.listeningEarsTitle(ref.read(languageProvider)),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Text(AppTexts.listenAndChooseMeaning(ref.read(languageProvider)),
            style: const TextStyle(fontSize: 16, color: Colors.grey)),
        const Spacer(),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              iconSize: 80,
              icon: const Icon(Icons.volume_up, color: Colors.blue),
              onPressed: () => _playAudio(rate: 1.0),
            ),
            const SizedBox(width: 32),
            IconButton(
              iconSize: 60,
              icon: const Icon(Icons.pets, color: Colors.green),
              onPressed: () => _playAudio(rate: 0.6),
            ),
          ],
        ),
        const Spacer(),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: _choices.map((choice) {
            return SizedBox(
              width: MediaQuery.of(context).size.width * 0.4,
              height: 60,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  foregroundColor: Theme.of(context).textTheme.bodyLarge?.color,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
                  ),
                ),
                onPressed: () {
                  widget.onAnswer(choice == correctAns);
                },
                child: Text(
                  choice,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 40),
      ],
    );
  }
}
