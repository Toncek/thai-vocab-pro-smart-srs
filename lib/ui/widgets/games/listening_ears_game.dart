import 'dart:async';
import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/ui/theme/app_theme.dart';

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
      _selectedChoice = null;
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

    final correctAns =
        (lang == 'en' && widget.word.en.isNotEmpty)
            ? widget.word.en
            : (widget.word.sk.isNotEmpty ? widget.word.sk : widget.word.cz);

    final showPhonetics =
        ref.watch(appSettingsStateProvider).value?.showPhoneticsInGames ?? true;
    final phonetic = widget.word.skph.isNotEmpty
        ? widget.word.skph
        : widget.word.czph;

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
                    IconButton(
                      iconSize: 72,
                      icon: Icon(Icons.volume_up, color: context.themePrimary),
                      onPressed: () => _playAudio(rate: 1.0),
                    ),
                    const SizedBox(width: 24),
                    IconButton(
                      iconSize: 52,
                      icon: Icon(Icons.pets,
                          color: context.thaiColors.liveSyllable),
                      onPressed: () => _playAudio(rate: 0.6),
                    ),
                  ],
                ),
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
                        if (showPhonetics && phonetic.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            phonetic,
                            style: TextStyle(
                              fontSize: 16,
                              fontStyle: FontStyle.italic,
                              color: _isCorrect
                                  ? context.thaiColors.correctFg
                                  : context.thaiColors.wrongFg,
                            ),
                          ),
                        ],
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

                    return SizedBox(
                      width: MediaQuery.of(context).size.width * 0.4,
                      height: 60,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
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
