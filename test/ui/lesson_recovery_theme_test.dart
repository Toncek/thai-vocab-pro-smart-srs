import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/script_element.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/script_mastery_service.dart';
import 'package:thajcina/ui/screens/game_lesson_screen.dart';
import 'package:thajcina/ui/screens/smart_study_screen.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/view_models/game_lesson_view_model.dart';
import 'package:thajcina/ui/view_models/smart_study_view_model.dart';
import 'package:thajcina/ui/widgets/games/word_intro_card.dart';
import 'package:thajcina/ui/widgets/syllable_xray_widget.dart';
import 'package:thajcina/utils/language_helper.dart';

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
}
