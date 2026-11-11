import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart' show Value;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/script_mastery_service.dart';
import 'package:thajcina/services/smart_queue_service.dart';
import 'package:thajcina/services/srs_service.dart';
import 'package:thajcina/ui/screens/tone_studio_screen.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/widgets/games/word_intro_card.dart';

class TestLanguageNotifier extends LanguageNotifier {
  final String _initial;
  TestLanguageNotifier(this._initial);

  @override
  String build() => _initial;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late VocabRepository repo;
  late SrsService srsService;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = VocabRepository(db);
    srsService = const SrsService();

    // Seed Chapter 1 & 2
    await db.into(db.chapters).insert(
          const ChaptersCompanion(
            id: Value(1),
            name: Value('Chapter 1'),
            orderIndex: Value(1),
          ),
        );
    await db.into(db.chapters).insert(
          const ChaptersCompanion(
            id: Value(2),
            name: Value('Chapter 2'),
            orderIndex: Value(2),
          ),
        );

    // Seed words
    // Word 1: Due, high lapse (4 lapses)
    await db.into(db.words).insert(
          const WordsCompanion(
            id: Value(101),
            chapterId: Value(1),
            th: Value('กา'),
            cz: Value('vrána'),
            sk: Value('vrana'),
            czph: Value('kaa'),
            skph: Value('kaa'),
          ),
        );
    // Word 2: Due, low lapse (1 lapse)
    await db.into(db.words).insert(
          const WordsCompanion(
            id: Value(102),
            chapterId: Value(1),
            th: Value('มา'),
            cz: Value('přijít'),
            sk: Value('prísť'),
            czph: Value('maa'),
            skph: Value('maa'),
          ),
        );
    // Word 3: Not due, high lapse (5 lapses)
    await db.into(db.words).insert(
          const WordsCompanion(
            id: Value(103),
            chapterId: Value(1),
            th: Value('ตา'),
            cz: Value('oko'),
            sk: Value('oko'),
            czph: Value('taa'),
            skph: Value('taa'),
          ),
        );
    // Word 4: Due, high lapse, but hidden
    await db.into(db.words).insert(
          const WordsCompanion(
            id: Value(104),
            chapterId: Value(1),
            th: Value('ขา'),
            cz: Value('noha'),
            sk: Value('noha'),
            czph: Value('khaa'),
            skph: Value('khaa'),
          ),
        );
    // Word 5: Chapter 2, due, high lapse (4 lapses)
    await db.into(db.words).insert(
          const WordsCompanion(
            id: Value(201),
            chapterId: Value(2),
            th: Value('ดี'),
            cz: Value('dobrý'),
            sk: Value('dobrý'),
            czph: Value('dii'),
            skph: Value('dii'),
          ),
        );

    final pastDate = DateTime.now().subtract(const Duration(days: 1));
    final futureDate = DateTime.now().add(const Duration(days: 5));

    await repo.updateCardProgress(CardProgressData(
      wordId: 101,
      easeFactor: 2.5,
      interval: 1,
      repetitions: 2,
      nextReviewDate: pastDate,
      isHidden: false,
      lastRating: 2,
      isSynced: false,
      lapseCount: 4,
      lastReviewedAt: pastDate,
    ));

    await repo.updateCardProgress(CardProgressData(
      wordId: 102,
      easeFactor: 2.5,
      interval: 1,
      repetitions: 2,
      nextReviewDate: pastDate,
      isHidden: false,
      lastRating: 3,
      isSynced: false,
      lapseCount: 1,
      lastReviewedAt: pastDate,
    ));

    await repo.updateCardProgress(CardProgressData(
      wordId: 103,
      easeFactor: 2.5,
      interval: 5,
      repetitions: 3,
      nextReviewDate: futureDate,
      isHidden: false,
      lastRating: 3,
      isSynced: false,
      lapseCount: 5,
      lastReviewedAt: pastDate,
    ));

