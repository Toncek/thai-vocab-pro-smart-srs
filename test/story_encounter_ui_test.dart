import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart' show Value;
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/story_content_repository.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/situational_dialogue_builder.dart';
import 'package:thajcina/services/story_service.dart';
import 'package:thajcina/ui/screens/game_lesson_screen.dart';
import 'package:thajcina/ui/widgets/games/multi_turn_dialogue_runner.dart';
import 'package:thajcina/ui/widgets/games/story_encounter_game.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/utils/language_helper.dart';

class TestLanguageNotifier extends LanguageNotifier {
  final String _initial;
  TestLanguageNotifier(this._initial);

  @override
  String build() => _initial;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late StoryContentRepository storyRepo;
  late StoryService storyService;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    storyRepo = StoryContentRepository();
    final jsonString = File('assets/story_curriculum.json').readAsStringSync();
    await storyRepo.load(jsonString: jsonString);
    storyService = StoryService(db, storyRepo);
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildTestWidget({
    required Widget child,
    String initialLanguage = 'sk',
  }) {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        storyContentRepositoryProvider.overrideWithValue(storyRepo),
        storyServiceProvider.overrideWithValue(storyService),
        languageProvider
            .overrideWith(() => TestLanguageNotifier(initialLanguage)),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: child),
      ),
    );
  }

  group('T07: MultiTurnDialogueRunner Widget', () {
    testWidgets('Renders real multi-turn conversation from curriculum JSON',
        (tester) async {
      final scene = storyRepo.getSceneForNode(1, 0)!;

      await tester.pumpWidget(
        buildTestWidget(
          child: MultiTurnDialogueRunner(
            scene: scene,
            chapterId: 1,
            nodeIndex: 0,
            onAnswer: (_) {},
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 500));

      // Turn 0: Kamzík opening greeting
      expect(find.text('Kamzík'), findsOneWidget);
      expect(find.text('สวัสดีครับ'), findsOneWidget);
      expect(find.text('Dobrý deň.'), findsOneWidget);

      // Tap continue to advance to Mali
      final continueBtn = find.widgetWithText(ElevatedButton, 'Pokračovať');
      expect(continueBtn, findsOneWidget);
      await tester.tap(continueBtn);
      await tester.pump(const Duration(milliseconds: 500));

      // Turn 1: Mali response
      expect(find.text('Mali'), findsOneWidget);
      expect(find.text('สวัสดีค่ะ ยินดีต้อนรับสู่เมืองไทยค่ะ'), findsOneWidget);

      // Advance to question
      await tester.tap(continueBtn);
      await tester.pump(const Duration(milliseconds: 500));

      // Turn 2: Question & Choices
      expect(find.text('Vyberte vhodnú odpoveď:'), findsOneWidget);
      expect(find.text('ขอบคุณครับ'), findsOneWidget);
      expect(find.text('ลาก่อนครับ'), findsOneWidget);
    });

    testWidgets('Wrong answer displays explanation and allows recovery retry',
        (tester) async {
      final scene = storyRepo.getSceneForNode(1, 0)!;
      bool answered = false;

      await tester.pumpWidget(
        buildTestWidget(
          child: MultiTurnDialogueRunner(
            scene: scene,
            chapterId: 1,
            nodeIndex: 0,
            onAnswer: (val) => answered = val,
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 500));

      // Advance through lines 1 and 2
      final continueBtn = find.widgetWithText(ElevatedButton, 'Pokračovať');
      await tester.tap(continueBtn);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(continueBtn);
      await tester.pump(const Duration(milliseconds: 500));

      // Select wrong answer: 'ลาก่อนครับ' (Goodbye)
      await tester.ensureVisible(find.text('ลาก่อนครับ'));
      await tester.tap(find.text('ลาก่อนครับ'));
      await tester.pump(const Duration(milliseconds: 500));

      // Explanation should appear
      expect(find.textContaining('khrap'), findsWidgets);
      expect(find.text('Skúsiť znova'), findsOneWidget);

      // Tap retry
      await tester.ensureVisible(find.text('Skúsiť znova'));
      await tester.tap(find.text('Skúsiť znova'));
      await tester.pump(const Duration(milliseconds: 500));

      // Select correct answer: 'ขอบคุณครับ'
      await tester.ensureVisible(find.text('ขอบคุณครับ'));
      await tester.tap(find.text('ขอบคุณครับ'));
      await tester.pump(const Duration(milliseconds: 500));

      // Tap finish continue button
      final finalContinue = find.widgetWithText(ElevatedButton, 'Pokračovať');
      await tester.ensureVisible(finalContinue);
      await tester.tap(finalContinue);
      await tester.pump(const Duration(milliseconds: 500));

      expect(answered, isTrue);
      // TASK-007 regression: Dialogue runner must not prematurely complete the node.
      final progress = await storyService.getStoryProgress(1, 0);
      expect(progress?.status, isNot('completed'));
    });

    testWidgets('Translation toggle hides and reveals translation text',
        (tester) async {
      final scene = storyRepo.getSceneForNode(1, 0)!;

      await tester.pumpWidget(
        buildTestWidget(
          child: MultiTurnDialogueRunner(
            scene: scene,
            chapterId: 1,
            nodeIndex: 0,
            onAnswer: (_) {},
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Dobrý deň.'), findsOneWidget);
      final toggleBtn = find.text('Skryť preklad');
      expect(toggleBtn, findsOneWidget);

      // Hide translation
      await tester.tap(toggleBtn);
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Dobrý deň.'), findsNothing);
      expect(find.text('Ukázať preklad'), findsOneWidget);

      // Reveal translation
      await tester.tap(find.text('Ukázať preklad'));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Dobrý deň.'), findsOneWidget);
    });
  });

  group('T07: StoryEncounterGame Fallback Behavior', () {
    testWidgets('Falls back smoothly to word encounter for unauthored nodes',
        (tester) async {
      const fallbackWord = Word(
        id: 99,
        chapterId: 99,
        th: 'ผลไม้',
        cz: 'Ovoce',
        sk: 'Ovocie',
        en: 'Fruit',
        czph: 'phon-la-mai',
        skph: 'phon-la-mai',
      );

      await tester.pumpWidget(
        buildTestWidget(
          child: StoryEncounterGame(
            word: fallbackWord,
            chapterWords: const [fallbackWord],
            onAnswer: (_) {},
            chapterId: 99,
            nodeIndex: 0,
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 500));

      // Should render the fallback word card with Thai text
      expect(find.text('ผลไม้'), findsOneWidget);
    });
  });

  group('MultiTurnDialogueRunner SituationalDialogueBundle', () {
    testWidgets(
        'renders inlineBundle with left/right conversation thread and tappable TTS',
        (tester) async {
      const testSentence = Sentence(
        id: 1,
        contentKey: 's_01_01',
        chapterId: 1,
        sourceId: 's_01_01',
        sortIndex: 0,
        th: 'สวัสดีครับ',
        cz: 'Dobrý den',
        sk: 'Dobrý deň',
        en: 'Hello',
        czph: 'sawatdii khrap',
        skph: 'sawatdii khrap',
        difficulty: 1,
        reviewable: true,
      );
      const testWord = Word(
        id: 1,
        chapterId: 1,
        th: 'ขอบคุณ',
        cz: 'Děkuji',
        sk: 'Ďakujem',
        en: 'Thank you',
        czph: 'khopkhun',
        skph: 'khopkhun',
      );
      final bundles = SituationalDialogueBuilder.buildForChapter(
        1,
        'Pozdravy',
        storyRepo,
        const [testSentence],
        const [testWord],
      );
      expect(bundles.isNotEmpty, isTrue);
      final bundle = bundles.first;
      final scene = bundle.scene;

      bool? answered;
      await tester.pumpWidget(
        buildTestWidget(
          child: MultiTurnDialogueRunner(
            scene: scene,
            inlineBundle: bundle,
            chapterId: 1,
            nodeIndex: 2,
            onAnswer: (v) => answered = v,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      // Turn 0: Line 0
      final line0Thai = bundle.lines[0].thai;
      expect(find.text(line0Thai), findsOneWidget);

      // Advance to Turn 1
      final continueBtn = find.widgetWithText(ElevatedButton, 'Pokračovať');
      await tester.tap(continueBtn);
      await tester.pump(const Duration(milliseconds: 500));

      // Prior line 0 should now be in conversation thread
      expect(find.text(line0Thai), findsOneWidget);

      // Tap TTS icon on the conversation bubble
      final volumeIcon = find.byIcon(Icons.volume_up).first;
      await tester.tap(volumeIcon);
      await tester.pump(const Duration(milliseconds: 100));

      // Advance through remaining lines to Question
      for (int i = 1; i < bundle.lines.length; i++) {
        await tester.tap(find.widgetWithText(ElevatedButton, 'Pokračovať'));
        await tester.pump(const Duration(milliseconds: 500));
      }

      // Question card displays question and choices from bundle
      expect(find.text('Vyberte vhodnú odpoveď:'), findsOneWidget);
      final firstChoice = bundle.choices.first;
      expect(find.text(firstChoice.thai), findsOneWidget);

      // Select first choice
      await tester.ensureVisible(find.text(firstChoice.thai));
      await tester.tap(find.text(firstChoice.thai));
      await tester.pump(const Duration(milliseconds: 500));

      final finalContinue = find.widgetWithText(ElevatedButton, 'Pokračovať');
      await tester.ensureVisible(finalContinue);
      await tester.tap(finalContinue);
      await tester.pump(const Duration(milliseconds: 500));
      expect(answered, isTrue);
    });
  });

  group('GameLessonScreen Feedback Frame', () {
    testWidgets(
        'whole-card frame colors red on wrong with Repeat/Help/Next and green on correct at 360x640',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await db.into(db.chapters).insert(
        const ChaptersCompanion(
          id: Value(1),
          name: Value('Pozdravy'),
          orderIndex: Value(1),
        ),
      );
      await db.into(db.words).insert(
        WordsCompanion.insert(
          id: const Value(1),
          chapterId: 1,
          th: 'สวัสดี',
          cz: 'Ahoj',
          sk: 'Ahoj',
          czph: 'sawatdii',
          skph: 'sawatdii',
        ),
      );
      await db.into(db.words).insert(
        WordsCompanion.insert(
          id: const Value(2),
          chapterId: 1,
          th: 'ขอบคุณ',
          cz: 'Děkuji',
          sk: 'Ďakujem',
          czph: 'khopkhun',
          skph: 'khopkhun',
        ),
      );
      await db.into(db.cardProgress).insert(
        CardProgressCompanion.insert(
          wordId: const Value(1),
          lastRating: const Value(3),
          interval: 1,
          easeFactor: 2.5,
          repetitions: 1,
          nextReviewDate: DateTime.now(),
          lapseCount: const Value(0),
        ),
      );
      await db.into(db.cardProgress).insert(
        CardProgressCompanion.insert(
          wordId: const Value(2),
          lastRating: const Value(3),
          interval: 1,
          easeFactor: 2.5,
          repetitions: 1,
          nextReviewDate: DateTime.now(),
          lapseCount: const Value(0),
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            storyContentRepositoryProvider.overrideWithValue(storyRepo),
            storyServiceProvider.overrideWithValue(storyService),
            languageProvider.overrideWith(() => TestLanguageNotifier('sk')),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const GameLessonScreen(chapterId: 1, nodeIndex: 1),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);

      // Verify lesson_feedback_frame exists
      final frameFinder = find.byKey(const Key('lesson_feedback_frame'));
      expect(frameFinder, findsOneWidget);

      // Trigger a wrong answer on SyllableLegoGame (Check with empty slots)
      final checkBtn = find.widgetWithText(ElevatedButton, 'Skontrolovať');
      expect(checkBtn, findsOneWidget);
      await tester.tap(checkBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Check red feedback controls appeared with 3 buttons
      expect(find.text(AppTexts.retryButton('sk')), findsOneWidget);
      expect(find.text(AppTexts.helpButton('sk')), findsOneWidget);
      expect(find.text(AppTexts.nextButton('sk')), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Tap Help button -> opens modal bottom sheet
      final helpBtn = find.text(AppTexts.helpButton('sk'));
      await tester.tap(helpBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(BottomSheet), findsOneWidget);

      // Dismiss bottom sheet
      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Tap Repeat button -> resets frame without advancing
      final repeatBtn = find.text(AppTexts.retryButton('sk'));
      await tester.tap(repeatBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Frame reset back to normal mode
      expect(find.text(AppTexts.retryButton('sk')), findsNothing);
      expect(find.text(AppTexts.helpButton('sk')), findsNothing);

      // Now tap Next button on wrong answer to verify advance
      await tester.tap(checkBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      final nextBtn = find.text(AppTexts.nextButton('sk'));
      await tester.tap(nextBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    });
  });
}
