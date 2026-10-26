import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/ui/view_models/study_view_model.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});

    db = AppDatabase.forTesting(DatabaseConnection(NativeDatabase.memory()));
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
      ],
    );

    // Seed data
    await db.into(db.chapters).insert(ChaptersCompanion.insert(
        id: const Value(1), name: 'Ch1', orderIndex: 1));
    await db.into(db.words).insert(WordsCompanion.insert(
        id: const Value(1),
        chapterId: 1,
        cz: 'A',
        sk: 'A',
        th: 'A',
        czph: 'A',
        skph: 'A'));
    await db.into(db.words).insert(WordsCompanion.insert(
        id: const Value(2),
        chapterId: 1,
        cz: 'B',
        sk: 'B',
        th: 'B',
        czph: 'B',
        skph: 'B'));
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('reviewCard updates state and schedules commit correctly', () async {
    final viewModel = container.read(studyViewModelProvider.notifier);
    final repo = container.read(vocabRepositoryProvider);

    final words = await repo.getWordsForChapter(1);

    // Initial state
    expect(container.read(studyViewModelProvider).currentIndex, 0);

    // Review first word with rating 4 (Easy)
    await viewModel.reviewCard(words[0], 4);

    var state = container.read(studyViewModelProvider);
    expect(state.currentIndex, 1);
    expect(state.learnedCount, 1);
    expect(state.reviewCount, 0);
    expect(state.pendingProgress.containsKey(1), isTrue);

    // Review second word with rating 0 (Again)
    await viewModel.reviewCard(words[1], 0);

    state = container.read(studyViewModelProvider);
    expect(state.currentIndex, 2);
    expect(state.learnedCount, 1);
    expect(state.reviewCount, 1);
    expect(state.pendingProgress.length, 2);

    // Commit changes
    await viewModel.commitSessionChanges();
    state = container.read(studyViewModelProvider);
    expect(state.isSessionCommitted, isTrue);
    expect(state.pendingProgress.isEmpty, isTrue);

    // Verify DB
    final saved = await db.select(db.cardProgress).get();
    expect(saved.length, 2);
    final w1Progress = saved.firstWhere((p) => p.wordId == 1);
    expect(w1Progress.lastRating, 4);
    final w2Progress = saved.firstWhere((p) => p.wordId == 2);
    expect(w2Progress.lastRating, 0);
  });

  test('flipCard toggles isFlipped state', () {
    final viewModel = container.read(studyViewModelProvider.notifier);

    expect(container.read(studyViewModelProvider).isFlipped, isFalse);
    viewModel.flipCard();
    expect(container.read(studyViewModelProvider).isFlipped, isTrue);
    viewModel.flipCard();
    expect(container.read(studyViewModelProvider).isFlipped, isFalse);
  });
}