    await repo.updateCardProgress(CardProgressData(
      wordId: 104,
      easeFactor: 2.5,
      interval: 1,
      repetitions: 2,
      nextReviewDate: pastDate,
      isHidden: true, // hidden!
      lastRating: 0,
      isSynced: false,
      lapseCount: 4,
      lastReviewedAt: pastDate,
    ));

    await repo.updateCardProgress(CardProgressData(
      wordId: 201,
      easeFactor: 2.5,
      interval: 1,
      repetitions: 2,
      nextReviewDate: pastDate,
      isHidden: false,
      lastRating: 2,
      isSynced: false,
      lapseCount: 4,
      lastReviewedAt: pastDate,
    ));
  });

  tearDown(() async {
    await db.close();
  });

  group('T09: SRS Lapse Counter & Invariants', () {
    test('Rating 0 resets reps/interval and increments lapseCount', () {
      final now = DateTime(2026, 11, 11, 12, 0);
      final initial = CardProgressData(
        wordId: 101,
        easeFactor: 2.5,
        interval: 10,
        repetitions: 4,
        nextReviewDate: now,
        isHidden: false,
        lastRating: 3,
        isSynced: true,
        lapseCount: 2,
        lastReviewedAt: now.subtract(const Duration(days: 10)),
      );

      final result = srsService.review(initial, 0, now: now);

      expect(result.repetitions, equals(0));
      expect(result.interval, equals(0));
      expect(result.lapseCount, equals(3));
      expect(result.lastReviewedAt, equals(now));
      expect(result.lastRating, equals(0));
    });

    test('Rating 3 preserves lapseCount and increments interval', () {
      final now = DateTime(2026, 11, 11, 12, 0);
      final initial = CardProgressData(
        wordId: 101,
        easeFactor: 2.5,
        interval: 1,
        repetitions: 1,
        nextReviewDate: now,
        isHidden: false,
        lastRating: 3,
        isSynced: true,
        lapseCount: 2,
        lastReviewedAt: now.subtract(const Duration(days: 1)),
      );

      final result = srsService.review(initial, 3, now: now);

      expect(result.repetitions, equals(2));
      expect(result.interval, equals(6));
      expect(result.lapseCount, equals(2)); // Unchanged
      expect(result.lastReviewedAt, equals(now));
    });
  });

  group('T09: Memory Echo Filtering & Ingestion', () {
    test(
        'getMemoryEchoWords returns only due, lapse >= 4, accessible, non-hidden cards',
        () async {
      // Only Chapter 1 accessible
      final echoesCh1 = await repo.getMemoryEchoWords(
        accessibleChapterIds: [1],
        lapseThreshold: 4,
        limit: 5,
      );

      expect(echoesCh1.length, equals(1));
      expect(echoesCh1.first.id, equals(101));

      // With Chapter 1 and Chapter 2 accessible
      final echoesAll = await repo.getMemoryEchoWords(
        accessibleChapterIds: [1, 2],
        lapseThreshold: 4,
        limit: 5,
      );

      expect(echoesAll.length, equals(2));
      final ids = echoesAll.map((w) => w.id).toSet();
      expect(ids, equals({101, 201}));
    });

    test('SmartQueueService.injectMemoryEchoes injects without duplication',
        () async {
      final queueService = SmartQueueService(
        repo: repo,
        srsService: srsService,
        chapterIds: [1, 2],
      );

      // Simulate session after cards studied or when queue is replenished
      final count =
          await queueService.injectMemoryEchoes(limit: 2, lapseThreshold: 4);
      expect(count, greaterThanOrEqualTo(1));

      // Re-injecting immediately injects 0 duplicates because they are now in the session
      final countAgain =
          await queueService.injectMemoryEchoes(limit: 2, lapseThreshold: 4);
      expect(countAgain, equals(0));
    });
  });

  group('T09: Script Mastery Reading & Writing Progression', () {
    test('Reading and writing practice record independently without clobbering',
        () async {
      const char = 'ก';

      // Record reading practice
      await repo.recordScriptReadingPractice(char, isCorrect: true);
      var progress = await repo.getScriptProgress(char);
      expect(progress, isNotNull);
      expect(progress!.readingRepetitions, equals(1));
      expect(progress.writingRepetitions, equals(0)); // untouched

      // Record writing practice
      await repo.recordScriptWritingPractice(char, isCorrect: true);
      progress = await repo.getScriptProgress(char);
      expect(progress!.readingRepetitions, equals(1));
      expect(progress.writingRepetitions, equals(1)); // updated

      // Additional reading practice
      await repo.recordScriptReadingPractice(char, isCorrect: true);
      progress = await repo.getScriptProgress(char);
      expect(progress!.readingRepetitions, equals(2));
      expect(progress.writingRepetitions, equals(1));
      expect(ScriptMasteryService.isCharacterMastered(progress), isTrue);
    });

    test('ScriptMasteryService computes progressive support levels', () {
      final masteryService =
          ScriptMasteryService(repo: repo, showPhoneticsOverride: false);

      final now = DateTime.now();
      // 'ก' is mastered
      final masteredKo = ScriptProgressData(
        charId: 'ก',
        readingEaseFactor: 2.6,
        readingInterval: 6,
        readingRepetitions: 2,
        readingNextReviewDate: now,
        writingEaseFactor: 2.6,
        writingInterval: 6,
        writingRepetitions: 1,
        writingNextReviewDate: now,
      );
      // 'า' is mastered
      final masteredAa = ScriptProgressData(
        charId: 'า',
        readingEaseFactor: 2.6,
        readingInterval: 6,
        readingRepetitions: 2,
        readingNextReviewDate: now,
        writingEaseFactor: 2.6,
        writingInterval: 6,
        writingRepetitions: 1,
        writingNextReviewDate: now,
      );

      final map = <String, ScriptProgressData>{
        'ก': masteredKo,
        'า': masteredAa,
      };

      // Both 'ก' and 'า' mastered -> thaiOnly
      final levelKaa = masteryService.computeSupportLevel(
        thaiText: 'กา',
        progressMap: map,
        showPhoneticsOverride: false,
      );
      expect(levelKaa, equals(PhoneticSupportLevel.thaiOnly));

      // 'ก' mastered, but 'ิ' and 'น' unmastered in 'กิน' -> reduced (1 of 3 mastered: ~33% -> full)
      final levelKin = masteryService.computeSupportLevel(
        thaiText: 'กิน',
        progressMap: map,
        showPhoneticsOverride: false,
      );
      expect(levelKin, equals(PhoneticSupportLevel.full));

      // User override hard override
      final overrideLevel = masteryService.computeSupportLevel(
        thaiText: 'กา',
        progressMap: map,
        showPhoneticsOverride: true,
      );
      expect(overrideLevel, equals(PhoneticSupportLevel.full));
    });
  });

  group('T09: UI Widgets', () {
    testWidgets('WordIntroCard renders with script mastery support',
        (tester) async {
      final word = Word(
        id: 101,
        chapterId: 1,
        th: 'กา',
        cz: 'vrána',
        sk: 'vrana',
        czph: 'kaa',
        skph: 'kaa',
        en: 'crow',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            vocabRepositoryProvider.overrideWithValue(repo),
            languageProvider.overrideWith(() => TestLanguageNotifier('sk')),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: WordIntroCard(
                word: word,
                onContinue: () {},
              ),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('กา'), findsOneWidget);
      expect(find.text('vrana'), findsOneWidget);
    });

    testWidgets('ToneStudioScreen renders all 3 tabs properly', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            languageProvider.overrideWith(() => TestLanguageNotifier('sk')),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ToneStudioScreen(),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Tóny a pravidlá'), findsOneWidget);
      expect(find.text('Kalkulačka'), findsOneWidget);
      expect(find.text('Matica pravidiel'), findsOneWidget);
      expect(find.text('Cvičenie tónov'), findsOneWidget);
    });
  });
}
