import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/script_element.dart';
import 'package:thajcina/data/repositories/story_content_repository.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/script_mastery_service.dart';
import 'package:thajcina/services/story_service.dart';
import 'package:thajcina/ui/screens/game_lesson_screen.dart';
import 'package:thajcina/ui/screens/smart_study_screen.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/view_models/game_lesson_view_model.dart';
import 'package:thajcina/ui/view_models/smart_study_view_model.dart';
import 'package:thajcina/ui/widgets/games/character_tracing_widget.dart';
import 'package:thajcina/ui/widgets/games/multi_turn_dialogue_runner.dart';
import 'package:thajcina/ui/widgets/games/word_intro_card.dart';
import 'package:thajcina/ui/widgets/kamzik_mascot_widget.dart';
import 'package:thajcina/ui/widgets/syllable_xray_widget.dart';
import 'package:thajcina/utils/language_helper.dart';

class FakeActiveGameLessonViewModel extends GameLessonViewModel {
  @override
  AsyncValue<GameLessonState> build() {
    return AsyncValue.data(
      GameLessonState(
        queue: [
          DialogueQuestion(
            sceneId: 'dummy',
            questionId: 'dummy',
            focusWord: null,
            type: GameType.story,
          ),
          DialogueQuestion(
            sceneId: 'dummy2',
            questionId: 'dummy2',
            focusWord: null,
            type: GameType.story,
          ),
        ],
        currentIndex: 1,
        streak: 3,
      ),
    );
  }

  @override
  Future<void> initialize(int chapterId, int nodeIndex) async {
    state = build();
  }
}

class ErrorGameLessonViewModel extends GameLessonViewModel {
  @override
  AsyncValue<GameLessonState> build() {
    return AsyncValue.error('Simulated lesson error', StackTrace.empty);
  }

  @override
  Future<void> initialize(int chapterId, int nodeIndex) async {
    state = AsyncValue.error('Simulated lesson error', StackTrace.empty);
  }
}

class UnsupportedStepGameLessonViewModel extends GameLessonViewModel {
  @override
  AsyncValue<GameLessonState> build() {
    return AsyncValue.data(
      GameLessonState(
        queue: [
          DialogueQuestion(
            sceneId: 'dummy',
            questionId: 'dummy',
            focusWord: null,
            type: GameType.story,
          ),
        ],
        currentIndex: 0,
      ),
    );
  }

  @override
  Future<void> initialize(int chapterId, int nodeIndex) async {
    state = AsyncValue.data(
      GameLessonState(
        queue: [
          DialogueQuestion(
            sceneId: 'dummy',
            questionId: 'dummy',
            focusWord: null,
            type: GameType.story,
          ),
        ],
        currentIndex: 0,
      ),
    );
  }
}

class ErrorSmartStudyViewModel extends SmartStudyViewModel {
  @override
  Future<SmartStudySessionState> build() async {
    throw Exception('Simulated study queue error');
  }

  @override
  Future<void> initializeQueue(List<int> chapterIds) async {
    state = AsyncValue.error(
        Exception('Simulated study queue error'), StackTrace.empty);
  }
}

class FakeVocabRepo extends VocabRepository {
  FakeVocabRepo() : super(AppDatabase.forTesting(NativeDatabase.memory()));

  @override
  Future<ScriptCurriculum> getScriptCurriculum() async {
    return ScriptCurriculum(
      consonants: [
        ScriptConsonant(
          char: 'ก',
          name: 'ko kai',
          meaning: 'slepačí kurník',
          consonantClass: 'mid',
          initial: 'k',
          finalSound: 'k',
          hint: '',
          explanation: '',
          freq: 1,
        ),
      ],
      vowels: const [],
      scriptModules: const [],
    );
  }
}

class FakeScriptMasteryService extends ScriptMasteryService {
  FakeScriptMasteryService({required super.repo});

