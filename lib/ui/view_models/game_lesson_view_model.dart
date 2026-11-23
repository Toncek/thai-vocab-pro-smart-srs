import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/story_models.dart';
import 'package:thajcina/data/models/word_extension.dart';
import 'package:thajcina/data/repositories/story_content_repository.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/engagement_service.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/situational_dialogue_builder.dart';
import 'package:thajcina/services/srs_service.dart';
import 'package:thajcina/services/story_service.dart';
import 'package:thajcina/services/streak_service.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';
import 'package:thajcina/utils/language_helper.dart';

enum GameType {
  intro,
  story,
  tracing,
  lego,
  matchPairs,
  sentenceBank,
  listening
}

sealed class LessonQuestion {
  final GameType type;
  bool passedOnFirstTry;

  LessonQuestion(this.type, {this.passedOnFirstTry = true});

  LessonQuestion cloneForRetry();
}

class WordQuestion extends LessonQuestion {
  final Word word;
  final bool isReview;

  WordQuestion({
    required this.word,
    required GameType type,
    this.isReview = false,
    bool passedOnFirstTry = true,
  }) : super(type, passedOnFirstTry: passedOnFirstTry);

  @override
  WordQuestion cloneForRetry() => WordQuestion(
        word: word,
        type: type,
        isReview: isReview,
        passedOnFirstTry: false,
      );
}

class SentenceQuestion extends LessonQuestion {
  final Sentence sentence;
  final List<String> segments;
  final bool isReview;

  SentenceQuestion({
    required this.sentence,
    required this.segments,
    required GameType type,
    this.isReview = false,
    bool passedOnFirstTry = true,
  }) : super(type, passedOnFirstTry: passedOnFirstTry);

  @override
  SentenceQuestion cloneForRetry() => SentenceQuestion(
        sentence: sentence,
        segments: segments,
        type: type,
        isReview: isReview,
        passedOnFirstTry: false,
      );
}

class DialogueQuestion extends LessonQuestion {
  final String sceneId;
  final String questionId;
  final Word? focusWord;
  final bool isReview;
  final SituationalDialogueBundle? dialogueBundle;

  DialogueQuestion({
    required this.sceneId,
    required this.questionId,
    this.focusWord,
    this.dialogueBundle,
    required GameType type,
    this.isReview = false,
    bool passedOnFirstTry = true,
  }) : super(type, passedOnFirstTry: passedOnFirstTry);

  @override
  DialogueQuestion cloneForRetry() => DialogueQuestion(
        sceneId: sceneId,
        questionId: questionId,
        focusWord: focusWord,
        dialogueBundle: dialogueBundle,
        type: type,
        isReview: isReview,
        passedOnFirstTry: false,
      );
}

typedef GameQuestion = LessonQuestion;

extension LessonQuestionExtension on LessonQuestion {
  Word? get word {
    final self = this;
    if (self is WordQuestion) return self.word;
    if (self is DialogueQuestion) return self.focusWord;
    return null;
  }
}

class GameLessonState {
  final List<Word> chapterWords;
  final List<LessonQuestion> queue;
  final int currentIndex;
  final int streak;
  final int maxStreak;
  final int xp;
  final int firstTryCorrectCount;
  final int totalGradedCount;
  final int lastXpGain;
  final bool isFinished;

  GameLessonState({
    this.chapterWords = const [],
    required this.queue,
    this.currentIndex = 0,
    this.streak = 0,
    this.maxStreak = 0,
    this.xp = 0,
    this.firstTryCorrectCount = 0,
    this.totalGradedCount = 0,
    this.lastXpGain = 0,
    this.isFinished = false,
  });

  List<Word> get practicedWords =>
      queue.map((q) => q.word).whereType<Word>().toSet().toList();

  int get accuracyPercent => totalGradedCount == 0
      ? 100
      : ((firstTryCorrectCount / totalGradedCount) * 100).round().clamp(0, 100);

