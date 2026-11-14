import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/story_models.dart';
import 'package:thajcina/data/repositories/story_content_repository.dart';
import 'package:thajcina/services/tts_service.dart';
import 'dart:math';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/ui/widgets/kamzik_mascot_widget.dart';
import 'package:thajcina/ui/widgets/games/multi_turn_dialogue_runner.dart';

class StoryEncounterGame extends ConsumerStatefulWidget {
  final Word word;
  final List<Word> chapterWords;
  final Function(bool) onAnswer;
  final int? chapterId;
  final int? nodeIndex;
  final StoryScene? scene;
  final bool allowSceneDialogue;

  const StoryEncounterGame({
    super.key,
    required this.word,
    required this.chapterWords,
    required this.onAnswer,
    this.chapterId,
    this.nodeIndex,
    this.scene,
    this.allowSceneDialogue = true,
  });

  @override
  ConsumerState<StoryEncounterGame> createState() => _StoryEncounterGameState();
}

class _StoryEncounterGameState extends ConsumerState<StoryEncounterGame>
    with SingleTickerProviderStateMixin {
  bool _audioPlayed = false;
  List<String> _choices = [];
  bool _showHint = false;

  bool _isAnswered = false;
  bool _isCorrect = false;
  String? _selectedChoice;
  late AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _setupChoices();
  }

  @override
  void didUpdateWidget(covariant StoryEncounterGame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.word.id != oldWidget.word.id) {
      _audioPlayed = false;
      _showHint = false;
      _isAnswered = false;
      _isCorrect = false;
      _selectedChoice = null;
      _setupChoices();
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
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

  void _playAudio() {
    if (widget.word.th.isNotEmpty) {
      ref.read(ttsServiceProvider).speak(widget.word.th);
      _audioPlayed = true;
    }
  }

  void _playSlowAudio() {
    if (widget.word.th.isNotEmpty) {
      ref.read(ttsServiceProvider).speak(widget.word.th, rate: 0.6);
      _audioPlayed = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cId = widget.chapterId ?? widget.word.chapterId;
    final nId = widget.nodeIndex;
    final contentRepo = ref.watch(storyContentRepositoryProvider);
    final effectiveScene = widget.scene ??
        (nId != null ? contentRepo.getSceneForNode(cId, nId) : null);

    if (widget.allowSceneDialogue &&
        effectiveScene != null &&
        (effectiveScene.openingLineIds.isNotEmpty ||
            effectiveScene.questionIds.isNotEmpty)) {
      return MultiTurnDialogueRunner(
        scene: effectiveScene,
        chapterId: cId,
        nodeIndex: nId ?? 0,
        onAnswer: widget.onAnswer,
      );
    }

    final autoPlay =
        ref.watch(appSettingsStateProvider).value?.autoPlayThaiOnReveal ?? true;
    if (!_audioPlayed && autoPlay) {
      Future.delayed(const Duration(milliseconds: 300), _playAudio);
    } else if (!_audioPlayed) {
      _audioPlayed = true;
    }

    final correctAns =
        (ref.read(languageProvider) == 'en' && widget.word.en.isNotEmpty)
            ? widget.word.en
            : (widget.word.sk.isNotEmpty ? widget.word.sk : widget.word.cz);

    return LayoutBuilder(
      builder: (context, constraints) {
        final minHeight =
            constraints.maxHeight.isFinite ? constraints.maxHeight : 0.0;
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.light
                ? Colors.blue.shade50
                : Colors.blue.shade900.withValues(alpha: 0.3),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.blue.shade300, width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipOval(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: KamzikMascotWidget(
                  state: _isAnswered
                      ? (_isCorrect
                          ? MascotState.celebration
                          : MascotState.mistake)
                      : MascotState.idle,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: _playAudio,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: Colors.grey.withValues(alpha: 0.3), width: 2),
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
                    IconButton(
                      icon: const Icon(Icons.volume_up,
                          color: Colors.blue, size: 28),
                      onPressed: _playAudio,
                    ),
                    IconButton(
                      icon:
                          const Icon(Icons.pets, color: Colors.blue, size: 28),
                      onPressed: _playSlowAudio,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        widget.word.th,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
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
                    child:
                        Text(AppTexts.showHintGame(ref.read(languageProvider))),
                  ),
                ]
              ],
            ),
          ),
        ),
          Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: _choices.map((choice) {
            final isSelected = _selectedChoice == choice;
            final isMismatch = isSelected && !(_isCorrect);
            final isMatched = isSelected && _isCorrect;

            Color bgColor = Theme.of(context).colorScheme.surface;
            Color borderColor = Theme.of(context).brightness == Brightness.light
                ? const Color(0xFFCBD5E1)
                : const Color(0xFF334155);
            Color bottomBorderColor =
                Theme.of(context).brightness == Brightness.light
                    ? const Color(0xFF94A3B8)
                    : const Color(0xFF1E293B);

            if (isMatched) {
              bgColor = const Color(0xFFDCFCE7);
              borderColor = const Color(0xFF16A34A);
              bottomBorderColor = const Color(0xFF15803D);
            } else if (isMismatch) {
              bgColor = const Color(0xFFFFE4E6);
              borderColor = const Color(0xFFE11D48);
              bottomBorderColor = const Color(0xFFBE123C);
            }

            Widget cardContent = ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Container(
                width: MediaQuery.of(context).size.width * 0.4,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: isMatched || isMismatch
                          ? borderColor
                          : bottomBorderColor,
                      offset: const Offset(0, 2.5),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        choice,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isMatched
                              ? const Color(0xFF16A34A)
                              : (isMismatch
                                  ? const Color(0xFFE11D48)
                                  : Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.color),
                        ),
                      ),
                    ),
                    if (isMatched) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.check_circle,
                          size: 16, color: Color(0xFF16A34A)),
                    ],
                  ],
                ),
              ),
            );

            if (isMismatch) {
              cardContent = AnimatedBuilder(
                animation: _shakeController,
                builder: (context, child) {
                  final shakeValue = sin(_shakeController.value * pi * 4) * 6;
                  return Transform.translate(
                    offset: Offset(shakeValue, 0),
                    child: child,
                  );
                },
                child: cardContent,
              );
            }

            return GestureDetector(
              onTap: _isAnswered
                  ? null
                  : () {
                      setState(() {
                        _isAnswered = true;
                        _selectedChoice = choice;
                        _isCorrect = (choice == correctAns);
                      });

                      if (!_isCorrect) {
                        _shakeController.forward(from: 0).then((_) {
                          Future.delayed(const Duration(milliseconds: 300), () {
                            if (mounted) widget.onAnswer(false);
                          });
                        });
                      } else {
                        Future.delayed(const Duration(milliseconds: 600), () {
                          if (mounted) widget.onAnswer(true);
                        });
                      }
                    },
              child: cardContent,
            );
          }).toList(),
        ),
        const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }
}
