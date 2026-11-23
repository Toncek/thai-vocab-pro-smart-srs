import 'dart:async';
import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/script_curriculum_service.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/widgets/phonetic_reveal_text.dart';

class ListeningEarsGame extends ConsumerStatefulWidget {
  final Word word;
  final List<Word> chapterWords;
  final Function(bool) onAnswer;

  const ListeningEarsGame({
    super.key,
    required this.word,
    required this.chapterWords,
    required this.onAnswer,
  });

  @override
  ConsumerState<ListeningEarsGame> createState() => _ListeningEarsGameState();
}

class _ListeningEarsGameState extends ConsumerState<ListeningEarsGame> {
  bool _audioPlayed = false;
  bool _isAnswered = false;
  bool _isCorrect = false;
  bool _showHint = false;
  bool _ttsUnavailable = false;
  String? _selectedChoice;
  late List<String> _choices;
  Timer? _autoPlayTimer;
  Timer? _answerTimer;

  @override
  void initState() {
    super.initState();
    _setupChoices();
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _answerTimer?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ListeningEarsGame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.word.id != oldWidget.word.id) {
      _autoPlayTimer?.cancel();
      _answerTimer?.cancel();
      _audioPlayed = false;
      _isAnswered = false;
      _isCorrect = false;
      _showHint = false;
      _ttsUnavailable = false;
      _selectedChoice = null;
      _setupChoices();
    }
  }

  void _setupChoices() {
    final lang = ref.read(languageProvider);
    var correct = AppTexts.primaryText(
        lang, widget.word.sk, widget.word.cz, widget.word.en);
    if (correct.isEmpty) {
      correct = widget.word.th;
    }

    final distractors = widget.chapterWords
        .where((w) => w.id != widget.word.id)
        .map((w) {
          final t = AppTexts.primaryText(lang, w.sk, w.cz, w.en);
          return t.isNotEmpty ? t : w.th;
        })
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

  void _playAudio({double rate = 1.0}) async {
    if (widget.word.th.isNotEmpty) {
      _audioPlayed = true;
      final ok = await ref
          .read(ttsServiceProvider)
          .speak(widget.word.th, rate: rate);
      if (ok == false && mounted) {
        setState(() {
          _ttsUnavailable = true;
        });
      }
    }
  }

  void _handleAnswer(bool isCorrect, String choice) {
    if (_isAnswered) return;
    setState(() {
      _isAnswered = true;
      _isCorrect = isCorrect;
      _selectedChoice = choice;
    });

    _answerTimer?.cancel();
    _answerTimer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) {
        widget.onAnswer(isCorrect);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final autoPlay =
        ref.watch(appSettingsStateProvider).value?.autoPlayThaiOnReveal ?? true;
    if (!_audioPlayed && autoPlay) {
      _autoPlayTimer?.cancel();
      _autoPlayTimer = Timer(const Duration(milliseconds: 300), () {
        if (mounted) _playAudio(rate: 1.0);
      });
    } else if (!_audioPlayed) {
      _audioPlayed = true;
    }

    var correctAns = AppTexts.primaryText(
        lang, widget.word.sk, widget.word.cz, widget.word.en);
    if (correctAns.isEmpty) {
      correctAns = widget.word.th;
    }

    final phonetic = AppTexts.wordPhonetic(lang, widget.word);

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  constraints.maxHeight.isFinite ? constraints.maxHeight : 0,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  AppTexts.listeningEarsTitle(lang),
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  AppTexts.listenAndChooseMeaning(lang),
                  style: TextStyle(
                      fontSize: 16, color: context.themeTextSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          iconSize: 72,
                          icon: Icon(Icons.volume_up, color: context.themePrimary),
                          onPressed: () => _playAudio(rate: 1.0),
                        ),
                        Text(
                          (lang == 'cz' || lang == 'cs' || lang == 'czph')
                              ? 'Normální'
                              : (AppTexts.isEnglish(lang)
                                  ? 'Normal'
                                  : 'Normálne'),
                          style: TextStyle(
                            fontSize: 12,
                            color: context.themeTextSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 24),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          iconSize: 52,
                          icon: Icon(Icons.pets,
                              color: context.thaiColors.liveSyllable),
                          onPressed: () => _playAudio(rate: 0.6),
                        ),
                        Text(
                          (lang == 'cz' || lang == 'cs' || lang == 'czph')
                              ? 'Pomalu'
                              : (AppTexts.isEnglish(lang)
                                  ? 'Slow'
                                  : 'Pomaly'),
                          style: TextStyle(
                            fontSize: 12,
                            color: context.themeTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (!_isAnswered) ...[
                  const SizedBox(height: 12),
                  if (_ttsUnavailable) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.amber.shade400),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.info_outline,
                              size: 18, color: Colors.amber),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              (lang == 'cz' || lang == 'cs' || lang == 'czph')
                                  ? 'Zvuk není k dispozici – použijte nápovědu:'
                                  : (AppTexts.isEnglish(lang)
                                      ? 'Audio unavailable – hint:'
                                      : 'Zvuk nie je dostupný – zobrazená nápoveda:'),
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  TextButton.icon(
                    key: const Key('listening_ears_hint_toggle'),
                    onPressed: () {
                      setState(() {
                        _showHint = !_showHint;
                      });
                    },
                    icon: const Icon(Icons.lightbulb_outline, size: 20),
                    label: Text(
                      _showHint
                          ? ((lang == 'cz' || lang == 'cs' || lang == 'czph')
                              ? 'Skrýt nápovědu'
                              : (AppTexts.isEnglish(lang)
                                  ? 'Hide hint'
                                  : 'Skryť nápovedu'))
                          : AppTexts.showHint(lang),
                    ),
                  ),
                  if (_showHint || _ttsUnavailable) ...[
                    const SizedBox(height: 8),
                    Container(
                      key: const Key('listening_ears_hint_content'),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: Colors.grey.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.word.th,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (phonetic.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            PhoneticRevealText(
                              text: phonetic,
                              stage: ScriptCurriculumService.stageForChapter(
                                  widget.word.chapterId),
                              allowPeekWhenDisabled: false,
                              style: TextStyle(
                                fontSize: 14,
                                fontStyle: FontStyle.italic,
                                color: context.themeTextSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
                if (_isAnswered) ...[
                  const SizedBox(height: 16),
                  Container(
                    key: const Key('listening_ears_reveal'),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: _isCorrect
                          ? context.thaiColors.correctBg
                          : context.thaiColors.wrongBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _isCorrect
                            ? context.thaiColors.correctBorder
                            : context.thaiColors.wrongBorder,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              widget.word.th,
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: _isCorrect
                                    ? context.thaiColors.correctFg
                                    : context.thaiColors.wrongFg,
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: Icon(
                                Icons.volume_up,
                                size: 24,
                                color: _isCorrect
                                    ? context.thaiColors.correctFg
                                    : context.thaiColors.wrongFg,
                              ),
                              onPressed: () => _playAudio(rate: 1.0),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        PhoneticRevealText(
                          text: phonetic,
                          stage: ScriptCurriculumService.stageForChapter(
                              widget.word.chapterId),
                          allowPeekWhenDisabled: false,
                          style: TextStyle(
                            fontSize: 16,
                            fontStyle: FontStyle.italic,
                            color: _isCorrect
                                ? context.thaiColors.correctFg
                                : context.thaiColors.wrongFg,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: _choices.map((choice) {
                    final isChoiceCorrect = choice == correctAns;
                    final isSelected = choice == _selectedChoice;

                    Color bgColor = Theme.of(context).colorScheme.surface;
                    Color borderColor =
                        Theme.of(context).brightness == Brightness.light
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFF334155);
                    Color textColor =
                        Theme.of(context).textTheme.bodyLarge?.color ??
                            Colors.black87;

                    if (_isAnswered) {
                      if (isChoiceCorrect) {
                        bgColor = context.thaiColors.correctBg;
                        borderColor = context.thaiColors.correctBorder;
                        textColor = context.thaiColors.correctFg;
                      } else if (isSelected) {
                        bgColor = context.thaiColors.wrongBg;
                        borderColor = context.thaiColors.wrongBorder;
                        textColor = context.thaiColors.wrongFg;
                      }
                    }

                    final buttonWidth =
                        MediaQuery.of(context).size.width * 0.4;
                    return ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: buttonWidth,
                        maxWidth: buttonWidth,
                        minHeight: 56,
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 56),
                          backgroundColor: bgColor,
                          foregroundColor: textColor,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: borderColor),
                          ),
                        ),
                        onPressed: _isAnswered
                            ? null
                            : () => _handleAnswer(choice == correctAns, choice),
                        child: Text(
                          choice,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }
}
