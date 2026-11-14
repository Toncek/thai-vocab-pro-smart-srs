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

    return Scaffold(
      backgroundColor: context.themeBackground,
      appBar: AppBar(
        backgroundColor: context.themeBackground,
        elevation: 0,
        titleSpacing: 8,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.grey),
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
              color: Colors.grey,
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
                    ? const Color(0xFFCCFBF1)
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
                      ? const Color(0xFF0F766E)
                      : Colors.grey,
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
                      backgroundColor: Colors.grey.shade200,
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
            return VictorySummaryWidget(
              xp: state.xp,
              streak: state.streak,
              practicedWords: state.practicedWords,
              onContinue: () {
                ref.invalidate(homeChaptersProvider);
                ref.invalidate(streakProvider);
                Navigator.of(context).pop();
              },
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

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: _buildGameWidget(
                  question, state.chapterWords, state.currentIndex),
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
        ref.read(soundEffectsServiceProvider).playCorrect();
      } else {
        ref.read(soundEffectsServiceProvider).playWrong();
      }
    }

    void proceed() {
      final wasCorrect = _lastAnswerCorrect ?? true;
      setState(() {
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
      if (!wasCorrect && question.word != null) {
        WordBottomSheet.show(context, ref, question.word!);
      }
    }

    void retry() {
      setState(() {
        _isTracingDrawing = false;
        _lastAnswerCorrect = null;
      });
    }

    final keyId = question is WordQuestion
        ? 'w_${question.word.id}'
        : (question is SentenceQuestion
            ? 's_${question.sentence.id}'
            : 'q_$currentIndex');
    final key = ValueKey('step_${currentIndex}_${keyId}_${question.type.name}');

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
    } else if (question is DialogueQuestion && question.focusWord != null) {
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

    if (_lastAnswerCorrect != null) {
      return Column(
        children: [
          Expanded(child: IgnorePointer(child: content)),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _lastAnswerCorrect!
                  ? context.thaiColors.correctBg
                  : context.thaiColors.wrongBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: _lastAnswerCorrect!
                      ? context.thaiColors.correctBorder
                      : context.thaiColors.wrongBorder,
                  width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                        _lastAnswerCorrect! ? Icons.check_circle : Icons.cancel,
                        color: _lastAnswerCorrect!
                            ? context.thaiColors.correctFg
                            : context.thaiColors.wrongFg,
                        size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _lastAnswerCorrect!
                            ? AppTexts.correct(ref.watch(languageProvider))
                            : (question is WordQuestion
                                ? AppTexts.wrongAnswerWithDetail(
                                    ref.watch(languageProvider),
                                    question.word.sk.isNotEmpty
                                        ? question.word.sk
                                        : question.word.cz)
                                : (question is SentenceQuestion
                                    ? AppTexts.wrongAnswerWithDetail(
                                        ref.watch(languageProvider),
                                        question.sentence.sk.isNotEmpty
                                            ? question.sentence.sk
                                            : question.sentence.cz)
                                    : AppTexts.wrong(
                                        ref.watch(languageProvider)))),
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _lastAnswerCorrect!
                                ? context.thaiColors.correctFg
                                : context.thaiColors.wrongFg),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_lastAnswerCorrect!)
                  ElevatedButton(
                    onPressed: proceed,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(
                        AppTexts.continueButton(ref.watch(languageProvider)),
                        style: const TextStyle(fontSize: 18)),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: retry,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                            side: const BorderSide(color: Colors.red, width: 2),
                            foregroundColor: Colors.red,
                          ),
                          child: Text(
                              AppTexts.retryButton(ref.watch(languageProvider)),
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: proceed,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                          child: Text(
                              AppTexts.continueButton(
                                  ref.watch(languageProvider)),
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      );
    }

    return IgnorePointer(
      ignoring: _lastAnswerCorrect != null,
      child: content,
    );
  }
}

class _StreakCounter extends StatelessWidget {
  final int streak;

  const _StreakCounter({required this.streak});

  @override
  Widget build(BuildContext context) {
    if (streak == 0) return const SizedBox.shrink();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.local_fire_department, color: Colors.orange, size: 18),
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
    );
  }
}
