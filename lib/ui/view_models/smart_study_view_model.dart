import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/smart_queue_service.dart';
import 'package:thajcina/services/srs_service.dart';
import 'package:thajcina/services/streak_service.dart';
import 'package:thajcina/services/sound_effects_service.dart';
import 'package:thajcina/utils/language_helper.dart';

class SmartStudySessionState {
  final SmartQueueService? queueService;
  final List<Word> contextWords;
  final bool isFlipped;
  final bool isBannerVisible;
  final int lastBannerAt;

  SmartStudySessionState({
    this.queueService,
    this.contextWords = const [],
    this.isFlipped = false,
    this.isBannerVisible = false,
    this.lastBannerAt = 0,
  });

  SmartStudySessionState copyWith({
    SmartQueueService? queueService,
    List<Word>? contextWords,
    bool? isFlipped,
    bool? isBannerVisible,
    int? lastBannerAt,
  }) {
    return SmartStudySessionState(
      queueService: queueService ?? this.queueService,
      contextWords: contextWords ?? this.contextWords,
      isFlipped: isFlipped ?? this.isFlipped,
      isBannerVisible: isBannerVisible ?? this.isBannerVisible,
      lastBannerAt: lastBannerAt ?? this.lastBannerAt,
    );
  }
}

class SmartStudyViewModel extends AsyncNotifier<SmartStudySessionState> {
  late final StreakService _streakService;

  @override
  Future<SmartStudySessionState> build() async {
    _streakService = ref.watch(streakServiceProvider);
    return SmartStudySessionState();
  }

  Future<void> initializeQueue(List<int> chapterIds) async {
    state = const AsyncLoading();
    try {
      final repo = ref.read(vocabRepositoryProvider);
      final srsService = ref.read(srsServiceProvider);
      final service = SmartQueueService(
        repo: repo,
        srsService: srsService,
        chapterIds: chapterIds,
      );
      await service.initialize();
      final contextWords = await repo.getWordsForChapters(chapterIds);
      state = AsyncData(SmartStudySessionState(
        queueService: service,
        contextWords: contextWords,
      ));
    } catch (e, st) {
      state = AsyncError(
          AppTexts.unexpectedErrorRetry(ref.read(languageProvider)), st);
    }
  }

  void flipCard() {
    if (state.value == null) return;
    state =
        AsyncData(state.value!.copyWith(isFlipped: !state.value!.isFlipped));
  }

  Future<void> reviewCard(int rating) async {
    if (state.value == null || state.value!.queueService == null) return;

    if (rating == 0) {
      ref.read(soundEffectsServiceProvider).playWrong();
    } else {
      ref.read(soundEffectsServiceProvider).playCorrect();
    }

    final current = state.value!;
    await current.queueService!.advance(rating);
    await _streakService.incrementCardsToday();

    bool showBanner = false;
    int bannerAt = current.lastBannerAt;
    final studied = current.queueService!.stats.cardsStudied;

    if (studied > 0 && studied % 10 == 0 && studied != bannerAt) {
      bannerAt = studied;
      showBanner = true;
    }

    state = AsyncData(current.copyWith(
      isFlipped: false,
      isBannerVisible: showBanner,
      lastBannerAt: bannerAt,
    ));

    if (showBanner) {
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (state.value != null) {
          state = AsyncData(state.value!.copyWith(isBannerVisible: false));
        }
      });
    }
  }

  Future<void> discardSession() async {
    if (state.value?.queueService != null) {
      await state.value!.queueService!.discardSession();
    }
  }

  Future<void> commitSession() async {
    if (state.value?.queueService != null) {
      // Database is updated incrementally in SmartQueueService
    }
  }
}

final smartStudyViewModelProvider =
    AsyncNotifierProvider<SmartStudyViewModel, SmartStudySessionState>(
        SmartStudyViewModel.new);
