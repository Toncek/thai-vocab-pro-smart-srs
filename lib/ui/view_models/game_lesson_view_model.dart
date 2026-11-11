import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/srs_service.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/streak_service.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';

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

      if (words.isEmpty) {
        state = AsyncValue.data(GameLessonState(queue: [], chapterWords: words));
        return;
      }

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

      // Dynamic chunking: calculate batch based on nodeIndex
      // The total chapter words should be partitioned into 4 batches since there are 4 nodes
      // If there are less than 4 words, use what we have. Otherwise roughly size/4 per node.
      final int length = sortedWords.length;
      final int batchSize = (length / 4).ceil().clamp(3, 4).toInt();
      final startIndex = length > 0 ? (nodeIndex * batchSize) % length : 0;
      final limitedWords = <Word>[];
      if (length > 0) {
        for (int i = 0; i < batchSize; i++) {
          final index = (startIndex + i) % length;
          if (limitedWords.length < length) { // Prevent duplicates if sortedWords < batchSize
              limitedWords.add(sortedWords[index]);
          }
        }
      }

      final queue = <GameQuestion>[];

      // Introduce new words only if they haven't been seen yet
      final unseenWords = limitedWords.where((word) {
        final p = progressMap[word.id];
        return p == null || p.lastRating == null;
      }).toList();

      for (var word in unseenWords) {
        queue.add(GameQuestion(word, GameType.intro));
      }

      // Based on nodeIndex, isolate games:
      // Node 0: Vocabulary (MatchPairs, Story)
      // Node 1: Syllables (Lego)
      // Node 2: Tracing (Tracing)
      // Node 3: Listening (Listening)
      
      if (nodeIndex == 0) {
        final Set<String> seenTh = {};
        final Set<String> seenTr = {};
        for (var word in limitedWords) {
          final tr = word.sk.isNotEmpty ? word.sk : word.cz;
          if (word.th.length <= 18 && !seenTh.contains(word.th) && !seenTr.contains(tr)) {
            seenTh.add(word.th);
            seenTr.add(tr);
            queue.add(GameQuestion(word, GameType.matchPairs));
          }
        }
        for (var word in limitedWords) {
          queue.add(GameQuestion(word, GameType.story));
        }
      } else if (nodeIndex == 1) {
        for (var word in limitedWords) {
          queue.add(GameQuestion(word, GameType.lego));
        }
      } else if (nodeIndex == 2) {
        for (var word in limitedWords) {
          queue.add(GameQuestion(word, GameType.tracing));
        }
      } else if (nodeIndex == 3) {
        for (var word in limitedWords) {
          queue.add(GameQuestion(word, GameType.listening));
        }
      } else {
        // Fallback to match pairs and story for unknown nodes
        for (var word in limitedWords) {
          queue.add(GameQuestion(word, GameType.matchPairs));
        }
        for (var word in limitedWords) {
          queue.add(GameQuestion(word, GameType.story));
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
      lapseCount: 0,
    );

    if (isCorrect) {
      final newProgress = currentQuestion.passedOnFirstTry
          ? srs.review(currentProgress, 3)
          : srs.review(currentProgress, 2);
      await repo.updateCardProgress(newProgress);

      final nextIndex = currentState.currentIndex + 1;
      if (nextIndex >= currentState.queue.length) {
        // Finalize all words practiced in this lesson to guarantee lastRating != null
        final practicedWords = currentState.queue.map((q) => q.word).toSet().toList();
        final finalProgressMap = await repo.getProgressForWords(practicedWords.map((w) => w.id).toList());
        for (final w in practicedWords) {
          final p = finalProgressMap[w.id];
          if (p == null || p.lastRating == null) {
            final defProgress = p ?? CardProgressData(
              wordId: w.id,
              easeFactor: 2.5,
              interval: 0,
              repetitions: 0,
              nextReviewDate: DateTime.now(),
              isHidden: false,
              isSynced: false,
              lapseCount: 0,
            );
            await repo.updateCardProgress(srs.review(defProgress, 3));
          }
        }

        final cId = chapterId;
        final nId = nodeIndex;
        if (cId != null && nId != null) {
          await ref.read(appSettingsStateProvider.notifier).markAdventureNodeCompleted(cId, nId);
        }
        await ref.read(streakServiceProvider).incrementCardsToday();
        ref.invalidate(homeChaptersProvider);
        ref.invalidate(streakProvider);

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
