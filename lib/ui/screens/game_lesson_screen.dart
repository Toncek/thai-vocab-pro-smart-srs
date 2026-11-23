import 'package:flutter/material.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/utils/language_helper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/ui/view_models/game_lesson_view_model.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/ui/widgets/kamzik_mascot_widget.dart';
import 'package:thajcina/ui/widgets/victory_summary_widget.dart';
import 'package:thajcina/ui/widgets/word_bottom_sheet.dart';
import 'package:thajcina/data/repositories/story_content_repository.dart';

import 'package:thajcina/ui/widgets/games/story_encounter_game.dart';
import 'package:thajcina/ui/widgets/games/multi_turn_dialogue_runner.dart';
import 'package:thajcina/ui/widgets/games/character_tracing_widget.dart';
import 'package:thajcina/ui/widgets/games/syllable_lego_game.dart';
import 'package:thajcina/ui/widgets/games/match_pairs_game.dart';
import 'package:thajcina/ui/widgets/games/sentence_word_bank_game.dart';
import 'package:thajcina/ui/widgets/games/listening_ears_game.dart';
import 'package:thajcina/ui/widgets/games/word_intro_card.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/services/sound_effects_service.dart';

class GameLessonScreen extends ConsumerStatefulWidget {
  final int chapterId;
  final int nodeIndex;

  const GameLessonScreen({
    super.key,
    required this.chapterId,
    required this.nodeIndex,
  });

  @override
  ConsumerState<GameLessonScreen> createState() => _GameLessonScreenState();
}