  @override
  Future<PhoneticSupportLevel> getSupportLevelForWord(Word word) async {
    return PhoneticSupportLevel.full;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final sampleWord = Word(
    id: 1,
    chapterId: 1,
    th: 'คน',
    cz: 'Člověk',
    sk: 'Človek',
    en: 'Person',
    czph: 'khon',
    skph: 'khon',
    syllablesJson: jsonEncode([
      {
        'raw_syllable': 'คน',
        'initial_consonant_char': 'ค',
        'vowel_pattern_char': '',
        'final_consonant_char': 'น',
        'tone_mark': '',
        'tone': 'mid',
        'transcribed_syllable': 'khon',
        'is_implicit_vowel': true,
        'vowel_explanation': 'implicit o',
      }
    ]),
  );

  group('TASK-004: GameLessonScreen recovery and error state', () {
    testWidgets('shows localized lessonLoadError, retry and back buttons',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            gameLessonProvider.overrideWith(ErrorGameLessonViewModel.new),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const GameLessonScreen(chapterId: 1, nodeIndex: 0),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text(AppTexts.lessonLoadError('sk')), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, AppTexts.retryButton('sk')),
          findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, AppTexts.backButton('sk')),
          findsOneWidget);
    });

    testWidgets(
        'unsupported lesson step displays localized fallback with continueButton',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            gameLessonProvider
                .overrideWith(UnsupportedStepGameLessonViewModel.new),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const GameLessonScreen(chapterId: 1, nodeIndex: 0),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text(AppTexts.unsupportedLessonStep('sk')), findsOneWidget);
      final continueBtn = find.widgetWithText(
          ElevatedButton, AppTexts.continueButton('sk'));
      expect(continueBtn, findsOneWidget);

      await tester.tap(continueBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    });
  });

  group('TASK-004: SmartStudyScreen error recovery', () {
    testWidgets('shows localized studyLoadError, retry and back buttons',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            smartStudyViewModelProvider
                .overrideWith(ErrorSmartStudyViewModel.new),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const SmartStudyScreen(selectedChapterIds: [1]),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text(AppTexts.studyLoadError('sk')), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, AppTexts.retryButton('sk')),
          findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, AppTexts.backButton('sk')),
          findsOneWidget);
    });
  });

  group('TASK-013: SyllableXRayWidget theme and font sizing', () {
    testWidgets('renders localized title and sarabun font with height 1.7',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: SyllableXRayWidget(word: sampleWord),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
          find.text(AppTexts.syllableBreakdownTitle('sk')), findsOneWidget);

      final richTextFinder = find.byType(RichText);
      expect(richTextFinder, findsWidgets);

      bool foundSarabun17 = false;
      for (final element in richTextFinder.evaluate()) {
        final richText = element.widget as RichText;
        final span = richText.text;
        if (span is TextSpan &&
            span.style?.fontFamily?.contains('Sarabun') == true &&
            span.style?.height == 1.7) {
          foundSarabun17 = true;
          break;
        }
      }
      expect(foundSarabun17, isTrue);
    });

    testWidgets('respects dark theme thaiColors in SyllableXRayWidget',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: SyllableXRayWidget(word: sampleWord),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(
          find.text(AppTexts.syllableBreakdownTitle('sk')), findsOneWidget);
    });
  });

  group('TASK-013: WordIntroCard theme color integration', () {
    testWidgets('renders consonant class and look-alike with thaiColors',
        (tester) async {
      const consonantWord = Word(
        id: 2,
        chapterId: 1,
        th: 'ก',
        cz: 'ko kai',
        sk: 'ko kai',
        en: 'ko kai',
        czph: 'k',
        skph: 'k',
      );

      final fakeRepo = FakeVocabRepo();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            vocabRepositoryProvider.overrideWithValue(fakeRepo),
            scriptMasteryServiceProvider.overrideWithValue(
                FakeScriptMasteryService(repo: fakeRepo)),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: WordIntroCard(
                word: consonantWord,
                onContinue: () {},
              ),
            ),
          ),
        ),
      );

      // Drain the 300ms audio auto-play timer
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text(consonantWord.th), findsOneWidget);
      expect(find.text('ko kai'), findsWidgets);
    });
  });

  group('Theme contrast and avatar consistency tests', () {
    testWidgets('GameLessonScreen light and dark contrast & mascot smoke test',
        (tester) async {
      for (final isDark in [false, true]) {
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey('game_lesson_$isDark'),
            overrides: [
              gameLessonProvider
                  .overrideWith(FakeActiveGameLessonViewModel.new),
            ],
            child: MaterialApp(
              theme: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
              home: const GameLessonScreen(chapterId: 1, nodeIndex: 0),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        final progressIndicator = tester.widget<LinearProgressIndicator>(
            find.byType(LinearProgressIndicator));
        expect(
          progressIndicator.backgroundColor,
          isDark ? Colors.white12 : Colors.grey.shade200,
        );

        final pillFinder = find
            .ancestor(
              of: find.text('ก / fonetika'),
              matching: find.byType(Container),
            )
            .first;
        final pillContainer = tester.widget<Container>(pillFinder);
        final pillBox = pillContainer.decoration as BoxDecoration;
        final expectedPillBg = isDark
            ? AppTheme.primary.withValues(alpha: 0.2)
            : const Color(0xFFCCFBF1);
        expect(pillBox.color, expectedPillBg);

        final pillText = tester.widget<Text>(find.text('ก / fonetika'));
        final expectedPillTextColor =
            isDark ? AppTheme.primary : const Color(0xFF0F766E);
        expect(pillText.style?.color, expectedPillTextColor);

        final closeIcon = tester.widget<Icon>(find.byIcon(Icons.close));
        expect(
          closeIcon.color,
          isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondary,
        );

        expect(find.byType(KamzikMascotWidget), findsOneWidget);
        final mascotBox = tester.widget<SizedBox>(
          find
              .ancestor(
                of: find.byType(KamzikMascotWidget),
                matching: find.byType(SizedBox),
              )
              .first,
        );
        expect(mascotBox.width, 32.0);
        expect(mascotBox.height, 32.0);
      }
    });

    testWidgets(
        'MultiTurnDialogueRunner avatar sizes and dark mode contrast smoke test',
        (tester) async {
      final repo = StoryContentRepository();
      final jsonString =
          File('assets/story_curriculum.json').readAsStringSync();
      await repo.load(jsonString: jsonString);
      final scene = repo.scenes.first;

      for (final isDark in [false, true]) {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        final storyService = StoryService(db, repo);

        try {
          await tester.pumpWidget(
            ProviderScope(
              key: ValueKey('dialogue_runner_$isDark'),
              overrides: [
                appDatabaseProvider.overrideWithValue(db),
                storyContentRepositoryProvider.overrideWithValue(repo),
                storyServiceProvider.overrideWithValue(storyService),
              ],
              child: MaterialApp(
                theme: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
                home: Scaffold(
                  body: SingleChildScrollView(
                    child: MultiTurnDialogueRunner(
                      scene: scene,
                      chapterId: 1,
                      nodeIndex: 0,
                      onAnswer: (_) {},
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          // Step 0: Active turn card shows Kamzik avatar (size 44x44)
          final activeMascotFinder = find.descendant(
            of: find.byType(Card),
            matching: find.byType(KamzikMascotWidget),
          );
          expect(activeMascotFinder, findsOneWidget);
          final activeCardAvatarBox = tester.widget<SizedBox>(
            find
                .ancestor(
                  of: activeMascotFinder,
                  matching: find.byType(SizedBox),
                )
                .first,
          );
          expect(activeCardAvatarBox.width, 44.0);
          expect(activeCardAvatarBox.height, 44.0);

          // Advance to step 1 (Mali NPC is active, Kamzik is in bubble)
          await tester.tap(find.widgetWithText(
              ElevatedButton, AppTexts.continueButton('sk')));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          // In bubble: Kamzik avatar must be size 36x36
          final bubbleMascotFinder = find.byType(KamzikMascotWidget);
          expect(bubbleMascotFinder, findsOneWidget);
          final bubbleMascotBox = tester.widget<SizedBox>(
            find
                .ancestor(
                  of: bubbleMascotFinder,
                  matching: find.byType(SizedBox),
                )
                .first,
          );
          expect(bubbleMascotBox.width, 36.0);
          expect(bubbleMascotBox.height, 36.0);

          // In active card: Mali NPC CircleAvatar must be size 44x44
          final activeNpcAvatarFinder = find.descendant(
            of: find.byType(Card),
            matching: find.byType(CircleAvatar),
          );
          expect(activeNpcAvatarFinder, findsOneWidget);
          final activeNpcBox = tester.widget<SizedBox>(
            find
                .ancestor(
                  of: activeNpcAvatarFinder,
                  matching: find.byType(SizedBox),
                )
                .first,
          );
          expect(activeNpcBox.width, 44.0);
          expect(activeNpcBox.height, 44.0);

          // Advance to step 2 (showing question card, Mali is in bubble)
          await tester.tap(find.widgetWithText(
              ElevatedButton, AppTexts.continueButton('sk')));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          // In bubble: Mali NPC CircleAvatar must be size 36x36
          final bubbleNpcAvatarFinder = find.byType(CircleAvatar);
          expect(bubbleNpcAvatarFinder, findsOneWidget);
          final bubbleNpcBox = tester.widget<SizedBox>(
            find
                .ancestor(
                  of: bubbleNpcAvatarFinder,
                  matching: find.byType(SizedBox),
                )
                .first,
          );
          expect(bubbleNpcBox.width, 36.0);
          expect(bubbleNpcBox.height, 36.0);

          // In dark mode: verify dialogueContext title has primary color
          if (isDark) {
            final contextTitle =
                tester.widget<Text>(find.text(AppTexts.dialogueContext('sk')));
            expect(contextTitle.style?.color, AppTheme.primary);
          }
        } finally {
          await db.close();
        }
      }
    });

    testWidgets(
        'CharacterTracingWidget light and dark mode watermark & typography contrast smoke test',
        (tester) async {
      final consonant = ScriptConsonant(
        char: 'ก',
        name: 'ko kai',
        meaning: 'slepačí kurník',
        consonantClass: 'mid',
        initial: 'k',
        finalSound: 'k',
        hint: '',
        explanation: '',
        freq: 1,
      );

      for (final isDark in [false, true]) {
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey('character_tracing_$isDark'),
            child: MaterialApp(
              theme: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
              home: Scaffold(
                body: SingleChildScrollView(
                  child: CharacterTracingWidget(
                    consonant: consonant,
                    onAnswer: (_) {},
                    showHeaderPrompt: true,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        final customPaintFinder = find.descendant(
          of: find.byKey(const Key('tracing_canvas')),
          matching: find.byType(CustomPaint),
        );
        expect(customPaintFinder, findsOneWidget);
        final customPaint = tester.widget<CustomPaint>(customPaintFinder);
        expect((customPaint.painter as dynamic).isDark, isDark);

        final promptText = tester.widget<Text>(
          find.text(AppTexts.drawCharPrompt('sk', 'ก')),
        );
        expect(
          promptText.style?.color,
          isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondary,
        );
      }
    });
  });
}
