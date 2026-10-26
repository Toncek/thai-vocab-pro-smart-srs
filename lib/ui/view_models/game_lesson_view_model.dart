import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/srs_service.dart';
import 'package:thajcina/data/database/app_database.dart';

enum GameType { intro, story, tracing, lego, matchPairs, sentenceBank, listening }

class GameQuestion {
  final Word word;
  final GameType type;
  bool passedOnFirstTry = true;

  GameQuestion(this.word, this.type);
}

class GameLessonState {
  final List<Word> chapterWords;
  final List<GameQuestion> queue;
  final int currentIndex;
  final int streak;
  final int xp;
  final bool isFinished;

  GameLessonState({
    this.chapterWords = const [],
    required this.queue,
    this.currentIndex = 0,
    this.streak = 0,
    this.xp = 0,
    this.isFinished = false,
  });

  GameLessonState copyWith({
    List<Word>? chapterWords,
    List<GameQuestion>? queue,
    int? currentIndex,
    int? streak,
    int? xp,
    bool? isFinished,
  }) {
    return GameLessonState(
      chapterWords: chapterWords ?? this.chapterWords,
      queue: queue ?? this.queue,
      currentIndex: currentIndex ?? this.currentIndex,
      streak: streak ?? this.streak,
      xp: xp ?? this.xp,
      isFinished: isFinished ?? this.isFinished,
    );
  }
}

class GameLessonViewModel extends Notifier<AsyncValue<GameLessonState>> {
  int? chapterId;
  int? nodeIndex;

  @override
  AsyncValue<GameLessonState> build() {
    return const AsyncValue.loading();
  }

  Future<void> initialize(int chapterId, int nodeIndex) async {
    this.chapterId = chapterId;
    this.nodeIndex = nodeIndex;
    state = const AsyncValue.loading();

    try {
      final repo = ref.read(vocabRepositoryProvider);
      final words = await repo.getWordsForChapter(chapterId);

      final wordIds = words.map((w) => w.id).toList();
      final progressMap = await repo.getProgressForWords(wordIds);

      // Sort words: prioritize unseen (lastRating == null), then lower intervals
      final sortedWords = List<Word>.from(words)..sort((a, b) {
        final pa = progressMap[a.id];
        final pb = progressMap[b.id];
        final aSeen = pa != null && pa.lastRating != null;
        final bSeen = pb != null && pb.lastRating != null;

        if (!aSeen && bSeen) return -1;
        if (aSeen && !bSeen) return 1;
        if (aSeen && bSeen) return pa.interval.compareTo(pb.interval);
        return 0;
      });

      final limitedWords = sortedWords.take(4).toList();

      final queue = <GameQuestion>[];

      // Step 1: Intro for all
      for (var word in limitedWords) {
        queue.add(GameQuestion(word, GameType.intro));
      }

      // Step 2: Match pairs for all these 4 words
      for (var word in limitedWords) {
        queue.add(GameQuestion(word, GameType.matchPairs));
      }

      // Steps 3 & 4: Word specific games based on nodeIndex
      for (var word in limitedWords) {
        if (nodeIndex == 0) {
          queue.add(GameQuestion(word, GameType.story));
          queue.add(GameQuestion(word, GameType.tracing));
        } else if (nodeIndex == 1) {
          queue.add(GameQuestion(word, GameType.listening));
          queue.add(GameQuestion(word, GameType.lego));
        } else if (nodeIndex == 2) {
          queue.add(GameQuestion(word, GameType.story));
          queue.add(GameQuestion(word, GameType.sentenceBank));
        } else {
          queue.add(GameQuestion(word, GameType.listening));
          queue.add(GameQuestion(word, GameType.tracing));
        }
      }

      state = AsyncValue.data(GameLessonState(queue: queue, chapterWords: words));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void submitAnswer(bool isCorrect) async {
    final currentState = state.value;
    if (currentState == null || currentState.isFinished) return;

    final currentQuestion = currentState.queue[currentState.currentIndex];
    final repo = ref.read(vocabRepositoryProvider);
    final srs = ref.read(srsServiceProvider);

    final progressMap = await repo.getProgressForWords([currentQuestion.word.id]);
    final currentProgress = progressMap[currentQuestion.word.id] ?? CardProgressData(
      wordId: currentQuestion.word.id,
      easeFactor: 2.5,
      interval: 0,
      repetitions: 0,
      nextReviewDate: DateTime.now(),
      isHidden: false,
      isSynced: false,
    );

    if (isCorrect) {
      if (currentQuestion.passedOnFirstTry) {
        final newProgress = srs.review(currentProgress, 3);
        await repo.updateCardProgress(newProgress);
      }

      final nextIndex = currentState.currentIndex + 1;
      if (nextIndex >= currentState.queue.length) {
        state = AsyncValue.data(currentState.copyWith(
          isFinished: true,
          streak: currentState.streak + 1,
          xp: currentState.xp + 10,
        ));
      } else {
        state = AsyncValue.data(currentState.copyWith(
          currentIndex: nextIndex,
          streak: currentState.streak + 1,
          xp: currentState.xp + 10,
        ));
      }
    } else {
      currentQuestion.passedOnFirstTry = false;
      final newProgress = srs.review(currentProgress, 0);
      await repo.updateCardProgress(newProgress);

      final newQueue = List<GameQuestion>.from(currentState.queue);
      newQueue.add(GameQuestion(currentQuestion.word, currentQuestion.type));

      state = AsyncValue.data(currentState.copyWith(
        streak: 0,
        queue: newQueue,
        currentIndex: currentState.currentIndex + 1,
      ));
    }
  }
}

final gameLessonProvider = NotifierProvider<GameLessonViewModel, AsyncValue<GameLessonState>>(
  GameLessonViewModel.new,
);