class _GameLessonScreenState extends ConsumerState<GameLessonScreen> {
  bool _isTracingDrawing = false;
  final Set<String> _completedStorySceneKeys = {};

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      _completedStorySceneKeys.clear();
      ref.read(gameLessonProvider.notifier).reset();
      ref
          .read(gameLessonProvider.notifier)
          .initialize(widget.chapterId, widget.nodeIndex);
    });
  }

  @override
  Widget build(BuildContext context) {
    final stateAsync = ref.watch(gameLessonProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: context.themeBackground,
      appBar: AppBar(
        backgroundColor: context.themeBackground,
        elevation: 0,
        titleSpacing: 8,
        leading: IconButton(
          icon: Icon(Icons.close, color: context.themeTextSecondary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            icon: Icon(
              ref.watch(appSettingsStateProvider).value?.soundEffectsEnabled ??
                      true
                  ? Icons.volume_up_rounded
                  : Icons.volume_off_rounded,
              color: context.themeTextSecondary,
            ),
            onPressed: () {
              final current = ref
                      .read(appSettingsStateProvider)
                      .value
                      ?.soundEffectsEnabled ??
                  true;
              ref
                  .read(appSettingsStateProvider.notifier)
                  .setSoundEffectsEnabled(!current);
            },
          ),
          InkWell(
            onTap: () {
              final current = ref
                      .read(appSettingsStateProvider)
                      .value
                      ?.showPhoneticsInGames ??
                  true;
              ref
                  .read(appSettingsStateProvider.notifier)
                  .setShowPhoneticsInGames(!current);
            },
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 12),
              decoration: BoxDecoration(
                color: (ref
                            .watch(appSettingsStateProvider)
                            .value
                            ?.showPhoneticsInGames ??
                        true)
                    ? (isDark
                        ? context.themePrimary.withValues(alpha: 0.2)
                        : const Color(0xFFCCFBF1))
                    : Colors.transparent,
                border: Border.all(
                  color: const Color(0xFF0D9488),
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'ก / fonetika',
                style: TextStyle(
                  color: (ref
                              .watch(appSettingsStateProvider)
                              .value
                              ?.showPhoneticsInGames ??
                          true)
                      ? (isDark
                          ? context.themePrimary
                          : const Color(0xFF0F766E))
                      : context.themeTextSecondary,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ),
          ),
          stateAsync.when(
            data: (state) => IgnorePointer(
              ignoring: true,
              child: Padding(
                padding: const EdgeInsets.only(right: 4.0),
                child: SizedBox(
                  width: 32,
                  height: 32,
                  child: KamzikMascotWidget(
                    size: 32,
                    state: state.streak > 2
                        ? MascotState.celebration
                        : MascotState.idle,
                  ),
                ),
              ),
            ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
        title: stateAsync.when(
          data: (state) {
            final progress = state.queue.isEmpty
                ? 0.0
                : state.currentIndex / state.queue.length;
            return Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 10,
                      backgroundColor:
                          isDark ? Colors.white12 : Colors.grey.shade200,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(Colors.green.shade400),
                    ),
                  ),
                ),
                if (state.streak > 0) ...[
                  const SizedBox(width: 4),
                  _StreakCounter(streak: state.streak),
                ],
              ],
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
        ),
      ),
      body: stateAsync.when(
        data: (state) {
          if (state.isFinished) {
            int? nextChapter;
            int nextNode = 0;
            if (widget.nodeIndex < 3) {
              nextChapter = widget.chapterId;
              nextNode = widget.nodeIndex + 1;
            } else {
              final chapters = ref.read(homeChaptersProvider).value ?? const [];
              final hasNextChapter =
                  chapters.any((c) => c.chapter.id == widget.chapterId + 1);
              if (hasNextChapter) {
                nextChapter = widget.chapterId + 1;
                nextNode = 0;
              }
            }

            return VictorySummaryWidget(
              xp: state.xp,
              streak: state.streak,
              maxStreak: state.maxStreak,
              accuracyPercent: state.accuracyPercent,
              practicedWords: state.practicedWords,
              onContinue: () {
                ref.invalidate(homeChaptersProvider);
                ref.invalidate(streakProvider);
                Navigator.of(context).pop();
              },
              onNextLesson: nextChapter != null
                  ? () {
                      final targetChapter = nextChapter!;
                      ref.invalidate(homeChaptersProvider);
                      ref.invalidate(streakProvider);
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => GameLessonScreen(
                            chapterId: targetChapter,
                            nodeIndex: nextNode,
                          ),
                        ),
                      );
                    }
                  : null,
            );
          }

          if (state.queue.isEmpty) {
            final lang = ref.watch(languageProvider);
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppTexts.noQuestionsInLesson(lang),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: context.themeTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(AppTexts.backButton(lang)),
                    ),
                  ],
                ),
              ),
            );
          }

          final question = state.queue[state.currentIndex];
          final lang = ref.watch(languageProvider);

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: state.streak >= 3
                        ? Padding(
                            key: ValueKey('combo_banner_${state.streak}'),
                            padding: const EdgeInsets.only(top: 4, bottom: 4),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.orange.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.orange.withValues(alpha: 0.5),
                                ),
                              ),
                              child: Text(
                                AppTexts.comboFeverBanner(
                                    lang, state.streak, state.lastXpGain),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange.shade800,
                                ),
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  Expanded(
                    child: _buildGameWidget(
                        question, state.chapterWords, state.currentIndex),
                  ),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) {
          final lang = ref.watch(languageProvider);
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    AppTexts.lessonLoadError(lang),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.themeTextPrimary),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(AppTexts.backButton(lang)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            _completedStorySceneKeys.clear();
                            ref.read(gameLessonProvider.notifier).reset();
                            ref
                                .read(gameLessonProvider.notifier)
                                .initialize(widget.chapterId, widget.nodeIndex);
                          },
                          child: Text(AppTexts.retryButton(lang)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  bool? _lastAnswerCorrect;
  int _retryEpoch = 0;

  Widget _buildGameWidget(
      GameQuestion question, List<Word> chapterWords, int currentIndex) {
    void onAnswer(bool correct) {
      if (_isTracingDrawing) {
        setState(() {
          _isTracingDrawing = false;
        });
      } else {
        _isTracingDrawing = false;
      }
      if (question.type == GameType.intro) {
        ref.read(gameLessonProvider.notifier).submitAnswer(true);
        return;
      }
      setState(() {
        _lastAnswerCorrect = correct;
      });
      if (correct) {
        final currentStreak = ref.read(gameLessonProvider).value?.streak ?? 0;
        final nextCombo = currentStreak + 1;
        ref.read(soundEffectsServiceProvider).playCorrect(combo: nextCombo);
        if (nextCombo == 3 ||
            nextCombo == 5 ||
            nextCombo == 8 ||
            nextCombo == 12) {
          ref.read(soundEffectsServiceProvider).playComboMilestone();
        }
      } else {
        ref.read(soundEffectsServiceProvider).playWrong();
      }
    }

    void proceed({bool showHelpSheet = false}) {
      final wasCorrect = _lastAnswerCorrect ?? true;
      setState(() {
        _retryEpoch = 0;
        _isTracingDrawing = false;
        _lastAnswerCorrect = null;
      });
      if (wasCorrect && question.type == GameType.story) {
        final scene = ref
            .read(storyContentRepositoryProvider)
            .getSceneForNode(widget.chapterId, widget.nodeIndex);
        if (scene != null &&
            (scene.openingLineIds.isNotEmpty || scene.questionIds.isNotEmpty)) {
          _completedStorySceneKeys
              .add('${widget.chapterId}_${widget.nodeIndex}');
        }
      }
      ref.read(gameLessonProvider.notifier).submitAnswer(wasCorrect);
      if (!wasCorrect && showHelpSheet && question.word != null) {
        WordBottomSheet.show(context, ref, question.word!);
      }
    }

    void retry() {
      setState(() {
        _retryEpoch++;
        _isTracingDrawing = false;
        _lastAnswerCorrect = null;
      });
    }

    final keyId = question is WordQuestion
        ? 'w_${question.word.id}'
        : (question is SentenceQuestion
            ? 's_${question.sentence.id}'
            : (question is DialogueQuestion
                ? 'd_${question.sceneId}_${question.questionId}'
                : 'q_$currentIndex'));
    final key = ValueKey(
        'step_${currentIndex}_${keyId}_${question.type.name}_epoch_$_retryEpoch');

    Widget content;
    if (question is SentenceQuestion) {
      content = SentenceWordBankGame(
        key: key,
        sentence: question.sentence,
        segments: question.segments,
        chapterWords: chapterWords,
        onAnswer: onAnswer,
      );
    } else if (question is WordQuestion) {
      switch (question.type) {
        case GameType.intro:
          content = WordIntroCard(
              key: key, word: question.word, onContinue: () => onAnswer(true));
          break;
        case GameType.story:
          content = StoryEncounterGame(
            key: key,
            word: question.word,
            chapterWords: chapterWords,
            onAnswer: onAnswer,
            chapterId: widget.chapterId,
            nodeIndex: widget.nodeIndex,
            allowSceneDialogue: !_completedStorySceneKeys
                .contains('${widget.chapterId}_${widget.nodeIndex}'),
          );
          break;
        case GameType.tracing:
          content = SingleChildScrollView(
            physics: _isTracingDrawing
                ? const NeverScrollableScrollPhysics()
                : const AlwaysScrollableScrollPhysics(),
            child: CharacterTracingWidget(
              key: key,
              word: question.word,
              chapterWords: chapterWords,
              onDrawingStateChanged: (drawing) {
                if (_isTracingDrawing != drawing) {
                  setState(() {
                    _isTracingDrawing = drawing;
                  });
                }
              },
              onAnswer: onAnswer,
            ),
          );
          break;
        case GameType.lego:
          content = SyllableLegoGame(
              key: key,
              word: question.word,
              chapterWords: chapterWords,
              onAnswer: onAnswer);
          break;
        case GameType.matchPairs:
          content = MatchPairsGame(
              key: key,
              word: question.word,
              chapterWords: chapterWords,
              onAnswer: onAnswer);
          break;
        case GameType.sentenceBank:
          content = SentenceWordBankGame(
              key: key,
              word: question.word,
              chapterWords: chapterWords,
              onAnswer: onAnswer);
          break;
        case GameType.listening:
          content = ListeningEarsGame(
              key: key,
              word: question.word,
              chapterWords: chapterWords,
              onAnswer: onAnswer);
          break;
      }
    } else if (question is DialogueQuestion) {
      if (question.dialogueBundle != null) {
        final bundle = question.dialogueBundle!;
        content = MultiTurnDialogueRunner(
          key: key,
          scene: bundle.scene,
          inlineBundle: bundle,
          chapterId: widget.chapterId,
          nodeIndex: widget.nodeIndex,
          onAnswer: onAnswer,
        );
      } else if (question.focusWord != null) {
        content = StoryEncounterGame(
          key: key,
          word: question.focusWord!,
          chapterWords: chapterWords,
          onAnswer: onAnswer,
          chapterId: widget.chapterId,
          nodeIndex: widget.nodeIndex,
          allowSceneDialogue: !_completedStorySceneKeys
              .contains('${widget.chapterId}_${widget.nodeIndex}'),
        );
      } else {
        final repo = ref.read(storyContentRepositoryProvider);
        final scene = repo.getSceneById(question.sceneId) ??
            repo.getSceneForNode(widget.chapterId, widget.nodeIndex);
        if (scene != null) {
          content = MultiTurnDialogueRunner(
            key: key,
            scene: scene,
            chapterId: widget.chapterId,
            nodeIndex: widget.nodeIndex,
            onAnswer: onAnswer,
          );
        } else {
          final lang = ref.watch(languageProvider);
          content = Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppTexts.unsupportedLessonStep(lang),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: context.themeTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => onAnswer(true),
                    child: Text(AppTexts.continueButton(lang)),
                  ),
                ],
              ),
            ),
          );
        }
      }
    } else {
      final lang = ref.watch(languageProvider);
      content = Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppTexts.unsupportedLessonStep(lang),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: context.themeTextPrimary,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => onAnswer(true),
                child: Text(AppTexts.continueButton(lang)),
              ),
            ],
          ),
        ),
      );
    }

    final lang = ref.watch(languageProvider);
    final isCorrect = _lastAnswerCorrect == true;
    final isWrong = _lastAnswerCorrect == false;

    final Color? frameBorderColor = isCorrect
        ? context.thaiColors.correctBorder
        : (isWrong ? context.thaiColors.wrongBorder : null);

    final Color? frameBgColor = isCorrect
        ? context.thaiColors.correctBg.withValues(alpha: 0.25)
        : (isWrong ? context.thaiColors.wrongBg.withValues(alpha: 0.25) : null);

    return AnimatedContainer(
      key: const Key('lesson_feedback_frame'),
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
                              : (question is WordQuestion
                                  ? AppTexts.wrongAnswerWithDetail(
                                      lang,
                                      question.word.sk.isNotEmpty
                                          ? question.word.sk
                                          : question.word.cz)
                                  : (question is SentenceQuestion
                                      ? AppTexts.wrongAnswerWithDetail(
                                          lang,
                                          question.sentence.sk.isNotEmpty
                                              ? question.sentence.sk
                                              : question.sentence.cz)
                                      : AppTexts.wrong(lang))),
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
                      onPressed: () => proceed(showHelpSheet: false),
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
                            onPressed: retry,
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
                            onPressed: () {
                              if (question.word != null) {
                                WordBottomSheet.show(
                                    context, ref, question.word!);
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      question is SentenceQuestion
                                          ? (question.sentence.sk.isNotEmpty
                                              ? question.sentence.sk
                                              : (question.sentence.cz.isNotEmpty
                                                  ? question.sentence.cz
                                                  : question.sentence.en))
                                          : AppTexts.dialogueSelectAnswer(lang),
                                    ),
                                    duration: const Duration(seconds: 4),
                                  ),
                                );
                              }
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
                            onPressed: () => proceed(showHelpSheet: false),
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

class _StreakCounter extends StatelessWidget {
  final int streak;

  const _StreakCounter({required this.streak});

  @override
  Widget build(BuildContext context) {
    if (streak == 0) return const SizedBox.shrink();

    final isFever = streak >= 5;

    return TweenAnimationBuilder<double>(
      key: ValueKey(streak),
      tween: Tween(begin: 1.25, end: 1.0),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) {
        return Transform.scale(
          scale: scale,
          child: child,
        );
      },
      child: isFever
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.local_fire_department,
                      color: Colors.orange, size: 16),
                  const SizedBox(width: 2),
                  Text(
                    '$streak×',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.local_fire_department,
                    color: Colors.orange, size: 18),
                const SizedBox(width: 2),
                Text(
                  '$streak',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
    );
  }
}
