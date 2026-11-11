import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/srs_service.dart';
import 'package:thajcina/services/streak_service.dart';

class StudySessionState {
  final int currentIndex;
  final bool isFlipped;
  final int learnedCount;
  final int reviewCount;
  final bool isSessionCommitted;
  final Map<int, CardProgressData> pendingProgress;
  final Set<int> pendingHidden;
  final Set<int> pendingDeleted;

  StudySessionState({
    this.currentIndex = 0,
    this.isFlipped = false,
    this.learnedCount = 0,
    this.reviewCount = 0,
    this.isSessionCommitted = false,
    this.pendingProgress = const {},
    this.pendingHidden = const {},
    this.pendingDeleted = const {},
  });

  StudySessionState copyWith({
    int? currentIndex,
    bool? isFlipped,
    int? learnedCount,
    int? reviewCount,
    bool? isSessionCommitted,
    Map<int, CardProgressData>? pendingProgress,
    Set<int>? pendingHidden,
    Set<int>? pendingDeleted,
  }) {
    return StudySessionState(
      currentIndex: currentIndex ?? this.currentIndex,
      isFlipped: isFlipped ?? this.isFlipped,
      learnedCount: learnedCount ?? this.learnedCount,
      reviewCount: reviewCount ?? this.reviewCount,
      isSessionCommitted: isSessionCommitted ?? this.isSessionCommitted,
      pendingProgress: pendingProgress ?? this.pendingProgress,
      pendingHidden: pendingHidden ?? this.pendingHidden,
      pendingDeleted: pendingDeleted ?? this.pendingDeleted,
    );
  }
}

class StudyViewModel extends Notifier<StudySessionState> {
  late final VocabRepository _repo;
  late final SrsService _srsService;
  late final StreakService _streakService;

  @override
  StudySessionState build() {
    _repo = ref.watch(vocabRepositoryProvider);
    _srsService = ref.watch(srsServiceProvider);
    _streakService = ref.watch(streakServiceProvider);
    return StudySessionState();
  }

  void flipCard() {
    state = state.copyWith(isFlipped: !state.isFlipped);
  }

  Future<void> reviewCard(Word word, int rating) async {
    final progressMap = await _repo.getProgressForWords([word.id]);
    final currentProgress = progressMap[word.id] ??
        CardProgressData(
          wordId: word.id,
          easeFactor: 2.5,
          interval: 1,
          repetitions: 0,
          nextReviewDate: DateTime.now(),
          isHidden: false,
          lastRating: null,
          isSynced: false,
          lapseCount: 0,
        );

    final updatedProgress = _srsService.review(currentProgress, rating);
    final newPendingProgress =
        Map<int, CardProgressData>.from(state.pendingProgress);
    newPendingProgress[word.id] = updatedProgress;

    final newPendingDeleted = Set<int>.from(state.pendingDeleted);
    newPendingDeleted.remove(word.id);

    int newLearnedCount = state.learnedCount;
    int newReviewCount = state.reviewCount;
    if (rating == 4) {
      newLearnedCount++;
    } else {
      newReviewCount++;
    }

    await _streakService.incrementCardsToday();

    state = state.copyWith(
      pendingProgress: newPendingProgress,
      pendingDeleted: newPendingDeleted,
      learnedCount: newLearnedCount,
      reviewCount: newReviewCount,
      isFlipped: false,
      currentIndex: state.currentIndex + 1,
    );
  }

  Future<void> commitSessionChanges() async {
    if (state.isSessionCommitted) return;

    if (state.pendingProgress.isNotEmpty) {
      await _repo
          .updateCardProgressBatch(state.pendingProgress.values.toList());
    }

    if (state.pendingDeleted.isNotEmpty) {
      await _repo.deleteProgressForWordIds(state.pendingDeleted.toList());
    }

    state = state.copyWith(
      pendingProgress: {},
      pendingHidden: {},
      pendingDeleted: {},
      isSessionCommitted: true,
    );
  }

  void hideCard(int wordId) {
    final newPendingHidden = Set<int>.from(state.pendingHidden);
    newPendingHidden.add(wordId);
    state = state.copyWith(
      pendingHidden: newPendingHidden,
      isFlipped: false,
      currentIndex: state.currentIndex + 1,
    );
  }

  void discardSession() {
    state = state.copyWith(
      pendingProgress: {},
      pendingHidden: {},
      pendingDeleted: {},
    );
  }
}

final studyViewModelProvider =
    NotifierProvider<StudyViewModel, StudySessionState>(StudyViewModel.new);
