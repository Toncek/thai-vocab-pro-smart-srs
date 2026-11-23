import 'dart:convert';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/models/access_tier.dart';
import 'package:thajcina/services/chapter_access_service.dart';
import 'package:thajcina/services/chapter_selection_service.dart';
import 'package:thajcina/services/sound_effects_service.dart';
import 'package:thajcina/services/srs_exercise_preferences.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/ui/screens/home_screen.dart';
import 'package:thajcina/ui/screens/smart_study_screen.dart';
import 'package:thajcina/ui/screens/study_screen.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/widgets/srs_exercise_picker_dialog.dart';
import 'package:thajcina/ui/widgets/srs_exercise_runner.dart';
import 'package:thajcina/utils/language_helper.dart';

class _NoOpTtsService extends TtsService {
  @override
  Future<void> initTts() async {}

  @override
  Future<bool> speak(String text, {double rate = 1.0}) async => true;
}

class _NoOpSoundEffectsService extends SoundEffectsService {
  _NoOpSoundEffectsService(super.ref);

  @override
  void playCorrect({int combo = 1}) {}

  @override
  void playWrong() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late VocabRepository repo;

  Future<void> seedDatabase() async {
    for (int ch = 1; ch <= 3; ch++) {
      await db.into(db.chapters).insert(
            ChaptersCompanion.insert(
              id: Value(ch),
              name: 'Kapitola $ch',
              orderIndex: ch,
            ),
          );
    }

    final syllablesJson = jsonEncode([
      {
        'raw_syllable': 'มา',
        'initial_consonant_char': 'ม',
        'vowel_pattern_char': '-า',
        'final_consonant_char': '',
        'tone_mark': '',
        'tone': 'mid',
        'transcribed_syllable': 'maa',
        'is_implicit_vowel': false,
      }
    ]);

    await db.into(db.words).insert(
          WordsCompanion.insert(
            id: const Value(1),
            chapterId: 1,
            cz: 'Přijít',
            sk: 'Prísť',
            th: 'มา',
            czph: 'maa',
            skph: 'maa',
            en: const Value('Come'),
            syllablesJson: Value(syllablesJson),
          ),
        );
    await db.into(db.words).insert(
          WordsCompanion.insert(
            id: const Value(2),
            chapterId: 1,
            cz: 'Jít',
            sk: 'Ísť',
            th: 'ไป',
            czph: 'pai',
            skph: 'pai',
            en: const Value('Go'),
          ),
        );
    await db.into(db.words).insert(
          WordsCompanion.insert(
            id: const Value(3),
            chapterId: 2,
            cz: 'Dobrý',
            sk: 'Dobrý',
            th: 'ดี',
            czph: 'dii',
            skph: 'dii',
            en: const Value('Good'),
          ),
        );

    // Mark word 1 as seen & due so Precvičiť označené also has words.
    await db.into(db.cardProgress).insert(
          CardProgressData(
            wordId: 1,
            easeFactor: 2.5,
            interval: 1,
            repetitions: 1,
            nextReviewDate: DateTime.now().subtract(const Duration(days: 1)),
            isHidden: false,
            lastRating: 3,
            isSynced: false,
            lapseCount: 0,
          ),
        );
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = VocabRepository(db);
    await seedDatabase();
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildApp(Widget child) {
    final testTheme = ThemeData(
      useMaterial3: true,
      extensions: const [AppTheme.statusLight, AppTheme.thaiLight],
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppTheme.primary,
        primary: AppTheme.primary,
        surface: AppTheme.surface,
      ),
      scaffoldBackgroundColor: AppTheme.background,
      textTheme: ThemeData.light(useMaterial3: true).textTheme.copyWith(
            bodyMedium: const TextStyle(fontSize: 12),
          ),
    );
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        vocabRepositoryProvider.overrideWithValue(repo),
        chapterAccessServiceProvider
            .overrideWithValue(ChapterAccessService(AccessTier.free)),
        ttsServiceProvider.overrideWithValue(_NoOpTtsService()),
        soundEffectsServiceProvider.overrideWith(
          (ref) => _NoOpSoundEffectsService(ref),
        ),
      ],
      child: MaterialApp(
        theme: testTheme,
        home: child,
      ),
    );
  }

  group('SrsExercisePreferencesService & pickSrsExerciseForWord', () {
    test('SrsExercisePreferencesService defaults to all 7 minigames enabled',
        () async {
      SharedPreferences.setMockInitialValues({});
      final service = SrsExercisePreferencesService();
      final enabled = await service.getEnabledExercises();
      expect(enabled.length, equals(7));
      expect(enabled, equals(SrsExerciseType.values.toSet()));

      await service.saveEnabledExercises({
        SrsExerciseType.anki,
        SrsExerciseType.dialogue,
      });
      final reloaded = await service.getEnabledExercises();
      expect(reloaded, equals({SrsExerciseType.anki, SrsExerciseType.dialogue}));
    });

    test('pickSrsExerciseForWord filters incompatible types and falls back to anki',
        () {
      const wordNoSyllables = Word(
        id: 10,
        chapterId: 1,
        cz: 'A',
        sk: 'A',
        th: 'ก',
        czph: 'k',
        skph: 'k',
        en: 'A',
      );
      const wordWithSyllables = Word(
        id: 11,
        chapterId: 1,
        cz: 'B',
        sk: 'B',
        th: 'มา',
        czph: 'maa',
        skph: 'maa',
        en: 'B',
        syllablesJson:
            '[{"raw_syllable":"มา","initial_consonant_char":"ม","vowel_pattern_char":"-า","final_consonant_char":"","tone_mark":"","tone":"mid","transcribed_syllable":"maa"}]',
      );

      // Single word + lego disabled via missing syllables -> fallback to anki
      expect(
        pickSrsExerciseForWord(
          wordNoSyllables,
          {SrsExerciseType.lego, SrsExerciseType.matchPairs},
          [wordNoSyllables],
          0,
        ),
        equals(SrsExerciseType.anki),
      );

      // Word with syllables and >= 2 contextWords cycles through compatible types
      final enabled = {
        SrsExerciseType.matchPairs,
        SrsExerciseType.lego,
        SrsExerciseType.listening,
      };
      expect(
        pickSrsExerciseForWord(
          wordWithSyllables,
          enabled,
          [wordWithSyllables, wordNoSyllables],
          0,
        ),
        equals(SrsExerciseType.matchPairs),
      );
      expect(
        pickSrsExerciseForWord(
          wordWithSyllables,
          enabled,
          [wordWithSyllables, wordNoSyllables],
          1,
        ),
        equals(SrsExerciseType.lego),
      );
      expect(
        pickSrsExerciseForWord(
          wordWithSyllables,
          enabled,
          [wordWithSyllables, wordNoSyllables],
          2,
        ),
        equals(SrsExerciseType.listening),
      );
    });
  });

  Future<void> pumpFrames(WidgetTester tester, {int count = 5}) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 40)),
    );
    for (int i = 0; i < count; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  group('HomeScreen SRS first launch, picker dialog, and runner at 360x640',
      () {
    testWidgets(
        'first launch defaults chapters [1, 2] checked; Začať učenie opens picker and launches SmartStudyScreen',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildApp(const HomeScreen()));
      await pumpFrames(tester, count: 6);

      // Switch to Flashcards/SRS tab.
      await tester.tap(find.text(AppTexts.tabFlashcards('sk')));
      await pumpFrames(tester);

      // Chapters 1 & 2 should be checked by default, chapter 3 unchecked.
      final container = ProviderScope.containerOf(
        tester.element(find.byType(HomeScreen)),
      );
      expect(container.read(selectedChapterIdsProvider), equals([1, 2]));

      // Sticky bar shows Začať učenie.
      final startStudyFinder = find.textContaining('Začať učenie');
      expect(startStudyFinder, findsOneWidget);

      await tester.tap(startStudyFinder);
      await pumpFrames(tester);

      // Picker dialog opened with all 7 checkboxes checked by default.
      expect(find.byType(SrsExercisePickerDialog), findsOneWidget);
      for (final type in SrsExerciseType.values) {
        final tile = tester.widget<CheckboxListTile>(
          find.byKey(ValueKey('srs_exercise_checkbox_${type.name}')),
        );
        expect(tile.value, isTrue);
      }

      // Deselect all -> Start button disabled.
      await tester.tap(find.byKey(const Key('srs_picker_toggle_all')));
      await pumpFrames(tester, count: 2);
      final disabledStart = tester.widget<ElevatedButton>(
        find.byKey(const Key('srs_picker_start')),
      );
      expect(disabledStart.onPressed, isNull);

      // Select dialogue only and start -> launches SmartStudyScreen with minigame.
      final dialogueCheckbox = find.byKey(
        ValueKey('srs_exercise_checkbox_${SrsExerciseType.dialogue.name}'),
      );
      await tester.ensureVisible(dialogueCheckbox);
      await pumpFrames(tester, count: 2);
      await tester.tap(dialogueCheckbox);
      await pumpFrames(tester, count: 2);
      await tester.tap(find.byKey(const Key('srs_picker_start')));
      await pumpFrames(tester, count: 6);

      expect(find.byType(SmartStudyScreen), findsOneWidget);
      expect(find.byType(SrsMinigameCard), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 400));
    });

    testWidgets(
        'Precvičiť označené opens picker, unchecking/starting launches StudyScreen at 360x640',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildApp(const HomeScreen()));
      await pumpFrames(tester, count: 6);

      // Switch to Flashcards/SRS tab.
      await tester.tap(find.text(AppTexts.tabFlashcards('sk')));
      await pumpFrames(tester);

      final practiceSelectedFinder = find.text('Precvičiť označené');
      expect(practiceSelectedFinder, findsOneWidget);

      await tester.tap(practiceSelectedFinder);
      await pumpFrames(tester);

      expect(find.byType(SrsExercisePickerDialog), findsOneWidget);
      for (final type in SrsExerciseType.values) {
        final tile = tester.widget<CheckboxListTile>(
          find.byKey(ValueKey('srs_exercise_checkbox_${type.name}')),
        );
        expect(tile.value, isTrue);
      }

      // Uncheck Anki so a minigame runs, keep others, and tap Start.
      await tester.tap(
        find.byKey(ValueKey('srs_exercise_checkbox_${SrsExerciseType.anki.name}')),
      );
      await pumpFrames(tester, count: 2);
      await tester.tap(find.byKey(const Key('srs_picker_start')));
      await pumpFrames(tester, count: 6);

      expect(find.byType(StudyScreen), findsOneWidget);
      expect(find.byType(SrsMinigameCard), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 400));
    });

    testWidgets(
        'SrsMinigameCard emits ratings 3 (first try), 2 (retry), and 0 (wrong)',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const word1 = Word(
        id: 1,
        chapterId: 1,
        cz: 'Přijít',
        sk: 'Prísť',
        th: 'มา',
        czph: 'maa',
        skph: 'maa',
        en: 'Come',
      );
      const word2 = Word(
        id: 2,
        chapterId: 1,
        cz: 'Jít',
        sk: 'Ísť',
        th: 'ไป',
        czph: 'pai',
        skph: 'pai',
        en: 'Go',
      );

      final ratings = <int>[];

      Widget wrapCard(int stepIndex) {
        return buildApp(
          Scaffold(
            body: SrsMinigameCard(
              key: ValueKey('card_$stepIndex'),
              word: word1,
              exerciseType: SrsExerciseType.dialogue,
              contextWords: const [word1, word2],
              stepIndex: stepIndex,
              onCompleted: ratings.add,
            ),
          ),
        );
      }

      // 1) First-try correct -> rating 3
      await tester.pumpWidget(wrapCard(0));
      await pumpFrames(tester);
      await tester.tap(find.text('Prísť'));
      await tester.pump(const Duration(milliseconds: 700));
      await pumpFrames(tester);
      await tester.tap(find.byKey(const Key('srs_minigame_continue')));
      await pumpFrames(tester, count: 2);
      expect(ratings, equals([3]));

      // 2) Wrong -> Retry -> Correct -> rating 2
      await tester.pumpWidget(wrapCard(1));
      await pumpFrames(tester);
      await tester.tap(find.text('Ísť'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await pumpFrames(tester);
      await tester.tap(find.byKey(const Key('srs_minigame_retry')));
      await pumpFrames(tester);
      await tester.tap(find.text('Prísť'));
      await tester.pump(const Duration(milliseconds: 700));
      await pumpFrames(tester);
      await tester.tap(find.byKey(const Key('srs_minigame_continue')));
      await pumpFrames(tester, count: 2);
      expect(ratings, equals([3, 2]));

      // 3) Wrong -> Next -> rating 0
      await tester.pumpWidget(wrapCard(2));
      await pumpFrames(tester);
      await tester.tap(find.text('Ísť'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await pumpFrames(tester);
      await tester.tap(find.byKey(const Key('srs_minigame_next')));
      await pumpFrames(tester, count: 2);
      expect(ratings, equals([3, 2, 0]));
    });
  });
}
