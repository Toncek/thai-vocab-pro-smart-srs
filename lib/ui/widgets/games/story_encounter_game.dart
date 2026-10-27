import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/services/app_settings_service.dart';

class StoryEncounterGame extends ConsumerStatefulWidget {
  final Word word;
  final List<Word> chapterWords;
  final Function(bool) onAnswer;

  const StoryEncounterGame({
    super.key,
    required this.word,
    required this.chapterWords,
    required this.onAnswer,
  });

  @override
  ConsumerState<StoryEncounterGame> createState() => _StoryEncounterGameState();
}

class _StoryEncounterGameState extends ConsumerState<StoryEncounterGame> {
  bool _audioPlayed = false;
  List<String> _choices = [];
  bool _showHint = false;

  @override
  void initState() {
    super.initState();
    _setupChoices();
  }

  @override
  void didUpdateWidget(covariant StoryEncounterGame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.word.id != oldWidget.word.id) {
      _audioPlayed = false;
      _showHint = false;
      _setupChoices();
    }
  }

  void _setupChoices() {
    final correct = widget.word.sk.isNotEmpty ? widget.word.sk : widget.word.cz;

    final distractors = widget.chapterWords
        .where((w) => w.id != widget.word.id)
        .map((w) => w.sk.isNotEmpty ? w.sk : w.cz)
        .where((s) => s.isNotEmpty && s != correct)
        .toSet()
        .toList();

    distractors.shuffle();

    _choices = [correct];
    for (int i = 0; i < 3; i++) {
      if (i < distractors.length) {
        _choices.add(distractors[i]);
      } else {
        _choices.add('Falošná $i'); // Fallback just in case
      }
    }

    _choices.shuffle();
  }

  void _playAudio() {
    if (widget.word.th.isNotEmpty) {
      ref.read(ttsServiceProvider).speak(widget.word.th);
      _audioPlayed = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final autoPlay = ref.watch(appSettingsStateProvider).value?.autoPlayThaiOnReveal ?? true;
    if (!_audioPlayed && autoPlay) {
      Future.delayed(const Duration(milliseconds: 300), _playAudio);
    } else if (!_audioPlayed) {
      _audioPlayed = true;
    }

    final correctAns =
        widget.word.sk.isNotEmpty ? widget.word.sk : widget.word.cz;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.2),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.blue, width: 3),
          ),
          child: const Icon(Icons.person, size: 60, color: Colors.blue),
        ),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: _playAudio,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.withValues(alpha: 0.3), width: 2),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black12, blurRadius: 4, offset: Offset(0, 4))
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.volume_up, color: Colors.blue),
                    const SizedBox(width: 8),
                    Text(
                      widget.word.th,
                      style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                  ],
                ),
                if (ref
                        .watch(appSettingsStateProvider)
                        .value
                        ?.showPhoneticsInGames ??
                    true) ...[
                  const SizedBox(height: 8),
                  Text(
                    widget.word.skph.isNotEmpty
                        ? widget.word.skph
                        : widget.word.czph,
                    style: const TextStyle(
                        fontSize: 18,
                        color: Colors.grey,
                        fontStyle: FontStyle.italic),
                  ),
                ] else if (_showHint || widget.word.chapterId <= 15) ...[
                  const SizedBox(height: 8),
                  Text(
                    widget.word.skph.isNotEmpty
                        ? widget.word.skph
                        : widget.word.czph,
                    style: const TextStyle(
                        fontSize: 18,
                        color: Colors.grey,
                        fontStyle: FontStyle.italic),
                  ),
                ] else ...[
                  TextButton(
                    onPressed: () => setState(() => _showHint = true),
                    child: const Text('Zobraziť nápovedu'),
                  ),
                ]
              ],
            ),
          ),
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
