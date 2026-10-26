import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/ui/view_models/game_lesson_view_model.dart';
import 'package:thajcina/ui/widgets/kamzik_mascot_widget.dart';
import 'package:thajcina/ui/widgets/victory_summary_widget.dart';
import 'package:thajcina/ui/widgets/word_bottom_sheet.dart';

import 'package:thajcina/ui/widgets/games/story_encounter_game.dart';
import 'package:thajcina/ui/widgets/games/character_tracing_widget.dart';
import 'package:thajcina/ui/widgets/games/syllable_lego_game.dart';
import 'package:thajcina/ui/widgets/games/match_pairs_game.dart';
import 'package:thajcina/ui/widgets/games/sentence_word_bank_game.dart';
import 'package:thajcina/ui/widgets/games/listening_ears_game.dart';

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
  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
      ref.read(gameLessonProvider.notifier).initialize(widget.chapterId, widget.nodeIndex)
    );
  }

  @override
  Widget build(BuildContext context) {
    final stateAsync = ref.watch(gameLessonProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.grey),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: stateAsync.when(
          data: (state) {
            final progress = state.queue.isEmpty ? 0.0 : state.currentIndex / state.queue.length;
            return Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 12,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.green.shade400),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                _StreakCounter(streak: state.streak),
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
              onContinue: () => Navigator.of(context).pop(),
            );
          }

          if (state.queue.isEmpty) {
            return const Center(child: Text('Žiadne otázky v tejto lekcii.'));
          }

          final question = state.queue[state.currentIndex];

          return SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: _buildGameWidget(question, state.chapterWords),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: KamzikMascotWidget(
                      state: state.streak > 2 ? MascotState.celebration : MascotState.idle,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildGameWidget(GameQuestion question, List<Word> chapterWords) {
    void onAnswer(bool correct) {
      ref.read(gameLessonProvider.notifier).submitAnswer(correct);
      if (!correct) {
        WordBottomSheet.show(context, ref, question.word);
      }
    }

    switch (question.type) {
      case GameType.story:
        return StoryEncounterGame(word: question.word, chapterWords: chapterWords, onAnswer: onAnswer);
      case GameType.tracing:
        return CharacterTracingWidget(word: question.word, chapterWords: chapterWords, onAnswer: onAnswer);
      case GameType.lego:
        return SyllableLegoGame(word: question.word, onAnswer: onAnswer);
      case GameType.matchPairs:
        return MatchPairsGame(word: question.word, chapterWords: chapterWords, onAnswer: onAnswer);
      case GameType.sentenceBank:
        return SentenceWordBankGame(word: question.word, chapterWords: chapterWords, onAnswer: onAnswer);
      case GameType.listening:
        return ListeningEarsGame(word: question.word, chapterWords: chapterWords, onAnswer: onAnswer);
    }
  }
}

class _StreakCounter extends StatelessWidget {
  final int streak;

  const _StreakCounter({required this.streak});

  @override
  Widget build(BuildContext context) {
    if (streak == 0) return const SizedBox.shrink();

    return AnimatedScale(
      scale: 1.1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.elasticOut,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.local_fire_department, color: Colors.orange),
          const SizedBox(width: 4),
          Text(
            '$streak',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.orange,
            ),
          ),
        ],
      ),
    );
  }
}