  GameLessonState copyWith({
    List<Word>? chapterWords,
    List<LessonQuestion>? queue,
    int? currentIndex,
    int? streak,
    int? maxStreak,
    int? xp,
    int? firstTryCorrectCount,
    int? totalGradedCount,
    int? lastXpGain,
    bool? isFinished,
  }) {
    return GameLessonState(
      chapterWords: chapterWords ?? this.chapterWords,
      queue: queue ?? this.queue,
      currentIndex: currentIndex ?? this.currentIndex,
      streak: streak ?? this.streak,
      maxStreak: maxStreak ?? this.maxStreak,
      xp: xp ?? this.xp,
      firstTryCorrectCount: firstTryCorrectCount ?? this.firstTryCorrectCount,
      totalGradedCount: totalGradedCount ?? this.totalGradedCount,
      lastXpGain: lastXpGain ?? this.lastXpGain,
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

  static List<List<T>> partitionFourWay<T>(List<T> items) {
    final total = items.length;
    final base = total ~/ 4;
    final remainder = total % 4;
    final partitions = <List<T>>[];
    int currentStart = 0;
    for (int node = 0; node < 4; node++) {
      final size = base + (node < remainder ? 1 : 0);
      final end = currentStart + size;
      partitions.add(items.sublist(currentStart, end));
      currentStart = end;
    }
    return partitions;
  }

  String _safeLanguage() {
    try {
      return ref.read(languageProvider);
    } catch (_) {
      return 'sk';
    }
  }

  Set<int> _addMatchPairsQuestions(
    List<LessonQuestion> queue,
    List<Word> batchWords,
    bool isFallbackReview,
  ) {
    final Set<String> seenTh = {};
    final Set<String> seenTr = {};
    final Set<int> addedWordIds = {};
    final lang = _safeLanguage();
    int matchPairsCount = 0;
    for (final word in batchWords) {
      if (matchPairsCount >= 1) break;
      final tr = AppTexts.primaryText(lang, word.sk, word.cz, word.en);
      if (word.th.length <= 18 &&
          !seenTh.contains(word.th) &&
          !seenTr.contains(tr)) {
        seenTh.add(word.th);
        seenTr.add(tr);
        queue.add(WordQuestion(
          word: word,
          type: GameType.matchPairs,
          isReview: isFallbackReview,
        ));
        addedWordIds.add(word.id);
        matchPairsCount++;
      }
    }
    return addedWordIds;
  }

  void reset() {
    state = const AsyncValue.loading();
  }

  Future<List<Sentence>> _getSortedSentences(int chapterId) async {
    final repo = ref.read(vocabRepositoryProvider);
    final sentences = await repo.getSentencesForChapter(chapterId);
    if (sentences.isEmpty) return const [];

    final sentenceIds = sentences.map((s) => s.id).toList();
    final progressMap = await repo.getProgressForSentences(sentenceIds);
    final now = DateTime.now();

    final dueSentences = <Sentence>[];
    final newSentences = <Sentence>[];
    final fallbackSentences = <Sentence>[];

    for (final s in sentences) {
      final p = progressMap[s.id];
      if (p?.isHidden == true) continue;

      if (p != null && p.lastRating != null) {
        if (!p.nextReviewDate.isAfter(now)) {
          dueSentences.add(s);
        } else {
          fallbackSentences.add(s);
        }
      } else {
        newSentences.add(s);
      }
    }

    return [
      ...dueSentences,
      ...newSentences,
      ...fallbackSentences,
    ];
  }

  /// Decodes precomputed sentence segments, falling back to greedy longest-match
  /// tokenization with [chapterWords] and whitespace splitting.
  List<String> _resolveSentenceSegments(
    Sentence s,
    List<Word> chapterWords,
  ) {
    if (s.segmentsJson != null && s.segmentsJson!.isNotEmpty) {
      try {
        final List<dynamic> raw = json.decode(s.segmentsJson!) as List<dynamic>;
        final segments = raw
            .map((e) => e is Map<String, dynamic> && e['text'] != null
                ? e['text'].toString()
                : e.toString())
            .where((seg) => seg.trim().isNotEmpty)
            .toList();
        if (segments.isNotEmpty) {
          return segments;
        }
      } catch (_) {}
    }

    final trimmed = s.th.trim();
    if (trimmed.isEmpty) return const [];

    final knownTokens = <String>{};
    for (final word in chapterWords) {
      final w = word.th.trim();
      if (w.isEmpty) continue;
      knownTokens.add(w);
      for (final part in w.split(RegExp(r'\s+'))) {
        if (part.isNotEmpty) {
          knownTokens.add(part);
        }
      }
    }
    final sortedTokens = knownTokens.toList()
      ..sort((a, b) => b.length.compareTo(a.length));

    final segments = <String>[];
    final chunks =
        trimmed.split(RegExp(r'\s+')).where((c) => c.isNotEmpty).toList();

    for (final chunk in chunks) {
      int index = 0;
      final unmatched = StringBuffer();
      while (index < chunk.length) {
        String? matched;
        for (final token in sortedTokens) {
          if (token.length <= chunk.length - index &&
              chunk.startsWith(token, index)) {
            matched = token;
            break;
          }
        }
        if (matched != null) {
          if (unmatched.isNotEmpty) {
            segments.add(unmatched.toString());
            unmatched.clear();
          }
          segments.add(matched);
          index += matched.length;
        } else {
          unmatched.write(chunk[index]);
          index++;
        }
      }
      if (unmatched.isNotEmpty) {
        segments.add(unmatched.toString());
      }
    }

    return segments;
  }

  Future<void> initialize(int chapterId, int nodeIndex) async {
    this.chapterId = chapterId;
    this.nodeIndex = nodeIndex;
    state = const AsyncValue.loading();

    try {
      final repo = ref.read(vocabRepositoryProvider);
      var words = await repo.getWordsForChapter(chapterId);

      if (words.isEmpty) {
        await repo.initializeFromAssets();
        words = await repo.getWordsForChapter(chapterId);
      }

      if (words.isEmpty) {
        final allWords = await repo.getAllWords();
        if (allWords.isNotEmpty) {
          words = allWords.take(20).toList();
        }
      }

      if (words.isEmpty) {
        state =
            AsyncValue.data(GameLessonState(queue: [], chapterWords: words));
        return;
      }

      final wordIds = words.map((w) => w.id).toList();
      final progressMap = await repo.getProgressForWords(wordIds);

      final partitions = partitionFourWay(words);
      final safeNode = nodeIndex.clamp(0, 3);
      List<Word> batchWords = partitions[safeNode];
      bool isFallbackReview = false;

      if (batchWords.isEmpty && words.isNotEmpty) {
        batchWords = words.take(4).toList();
        isFallbackReview = true;
      }

      final queue = <LessonQuestion>[];

      // Introduce unseen words
      final unseenWords = batchWords.where((w) {
        final p = progressMap[w.id];
        return p == null || p.lastRating == null;
      }).toList();

      for (final word in unseenWords) {
        queue.add(WordQuestion(
            word: word, type: GameType.intro, isReview: isFallbackReview));
      }

      if (safeNode == 0) {
        _addMatchPairsQuestions(queue, batchWords, isFallbackReview);
        for (final word in batchWords) {
          queue.add(WordQuestion(
            word: word,
            type: GameType.story,
            isReview: isFallbackReview,
          ));
        }
      } else if (safeNode == 1) {
        for (final word in batchWords) {
          queue.add(WordQuestion(
            word: word,
            type: GameType.lego,
            isReview: isFallbackReview,
          ));
        }
      } else if (safeNode == 2) {
        StoryContentRepository? storyRepo;
        try {
          storyRepo = ref.read(storyContentRepositoryProvider);
        } catch (_) {}

        final sortedSentences = await _getSortedSentences(chapterId);
        final authoredScene = storyRepo?.getSceneForNode(chapterId, 2);
        final bool isAuthoredPopulated = authoredScene != null &&
            (authoredScene.openingLineIds.isNotEmpty ||
                authoredScene.questionIds.isNotEmpty);

        bool addedSituational = false;
        if (sortedSentences.isNotEmpty) {
          final lang = _safeLanguage();
          String chapterName =
              AppTexts.chapterTitle(chapterId, 'Chapter $chapterId', lang);
          try {
            final db = ref.read(appDatabaseProvider);
            final chapter = await (db.select(db.chapters)
                  ..where((c) => c.id.equals(chapterId)))
                .getSingleOrNull();
            if (chapter != null && chapter.name.trim().isNotEmpty) {
              chapterName = AppTexts.chapterTitle(
                  chapterId, chapter.name.trim(), lang);
            }
          } catch (_) {}
          final bundles = SituationalDialogueBuilder.buildForChapter(
            chapterId,
            chapterName,
            storyRepo,
            sortedSentences,
            batchWords,
          );
          if (bundles.isNotEmpty) {
            addedSituational = true;
            for (int i = 0; i < bundles.length; i++) {
              final bundle = bundles[i];
              final focusWord = batchWords.isNotEmpty
                  ? batchWords[i % batchWords.length]
                  : null;
              queue.add(DialogueQuestion(
                sceneId: bundle.scene.id,
                questionId: bundle.question?.id ?? 'q_${chapterId}_2',
                dialogueBundle: bundle,
                focusWord: focusWord,
                type: GameType.story,
                isReview: isFallbackReview,
              ));
            }
          }
        }

        if (!addedSituational) {
          if (sortedSentences.isEmpty && isAuthoredPopulated) {
            queue.add(DialogueQuestion(
              sceneId: authoredScene.id,
              questionId: authoredScene.questionIds.isNotEmpty
                  ? authoredScene.questionIds.first
                  : 'q_${chapterId}_2',
              focusWord: batchWords.isNotEmpty ? batchWords.first : null,
              type: GameType.story,
              isReview: isFallbackReview,
            ));
          } else {
            for (final word in batchWords) {
              queue.add(DialogueQuestion(
                sceneId: 'ch${chapterId.toString().padLeft(2, '0')}_node2',
                questionId: 'q_${chapterId}_2',
                focusWord: word,
                type: GameType.story,
                isReview: isFallbackReview,
              ));
            }
          }
        }
      } else {
        for (final word in batchWords) {
          queue.add(WordQuestion(
            word: word,
            type: GameType.listening,
            isReview: isFallbackReview,
          ));
        }

        final sortedSentences = await _getSortedSentences(chapterId);
        if (sortedSentences.isNotEmpty) {
          for (final s in sortedSentences) {
            final segments = _resolveSentenceSegments(s, words);
            if (segments.isNotEmpty) {
              queue.add(SentenceQuestion(
                sentence: s,
                segments: segments,
                type: GameType.sentenceBank,
              ));
            }
          }
        } else {
          for (final word in batchWords.where(
              (w) => w.parsedSyllables.length >= 2 || w.th.contains(' '))) {
            queue.add(WordQuestion(
              word: word,
              type: GameType.sentenceBank,
              isReview: isFallbackReview,
            ));
          }
        }
      }

      state =
          AsyncValue.data(GameLessonState(queue: queue, chapterWords: words));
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

    if (currentQuestion is WordQuestion) {
      final word = currentQuestion.word;
      final progressMap = await repo.getProgressForWords([word.id]);
      final currentProgress = progressMap[word.id] ??
          CardProgressData(
            wordId: word.id,
            easeFactor: 2.5,
            interval: 0,
            repetitions: 0,
            nextReviewDate: DateTime.now(),
            isHidden: false,
            isSynced: false,
            lapseCount: 0,
          );

      if (isCorrect) {
        final rating = currentQuestion.passedOnFirstTry ? 3 : 2;
        final newProgress = srs.review(currentProgress, rating);
        await repo.updateCardProgress(newProgress);
      } else {
        currentQuestion.passedOnFirstTry = false;
        final newProgress = srs.review(currentProgress, 0);
        await repo.updateCardProgress(newProgress);
      }
    } else if (currentQuestion is SentenceQuestion) {
      final sentence = currentQuestion.sentence;
      final progressMap = await repo.getProgressForSentences([sentence.id]);
      final currentProgress = progressMap[sentence.id] ??
          SentenceProgressData(
            sentenceId: sentence.id,
            easeFactor: 2.5,
            interval: 0,
            repetitions: 0,
            nextReviewDate: DateTime.now(),
            isHidden: false,
            lapseCount: 0,
          );

      if (isCorrect) {
        final rating = currentQuestion.passedOnFirstTry ? 3 : 2;
        final newProgress = srs.reviewSentence(currentProgress, rating);
        await repo.updateSentenceProgress(newProgress);
      } else {
        currentQuestion.passedOnFirstTry = false;
        final newProgress = srs.reviewSentence(currentProgress, 0);
        await repo.updateSentenceProgress(newProgress);
      }
    } else if (currentQuestion is DialogueQuestion) {
      if (currentQuestion.dialogueBundle?.sourceSentenceId != null) {
        final sId = currentQuestion.dialogueBundle!.sourceSentenceId!;
        final progressMap = await repo.getProgressForSentences([sId]);
        final currentProgress = progressMap[sId] ??
            SentenceProgressData(
              sentenceId: sId,
              easeFactor: 2.5,
              interval: 0,
              repetitions: 0,
              nextReviewDate: DateTime.now(),
              isHidden: false,
              lapseCount: 0,
            );

        if (isCorrect) {
          final rating = currentQuestion.passedOnFirstTry ? 3 : 2;
          final newProgress = srs.reviewSentence(currentProgress, rating);
          await repo.updateSentenceProgress(newProgress);
        } else {
          currentQuestion.passedOnFirstTry = false;
          final newProgress = srs.reviewSentence(currentProgress, 0);
          await repo.updateSentenceProgress(newProgress);
        }
      }
      if (currentQuestion.focusWord != null) {
        final word = currentQuestion.focusWord!;
        final progressMap = await repo.getProgressForWords([word.id]);
        final currentProgress = progressMap[word.id] ??
            CardProgressData(
              wordId: word.id,
              easeFactor: 2.5,
              interval: 0,
              repetitions: 0,
              nextReviewDate: DateTime.now(),
              isHidden: false,
              isSynced: false,
              lapseCount: 0,
            );

        if (isCorrect) {
          final rating = currentQuestion.passedOnFirstTry ? 3 : 2;
          final newProgress = srs.review(currentProgress, rating);
          await repo.updateCardProgress(newProgress);
        } else {
          currentQuestion.passedOnFirstTry = false;
          final newProgress = srs.review(currentProgress, 0);
          await repo.updateCardProgress(newProgress);
        }
      }
    }

    if (isCorrect) {
      final nextStreak = currentState.streak + 1;
      final nextMaxStreak = nextStreak > currentState.maxStreak
          ? nextStreak
          : currentState.maxStreak;
      final xpGain = nextStreak >= 5 ? 20 : (nextStreak >= 3 ? 15 : 10);
      final nextFirstTry = currentState.firstTryCorrectCount +
          (currentQuestion.passedOnFirstTry ? 1 : 0);
      final nextGraded = currentState.totalGradedCount + 1;

      final nextIndex = currentState.currentIndex + 1;
      if (nextIndex >= currentState.queue.length) {
        final practicedWords = currentState.practicedWords;
        final finalProgressMap = await repo
            .getProgressForWords(practicedWords.map((w) => w.id).toList());
        for (final w in practicedWords) {
          final p = finalProgressMap[w.id];
          if (p == null || p.lastRating == null) {
            final defProgress = p ??
                CardProgressData(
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
          await ref.read(storyServiceProvider).completeNode(cId, nId);
          await ref
              .read(appSettingsStateProvider.notifier)
              .markAdventureNodeCompleted(cId, nId);
        }
        await ref.read(streakServiceProvider).incrementCardsToday();
        try {
          await ref.read(engagementProvider.notifier).recordLessonCompleted(
                earnedXp: currentState.xp + xpGain,
                maxCombo: nextMaxStreak,
                practicedCount: currentState.practicedWords.length,
              );
          ref.invalidate(engagementProvider);
        } catch (_) {}
        ref.invalidate(homeChaptersProvider);
        ref.invalidate(streakProvider);

        state = AsyncValue.data(currentState.copyWith(
          isFinished: true,
          streak: nextStreak,
          maxStreak: nextMaxStreak,
          xp: currentState.xp + xpGain,
          firstTryCorrectCount: nextFirstTry,
          totalGradedCount: nextGraded,
          lastXpGain: xpGain,
        ));
      } else {
        state = AsyncValue.data(currentState.copyWith(
          currentIndex: nextIndex,
          streak: nextStreak,
          maxStreak: nextMaxStreak,
          xp: currentState.xp + xpGain,
          firstTryCorrectCount: nextFirstTry,
          totalGradedCount: nextGraded,
          lastXpGain: xpGain,
        ));
      }
    } else {
      currentQuestion.passedOnFirstTry = false;
      final newQueue = List<LessonQuestion>.from(currentState.queue);
      newQueue.add(currentQuestion.cloneForRetry());

      state = AsyncValue.data(currentState.copyWith(
        streak: 0,
        totalGradedCount: currentState.totalGradedCount + 1,
        lastXpGain: 0,
        queue: newQueue,
        currentIndex: currentState.currentIndex + 1,
      ));
    }
  }
}

final gameLessonProvider =
    NotifierProvider<GameLessonViewModel, AsyncValue<GameLessonState>>(
  GameLessonViewModel.new,
);
