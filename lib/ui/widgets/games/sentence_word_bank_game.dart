import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:flutter/material.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/word_extension.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/tts_service.dart';

class SentenceWordBankGame extends ConsumerStatefulWidget {
  final Word word;
  final List<Word> chapterWords;
  final Function(bool) onAnswer;

  const SentenceWordBankGame(
      {super.key,
      required this.word,
      required this.chapterWords,
      required this.onAnswer});

  @override
  ConsumerState<SentenceWordBankGame> createState() =>
      _SentenceWordBankGameState();
}

class _SentenceWordBankGameState extends ConsumerState<SentenceWordBankGame> {
  late List<String> _targetWords;
  late List<String> _availableWords;
  final List<String> _selectedWords = [];

  @override
  void initState() {
    super.initState();
    _setupGame();
  }

  String _getPhonetic(String thaiWord) {
    if (widget.word.parsedSyllables.isNotEmpty) {
      try {
        return widget.word.parsedSyllables
            .firstWhere((s) => s.rawSyllable == thaiWord)
            .transcribedSyllable;
      } catch (_) {}
    }

    try {
      final w = widget.chapterWords.firstWhere((w) {
        if (w.parsedSyllables.isNotEmpty) {
          return w.parsedSyllables.first.rawSyllable == thaiWord;
        }
        if (w.th.contains(' ')) {
          return w.th.split(' ').first == thaiWord;
        }
        return w.th == thaiWord;
      });
      if (w.parsedSyllables.isNotEmpty) {
        return w.parsedSyllables.first.transcribedSyllable;
      }
      return w.skph.isNotEmpty ? w.skph : w.czph;
    } catch (_) {}
    return '';
  }

  void _setupGame() {
    final t1 = widget.word.th;

    // Build from syllables if parsed, else split by space, else treat as whole word
    if (widget.word.parsedSyllables.isNotEmpty) {
      _targetWords =
          widget.word.parsedSyllables.map((s) => s.rawSyllable).toList();
    } else if (t1.contains(' ')) {
      _targetWords = t1.split(' ');
    } else {
      _targetWords = [t1];
    }

    // Add distractors
    _availableWords = List.from(_targetWords);

    final distractors = widget.chapterWords
        .where((w) => w.id != widget.word.id)
        .map((w) => w.parsedSyllables.isNotEmpty
            ? w.parsedSyllables.first.rawSyllable
            : (w.th.contains(' ') ? w.th.split(' ').first : w.th))
        .where((s) => s.isNotEmpty && !_targetWords.contains(s))
        .toSet()
        .toList();

    distractors.shuffle();
    for (int i = 0; i < distractors.length && i < 3; i++) {
      _availableWords.add(distractors[i]);
    }

    _availableWords.shuffle();
  }

  void _checkAnswer() {
    bool isMatch = _selectedWords.join('') == _targetWords.join('');
    widget.onAnswer(isMatch);
  }

  @override
  Widget build(BuildContext context) {
    final localText =
        AppTexts.primaryText(ref.read(languageProvider), widget.word.sk, widget.word.cz, widget.word.en);

    return Column(
      children: [
        Text(AppTexts.arrangeWordsSentence(ref.read(languageProvider)),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.blue.withValues(alpha: 0.1)
                : Colors.blue.shade50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.person, size: 40, color: Colors.blue),
                  const SizedBox(width: 16),
                  Expanded(
                      child: Text(localText,
                          style: TextStyle(
                            fontSize: 18,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ))),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.volume_up, color: Colors.blue),
                    onPressed: () =>
                        ref.read(ttsServiceProvider).speak(widget.word.th),
                  ),
                  const SizedBox(width: 16),
                  IconButton(
                    icon: const Icon(Icons.pest_control_rodent,
                        color: Colors.green),
                    onPressed: () => ref
                        .read(ttsServiceProvider)
                        .speak(widget.word.th, rate: 0.2),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Spacer(),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 80),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.grey.shade800
                : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: Colors.grey.withValues(alpha: 0.3),
                style: BorderStyle.solid,
                width: 2),
          ),
          child: _selectedWords.isEmpty
              ? const Center(
                  child: Text('_ _ _',
                      style: TextStyle(
                          fontSize: 24,
                          color: Colors.grey,
                          fontWeight: FontWeight.bold)))
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: _selectedWords.map((word) {
                    final showPhonetics = ref
                            .watch(appSettingsStateProvider)
                            .value
                            ?.showPhoneticsInGames ??
                        true;
                    return ActionChip(
                      label: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(word, style: const TextStyle(fontSize: 18)),
                          if (showPhonetics)
                            Text(_getPhonetic(word),
                                style: const TextStyle(
                                    fontSize: 10, color: Colors.grey)),
                        ],
                      ),
                      onPressed: () {
                        setState(() {
                          _selectedWords.remove(word);
                          _availableWords.add(word);
                        });
                      },
                    );
                  }).toList(),
                ),
        ),
        const SizedBox(height: 32),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: _availableWords.map((word) {
            final showPhonetics = ref
                    .watch(appSettingsStateProvider)
                    .value
                    ?.showPhoneticsInGames ??
                true;
            return ActionChip(
              label: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(word, style: const TextStyle(fontSize: 18)),
                  if (showPhonetics)
                    Text(_getPhonetic(word),
                        style:
                            const TextStyle(fontSize: 10, color: Colors.grey)),
                ],
              ),
              backgroundColor: Theme.of(context).colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
              ),
              onPressed: () {
                setState(() {
                  _availableWords.remove(word);
                  _selectedWords.add(word);
                });
              },
            );
          }).toList(),
        ),
        const Spacer(),
        ElevatedButton(
          onPressed: _selectedWords.isNotEmpty ? _checkAnswer : null,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 50),
          ),
          child: Text(AppTexts.checkButton(ref.read(languageProvider))),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
