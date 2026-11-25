import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/generated_segment_phonetics.dart';
import 'package:thajcina/data/models/word_extension.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/script_curriculum_service.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/utils/language_helper.dart';

class SentenceWordBankGame extends ConsumerStatefulWidget {
  final Word? word;
  final Sentence? sentence;
  final List<String>? segments;
  final List<Word> chapterWords;
  final Function(bool) onAnswer;

  const SentenceWordBankGame({
    super.key,
    this.word,
    this.sentence,
    this.segments,
    required this.chapterWords,
    required this.onAnswer,
  });

  @override
  ConsumerState<SentenceWordBankGame> createState() =>
      _SentenceWordBankGameState();
}

class _SentenceWordBankGameState extends ConsumerState<SentenceWordBankGame> {
  late List<String> _targetWords;
  late List<String> _availableWords;
  final List<String> _selectedWords = [];
  bool _phoneticRevealed = false;

  String get _thaiText => widget.sentence?.th ?? widget.word?.th ?? '';

  @override
  void initState() {
    super.initState();
    _setupGame();
  }

  @override
  void didUpdateWidget(covariant SentenceWordBankGame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.word?.id != oldWidget.word?.id ||
        widget.sentence?.id != oldWidget.sentence?.id) {
      _phoneticRevealed = false;
      _selectedWords.clear();
      _setupGame();
    }
  }

  String _getPhonetic(String thaiSegment, String lang) {
    final segment = thaiSegment.trim();
    if (segment.isEmpty) return '';

    if (widget.sentence != null && _targetWords.length == 1) {
      final fullPhonetic = AppTexts.sentencePhonetic(lang, widget.sentence!);
      if (fullPhonetic.isNotEmpty) {
        return fullPhonetic;
      }
    }

    if (widget.word != null && widget.word!.th.trim() == segment) {
      final ph = AppTexts.wordPhonetic(lang, widget.word!);
      if (ph.isNotEmpty) return ph;
    }

    for (final w in widget.chapterWords) {
      if (w.th.trim() == segment) {
        final ph = AppTexts.wordPhonetic(lang, w);
        if (ph.isNotEmpty) return ph;
      }
    }

    if (widget.word != null) {
      for (final s in widget.word!.parsedSyllables) {
        if (s.rawSyllable.trim() == segment) {
          final ph = s.transcribedFor(lang);
          if (ph.isNotEmpty) return ph;
        }
      }
    }

    for (final w in widget.chapterWords) {
      for (final s in w.parsedSyllables) {
        if (s.rawSyllable.trim() == segment) {
          final ph = s.transcribedFor(lang);
          if (ph.isNotEmpty) return ph;
        }
      }
    }

    final hit = kSegmentPhonetics[segment];
    if (hit != null) {
      return AppTexts.phoneticFor(lang, skph: hit.skph, czph: hit.czph);
    }

    if (widget.sentence != null) {
      final sentencePh =
          AppTexts.sentencePhonetic(lang, widget.sentence!).trim();
      if (sentencePh.isNotEmpty) {
        final tokens = sentencePh.split(RegExp(r'\s+'));
        if (tokens.length == _targetWords.length) {
          final idx = _targetWords.indexWhere((t) => t.trim() == segment);
          if (idx >= 0) {
            return tokens[idx];
          }
        }
      }
    }

    return '';
  }

  void _setupGame() {
    if (widget.segments != null && widget.segments!.isNotEmpty) {
      _targetWords = List.from(widget.segments!);
    } else if (widget.sentence != null) {
      _targetWords = [_thaiText];
    } else if (widget.word != null) {
      if (widget.word!.parsedSyllables.isNotEmpty) {
        _targetWords =
            widget.word!.parsedSyllables.map((s) => s.rawSyllable).toList();
      } else if (widget.word!.th.contains(' ')) {
        _targetWords = widget.word!.th.split(' ');
      } else {
        _targetWords = [widget.word!.th];
      }
    } else {
      _targetWords = [];
    }

    _availableWords = List.from(_targetWords);

    final distractors = widget.chapterWords
        .where((w) => w.th != _thaiText)
        .map((w) {
          if (widget.sentence != null) {
            return w.th.contains(' ') ? w.th.split(' ').first : w.th.trim();
          }
          return w.parsedSyllables.isNotEmpty
              ? w.parsedSyllables.first.rawSyllable
              : (w.th.contains(' ') ? w.th.split(' ').first : w.th);
        })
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
    final reconstructed = _selectedWords.join('');
    final targetFull = _targetWords.join('');
    final bool isExactMatch =
        reconstructed == targetFull && listEquals(_selectedWords, _targetWords);
    widget.onAnswer(isExactMatch);
  }

  Widget _buildWordChipLabel(
    BuildContext context,
    String seg,
    String lang,
    bool canShowPhonetic,
  ) {
    final ph = canShowPhonetic ? _getPhonetic(seg, lang) : '';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(seg, style: const TextStyle(fontSize: 18)),
        if (ph.isNotEmpty)
          Text(
            ph,
            style: TextStyle(
              fontSize: 11,
              color: context.themeTextSecondary,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final String localText;
    if (widget.sentence != null) {
      localText = AppTexts.primaryText(
          lang, widget.sentence!.sk, widget.sentence!.cz, widget.sentence!.en);
    } else if (widget.word != null) {
      localText = AppTexts.primaryText(
          lang, widget.word!.sk, widget.word!.cz, widget.word!.en);
    } else {
      localText = '';
    }

    final showPhonetics =
        ref.watch(appSettingsStateProvider).value?.showPhoneticsInGames ?? true;
    final stage = ScriptCurriculumService.stageForChapter(
        widget.word?.chapterId ?? widget.sentence?.chapterId ?? 1);
    final canShowPhonetic = showPhonetics && (stage < 3 || _phoneticRevealed);

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  constraints.hasBoundedHeight ? constraints.maxHeight : 0.0,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(AppTexts.arrangeWordsSentence(lang),
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.blue.withValues(alpha: 0.1)
                        : Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border:
                        Border.all(color: Colors.blue.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.person,
                              size: 40, color: Colors.blue),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              localText,
                              style: TextStyle(
                                fontSize: 18,
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.color,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.volume_up,
                                color: Colors.blue),
                            onPressed: () =>
                                ref.read(ttsServiceProvider).speak(_thaiText),
                          ),
                          const SizedBox(width: 16),
                          IconButton(
                            icon: const Icon(Icons.pest_control_rodent,
                                color: Colors.green),
                            onPressed: () => ref
                                .read(ttsServiceProvider)
                                .speak(_thaiText, rate: 0.5),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (showPhonetics && stage >= 3 && !_phoneticRevealed) ...[
                  ActionChip(
                    key: const Key('phonetic_peek_button'),
                    label: Text(AppTexts.tapToPeekHint(lang)),
                    onPressed: () => setState(() => _phoneticRevealed = true),
                  ),
                  const SizedBox(height: 12),
                ],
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
                        color: Colors.grey.withValues(alpha: 0.3), width: 2),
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
                          children: _selectedWords.map((seg) {
                            return ActionChip(
                              label: _buildWordChipLabel(
                                  context, seg, lang, canShowPhonetic),
                              onPressed: () {
                                setState(() {
                                  _selectedWords.remove(seg);
                                  _availableWords.add(seg);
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
                  children: _availableWords.map((seg) {
                    return ActionChip(
                      label: _buildWordChipLabel(
                          context, seg, lang, canShowPhonetic),
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(
                            color: Colors.grey.withValues(alpha: 0.3)),
                      ),
                      onPressed: () {
                        setState(() {
                          _availableWords.remove(seg);
                          _selectedWords.add(seg);
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _selectedWords.isNotEmpty ? _checkAnswer : null,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: Text(AppTexts.checkButton(lang)),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }
}
