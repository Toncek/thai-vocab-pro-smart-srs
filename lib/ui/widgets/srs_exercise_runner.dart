import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/word_extension.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/sound_effects_service.dart';
import 'package:thajcina/services/srs_exercise_preferences.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/widgets/games/character_tracing_widget.dart';
import 'package:thajcina/ui/widgets/games/listening_ears_game.dart';
import 'package:thajcina/ui/widgets/games/match_pairs_game.dart';
import 'package:thajcina/ui/widgets/games/sentence_word_bank_game.dart';
import 'package:thajcina/ui/widgets/games/story_encounter_game.dart';
import 'package:thajcina/ui/widgets/games/syllable_lego_game.dart';
import 'package:thajcina/ui/widgets/word_bottom_sheet.dart';
import 'package:thajcina/utils/language_helper.dart';

/// Cycles through compatible exercises in [enabled] for [word] using [stepIndex].
///
/// Falls back to [SrsExerciseType.anki] when [enabled] is empty or no exercise
/// is compatible with [word] and [contextWords].
SrsExerciseType pickSrsExerciseForWord(
  Word word,
  Set<SrsExerciseType> enabled,
  List<Word> contextWords,
  int stepIndex,
) {
  if (enabled.isEmpty) {
    return SrsExerciseType.anki;
  }

  final compatible = SrsExerciseType.values.where((type) {
    if (!enabled.contains(type)) return false;
    switch (type) {
      case SrsExerciseType.lego:
        return word.parsedSyllables.isNotEmpty;
      case SrsExerciseType.matchPairs:
        return contextWords.length >= 2;
      case SrsExerciseType.anki:
      case SrsExerciseType.tracing:
      case SrsExerciseType.dialogue:
      case SrsExerciseType.listening:
      case SrsExerciseType.sentenceBank:
        return true;
    }
  }).toList();

  if (compatible.isEmpty) {
    return SrsExerciseType.anki;
  }

  final safeIndex = stepIndex < 0 ? 0 : stepIndex;
  return compatible[safeIndex % compatible.length];
}

/// Hosts a single minigame exercise inside an SRS study session, wrapped in a
/// green/red feedback frame with Continue and Retry controls.
///
/// Calls [onCompleted] with an SRS rating:
/// - `3` if answered correctly on the first try
/// - `2` if answered correctly after retrying
/// - `0` if answered wrong and continued
class SrsMinigameCard extends ConsumerStatefulWidget {
  const SrsMinigameCard({
    super.key,
    required this.word,
    required this.exerciseType,
    required this.contextWords,
    required this.onCompleted,
    this.stepIndex = 0,
  });

  final Word word;
  final SrsExerciseType exerciseType;
  final List<Word> contextWords;
  final ValueChanged<int> onCompleted;
  final int stepIndex;

  @override
  ConsumerState<SrsMinigameCard> createState() => _SrsMinigameCardState();
}

class _SrsMinigameCardState extends ConsumerState<SrsMinigameCard> {
  bool? _lastAnswerCorrect;
  int _retryEpoch = 0;
  bool _hasRetried = false;
  bool _isTracingDrawing = false;

