import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart' show Value;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/srs_service.dart';
import 'package:thajcina/services/streak_service.dart';
import 'package:thajcina/services/sound_effects_service.dart';
import 'package:thajcina/ui/view_models/smart_study_view_model.dart';

class TestSoundEffectsService extends SoundEffectsService {
  TestSoundEffectsService(super.ref);

  int correctCalls = 0;
  int wrongCalls = 0;

  @override
  void playCorrect({int combo = 1}) {
    correctCalls++;
  }

  @override
  void playWrong() {
    wrongCalls++;
  }
}

class ThrowingVocabRepository extends VocabRepository {
  ThrowingVocabRepository(super.db);

  @override
  Future<List<Word>> getDueWordsForChapters(List<int> chapterIds, {DateTime? now}) {
    throw Exception('Simulated database failure during initialize');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late VocabRepository repo;
  late SrsService srsService;
  late StreakService streakService;
  late TestSoundEffectsService soundService;
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = VocabRepository(db);
    srsService = const SrsService();
    streakService = StreakService();

    // Seed Chapter 1 with 15 words
    await db.into(db.chapters).insert(
          const ChaptersCompanion(
            id: Value(1),
            name: Value('Chapter 1'),
            orderIndex: Value(1),
          ),
        );

    for (int i = 1; i <= 15; i++) {
      await db.into(db.words).insert(
            WordsCompanion(
              id: Value(i),
              chapterId: const Value(1),
              cz: Value('cz_$i'),
              sk: Value('sk_$i'),
              th: Value('th_$i'),
              czph: Value('ph_$i'),
              skph: Value('ph_$i'),
            ),
          );
    }

    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        vocabRepositoryProvider.overrideWithValue(repo),
        srsServiceProvider.overrideWithValue(srsService),
        streakServiceProvider.overrideWithValue(streakService),
        soundEffectsServiceProvider.overrideWith((ref) {
          return TestSoundEffectsService(ref);
        }),
      ],
    );
    soundService =
        container.read(soundEffectsServiceProvider) as TestSoundEffectsService;
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  group('SmartStudyViewModel Lifecycle & Queue Initialization', () {
    test('initial state has empty session and null queueService', () async {
      final state = await container.read(smartStudyViewModelProvider.future);
      expect(state.queueService, isNull);
      expect(state.isFlipped, isFalse);
      expect(state.isBannerVisible, isFalse);
      expect(state.lastBannerAt, equals(0));
    });

    test('initializeQueue with populated chapter loads cards into queue', () async {
      final notifier = container.read(smartStudyViewModelProvider.notifier);
      await notifier.initializeQueue([1]);

      final state = container.read(smartStudyViewModelProvider).value;
      expect(state, isNotNull);
      expect(state!.queueService, isNotNull);
      expect(state.queueService!.hasCards, isTrue);
      expect(state.queueService!.currentCard, isNotNull);
      expect(state.isFlipped, isFalse);
    });

    test('initializeQueue with empty chapter produces empty queue without error', () async {
      final notifier = container.read(smartStudyViewModelProvider.notifier);
      // Chapter 99 has no words
      await notifier.initializeQueue([99]);

      final state = container.read(smartStudyViewModelProvider).value;
      expect(state, isNotNull);
      expect(state!.queueService, isNotNull);
      expect(state.queueService!.hasCards, isFalse);
      expect(state.queueService!.currentCard, isNull);
    });

    test('initializeQueue transitions to AsyncError when repository fails', () async {
      final errorContainer = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          vocabRepositoryProvider.overrideWithValue(ThrowingVocabRepository(db)),
          srsServiceProvider.overrideWithValue(srsService),
          streakServiceProvider.overrideWithValue(streakService),
          soundEffectsServiceProvider.overrideWith((ref) => TestSoundEffectsService(ref)),
        ],
      );
      addTearDown(errorContainer.dispose);

      final notifier = errorContainer.read(smartStudyViewModelProvider.notifier);
      await notifier.initializeQueue([1]);

      final state = errorContainer.read(smartStudyViewModelProvider);
      expect(state.hasError, isTrue);
      expect(
        state.error,
        equals('Vyskytla sa neočakávaná chyba. Skúste to prosím znova.'),
      );
    });
  });

  group('Card Flipping & Review Ratings', () {
    test('flipCard toggles isFlipped state and is reset by reviewCard', () async {
      final notifier = container.read(smartStudyViewModelProvider.notifier);
      await notifier.initializeQueue([1]);

      expect(container.read(smartStudyViewModelProvider).value?.isFlipped, isFalse);

      notifier.flipCard();
      expect(container.read(smartStudyViewModelProvider).value?.isFlipped, isTrue);

      notifier.flipCard();
      expect(container.read(smartStudyViewModelProvider).value?.isFlipped, isFalse);

      notifier.flipCard();
      expect(container.read(smartStudyViewModelProvider).value?.isFlipped, isTrue);

      // Review resets isFlipped to false
      await notifier.reviewCard(3);
      expect(container.read(smartStudyViewModelProvider).value?.isFlipped, isFalse);
    });

    test('flipCard does not throw when state.value is uninitialized', () {
      final uninitializedContainer = ProviderContainer();
      addTearDown(uninitializedContainer.dispose);

      final notifier = uninitializedContainer.read(smartStudyViewModelProvider.notifier);
      expect(() => notifier.flipCard(), returnsNormally);
    });

    test('reviewCard rating 0 triggers playWrong and updates streak count', () async {
      final notifier = container.read(smartStudyViewModelProvider.notifier);
      await notifier.initializeQueue([1]);

      await notifier.reviewCard(0);

      expect(soundService.wrongCalls, equals(1));
      expect(soundService.correctCalls, equals(0));

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('cards_today'), equals(1));
    });

    test('reviewCard ratings 2, 3, 4 trigger playCorrect and update stats appropriately', () async {
      final notifier = container.read(smartStudyViewModelProvider.notifier);
      await notifier.initializeQueue([1]);

      // Rating 2
      await notifier.reviewCard(2);
      expect(soundService.correctCalls, equals(1));

      // Rating 3
      await notifier.reviewCard(3);
      expect(soundService.correctCalls, equals(2));

      // Rating 4 (Easy / learned)
      await notifier.reviewCard(4);
      expect(soundService.correctCalls, equals(3));
      expect(soundService.wrongCalls, equals(0));

      final state = container.read(smartStudyViewModelProvider).value!;
      expect(state.queueService!.stats.learnedCount, equals(1));
      expect(state.queueService!.stats.cardsStudied, equals(3));
    });

    test('defensive calls to reviewCard when queue is not loaded are safe', () async {
      final notifier = container.read(smartStudyViewModelProvider.notifier);
      // Without initializeQueue
      await notifier.reviewCard(4);
      expect(soundService.correctCalls, equals(0));
      expect(soundService.wrongCalls, equals(0));
    });
  });

  group('Banner Visibility & Auto-Dismissal', () {
    test('banner appears on 10 cards studied and auto-dismisses after 1500ms', () async {
      final notifier = container.read(smartStudyViewModelProvider.notifier);
      await notifier.initializeQueue([1]);

      // Study 9 cards -> banner should not be visible
      for (int i = 0; i < 9; i++) {
        await notifier.reviewCard(3);
        final state = container.read(smartStudyViewModelProvider).value!;
        expect(state.isBannerVisible, isFalse);
        expect(state.lastBannerAt, equals(0));
      }

      // 10th card -> banner becomes visible
      await notifier.reviewCard(3);
      var state = container.read(smartStudyViewModelProvider).value!;
      expect(state.queueService!.stats.cardsStudied, equals(10));
      expect(state.isBannerVisible, isTrue);
      expect(state.lastBannerAt, equals(10));

      // Auto-dismiss after 1500ms
      await Future.delayed(const Duration(milliseconds: 1600));

      state = container.read(smartStudyViewModelProvider).value!;
      expect(state.isBannerVisible, isFalse);
      expect(state.lastBannerAt, equals(10));

      // 11th card -> banner remains false
      await notifier.reviewCard(3);
      state = container.read(smartStudyViewModelProvider).value!;
      expect(state.isBannerVisible, isFalse);
      expect(state.lastBannerAt, equals(10));
    });
  });

  group('Session Discard & Commit Handlers', () {
    test('discardSession reverts DB card progress changes made during the session', () async {
      // Pre-set word 1 with specific progress
      final initialDate = DateTime(2026, 11, 10);
      await repo.updateCardProgress(CardProgressData(
        wordId: 1,
        easeFactor: 2.5,
        interval: 1,
        repetitions: 1,
        nextReviewDate: initialDate,
        isHidden: false,
        lastRating: 3,
        isSynced: false,
        lapseCount: 0,
      ));

      final notifier = container.read(smartStudyViewModelProvider.notifier);
      await notifier.initializeQueue([1]);

      // Review word 1 with rating 4
      await notifier.reviewCard(4);

      // Verify DB was modified during the active session
      var inDb = await repo.getProgressForWords([1]);
      expect(inDb[1]?.repetitions, equals(2));
      expect(inDb[1]?.lastRating, equals(4));

      // Discard session
      await notifier.discardSession();

      // Verify DB was reverted back to initial progress
      inDb = await repo.getProgressForWords([1]);
      expect(inDb[1]?.repetitions, equals(1));
      expect(inDb[1]?.lastRating, equals(3));
    });

    test('commitSession and discardSession do not crash when queue is uninitialized', () async {
      final notifier = container.read(smartStudyViewModelProvider.notifier);
      expect(() async => await notifier.commitSession(), returnsNormally);
      expect(() async => await notifier.discardSession(), returnsNormally);
    });

    test('commitSession runs cleanly on populated queue without errors', () async {
      final notifier = container.read(smartStudyViewModelProvider.notifier);
      await notifier.initializeQueue([1]);
      await notifier.reviewCard(3);

      await expectLater(notifier.commitSession(), completes);
    });
  });
}
