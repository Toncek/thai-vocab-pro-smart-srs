import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/story_content_repository.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/story_service.dart';
import 'package:thajcina/ui/widgets/games/multi_turn_dialogue_runner.dart';
import 'package:thajcina/ui/widgets/games/story_encounter_game.dart';
import 'package:thajcina/ui/theme/app_theme.dart';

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
      await tester.tap(find.text('ลาก่อนครับ'));
      await tester.pump(const Duration(milliseconds: 500));

      // Explanation should appear
      expect(find.textContaining('khrap'), findsWidgets);
      expect(find.text('Skúsiť znova'), findsOneWidget);

      // Tap retry
      await tester.tap(find.text('Skúsiť znova'));
      await tester.pump(const Duration(milliseconds: 500));

      // Select correct answer: 'ขอบคุณครับ'
      await tester.tap(find.text('ขอบคุณครับ'));
      await tester.pump(const Duration(milliseconds: 500));

      // Tap finish continue button
      final finalContinue = find.widgetWithText(ElevatedButton, 'Pokračovať');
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
}