  @override
  void didUpdateWidget(covariant SrsMinigameCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.word.id != widget.word.id ||
        oldWidget.exerciseType != widget.exerciseType ||
        oldWidget.stepIndex != widget.stepIndex) {
      _lastAnswerCorrect = null;
      _retryEpoch = 0;
      _hasRetried = false;
      _isTracingDrawing = false;
    }
  }

  void _onAnswer(bool correct) {
    if (!mounted) return;
    setState(() {
      _isTracingDrawing = false;
      _lastAnswerCorrect = correct;
    });
    if (correct) {
      ref.read(soundEffectsServiceProvider).playCorrect();
    } else {
      ref.read(soundEffectsServiceProvider).playWrong();
    }
  }

  void _proceed() {
    final wasCorrect = _lastAnswerCorrect ?? true;
    final int rating = wasCorrect ? (_hasRetried ? 2 : 3) : 0;
    setState(() {
      _hasRetried = false;
      _isTracingDrawing = false;
      _lastAnswerCorrect = null;
    });
    widget.onCompleted(rating);
  }

  void _retry() {
    setState(() {
      _hasRetried = true;
      _retryEpoch++;
      _isTracingDrawing = false;
      _lastAnswerCorrect = null;
    });
  }

  Widget _buildGameContent(Key gameKey) {
    switch (widget.exerciseType) {
      case SrsExerciseType.matchPairs:
        return MatchPairsGame(
          key: gameKey,
          word: widget.word,
          chapterWords: widget.contextWords,
          onAnswer: _onAnswer,
        );
      case SrsExerciseType.tracing:
        return SingleChildScrollView(
          physics: _isTracingDrawing
              ? const NeverScrollableScrollPhysics()
              : const AlwaysScrollableScrollPhysics(),
          child: CharacterTracingWidget(
            key: gameKey,
            word: widget.word,
            chapterWords: widget.contextWords,
            onDrawingStateChanged: (drawing) {
              if (_isTracingDrawing != drawing) {
                setState(() {
                  _isTracingDrawing = drawing;
                });
              }
            },
            onAnswer: _onAnswer,
          ),
        );
      case SrsExerciseType.lego:
        return SyllableLegoGame(
          key: gameKey,
          word: widget.word,
          chapterWords: widget.contextWords,
          onAnswer: _onAnswer,
        );
      case SrsExerciseType.dialogue:
      case SrsExerciseType.anki:
        return StoryEncounterGame(
          key: gameKey,
          word: widget.word,
          chapterWords: widget.contextWords,
          onAnswer: _onAnswer,
          chapterId: widget.word.chapterId,
          allowSceneDialogue: false,
        );
      case SrsExerciseType.listening:
        return ListeningEarsGame(
          key: gameKey,
          word: widget.word,
          chapterWords: widget.contextWords,
          onAnswer: _onAnswer,
        );
      case SrsExerciseType.sentenceBank:
        return SentenceWordBankGame(
          key: gameKey,
          word: widget.word,
          chapterWords: widget.contextWords,
          onAnswer: _onAnswer,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final gameKey = ValueKey(
      'srs_step_${widget.stepIndex}_w_${widget.word.id}_${widget.exerciseType.name}_epoch_$_retryEpoch',
    );
    final content = _buildGameContent(gameKey);

    final isCorrect = _lastAnswerCorrect == true;
    final isWrong = _lastAnswerCorrect == false;

    final Color? frameBorderColor = isCorrect
        ? context.thaiColors.correctBorder
        : (isWrong ? context.thaiColors.wrongBorder : null);

    final Color? frameBgColor = isCorrect
        ? context.thaiColors.correctBg.withValues(alpha: 0.25)
        : (isWrong ? context.thaiColors.wrongBg.withValues(alpha: 0.25) : null);

    final wordDetail =
        widget.word.sk.isNotEmpty ? widget.word.sk : widget.word.cz;

    return AnimatedContainer(
      key: const Key('srs_minigame_feedback_frame'),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      padding: EdgeInsets.all(_lastAnswerCorrect != null ? 8.0 : 0.0),
      decoration: BoxDecoration(
        color: frameBgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: frameBorderColor ?? Colors.transparent,
          width: frameBorderColor != null ? 3.0 : 0.0,
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: IgnorePointer(
              ignoring: _lastAnswerCorrect != null,
              child: content,
            ),
          ),
          if (_lastAnswerCorrect != null) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isCorrect
                    ? context.thaiColors.correctBg
                    : context.thaiColors.wrongBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isCorrect
                      ? context.thaiColors.correctBorder
                      : context.thaiColors.wrongBorder,
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        isCorrect ? Icons.check_circle : Icons.cancel,
                        color: isCorrect
                            ? context.thaiColors.correctFg
                            : context.thaiColors.wrongFg,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isCorrect
                              ? AppTexts.correct(lang)
                              : AppTexts.wrongAnswerWithDetail(lang, wordDetail),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isCorrect
                                ? context.thaiColors.correctFg
                                : context.thaiColors.wrongFg,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (isCorrect)
                    ElevatedButton(
                      key: const Key('srs_minigame_continue'),
                      onPressed: _proceed,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 44),
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              AppTexts.continueButton(lang),
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.arrow_forward, size: 18),
                          ],
                        ),
                      ),
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            key: const Key('srs_minigame_retry'),
                            onPressed: _retry,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 44),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 8),
                              side: BorderSide(
                                  color: context.thaiColors.wrongBorder,
                                  width: 2),
                              foregroundColor: context.thaiColors.wrongBorder,
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.refresh, size: 16),
                                  const SizedBox(width: 4),
                                  Text(
                                    AppTexts.retryButton(lang),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: OutlinedButton(
                            key: const Key('srs_minigame_help'),
                            onPressed: () {
                              WordBottomSheet.show(context, ref, widget.word);
                            },
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 44),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 8),
                              side: const BorderSide(
                                  color: Colors.orange, width: 2),
                              foregroundColor: Colors.orange.shade800,
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.help_outline, size: 16),
                                  const SizedBox(width: 4),
                                  Text(
                                    AppTexts.helpButton(lang),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: ElevatedButton(
                            key: const Key('srs_minigame_next'),
                            onPressed: _proceed,
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(0, 44),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 8),
                              backgroundColor: context.thaiColors.wrongBorder,
                              foregroundColor: Colors.white,
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    AppTexts.nextButton(lang),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(Icons.arrow_forward, size: 16),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
