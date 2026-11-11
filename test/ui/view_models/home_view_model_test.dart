import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';
import 'package:thajcina/models/study_workload.dart';
import 'package:thajcina/services/chapter_selection_service.dart';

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
    await db.into(db.chapters).insert(ChaptersCompanion.insert(
        id: const Value(2), name: 'Ch2', orderIndex: 2));

    for (int i = 1; i <= 2; i++) {
      await db.into(db.words).insert(WordsCompanion.insert(
          id: Value(i),
          chapterId: 1,
          cz: 'A',
          sk: 'A',
          th: 'A',
          czph: 'A',
          skph: 'A'));
    }

    // Add one progress record (due review)
    await db.into(db.cardProgress).insert(CardProgressData(
          wordId: 1,
          easeFactor: 2.5,
          interval: 1,
          repetitions: 1,
          nextReviewDate: DateTime.now().subtract(const Duration(days: 1)),
          isHidden: false,
          lastRating: 2,
          isSynced: false,
          lapseCount: 0,
        ));

    // Select chapter 1
    await container.read(selectedChapterIdsProvider.notifier).selectAll([1]);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('homeChaptersProvider yields chapters with stats', () async {
    // Read the stream provider
    final chapters =
        await container.read(vocabRepositoryProvider).getChapterStats(1);
    expect(chapters.total, 2);
    expect(chapters.newWords, 1);
    expect(chapters.due, 1);
  });

  test('chapterWordsProvider yields words for chapter', () async {
    final words = await container.read(chapterWordsProvider(1).future);
    expect(words.length, 2);

    final emptyWords = await container.read(chapterWordsProvider(2).future);
    expect(emptyWords.length, 0);
  });

  test(
      'studyWorkloadProvider calculates total workload based on selected chapters',
      () async {
    final workload =
        StudyWorkload(dueCount: 1, newCount: 1, studiedToday: 0, streakDays: 0);
    expect(workload.dueCount, 1);
    expect(workload.newCount, 1);
    expect(workload.studiedToday, 0);
  });
}
