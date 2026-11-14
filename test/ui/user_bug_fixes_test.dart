import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/chapter_with_stats.dart';
import 'package:thajcina/data/models/word_extension.dart';
import 'package:thajcina/data/repositories/story_content_repository.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/story_service.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/ui/screens/about_screen.dart';
import 'package:thajcina/ui/screens/game_lesson_screen.dart';
import 'package:thajcina/ui/screens/tabs/adventure_map_tab.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/view_models/game_lesson_view_model.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';
import 'package:thajcina/ui/widgets/games/character_tracing_widget.dart';
import 'package:thajcina/ui/widgets/games/listening_ears_game.dart';
import 'package:thajcina/ui/widgets/games/match_pairs_game.dart';
import 'package:thajcina/ui/widgets/games/multi_turn_dialogue_runner.dart';
import 'package:thajcina/ui/widgets/games/syllable_lego_game.dart';
import 'package:thajcina/ui/widgets/memory_echo_sheet.dart';
import 'package:thajcina/utils/language_helper.dart';

class _TestLanguageNotifier extends LanguageNotifier {
  final String _lang;
  _TestLanguageNotifier(this._lang);

  @override
  String build() => _lang;
}

class _FailingTtsService extends TtsService {
  @override
  Future<bool> speak(String text, {double rate = 1.0}) async => false;
}

class _RecordingTtsService extends TtsService {
  final List<String> spoken = [];

  @override
  Future<bool> speak(String text, {double rate = 1.0}) async {
    spoken.add(text);
    return true;
  }
}

class _TracingLessonViewModel extends GameLessonViewModel {
  final Word word;
  _TracingLessonViewModel(this.word);

  @override
  AsyncValue<GameLessonState> build() {
    return AsyncValue.data(
      GameLessonState(
        queue: [
          WordQuestion(word: word, type: GameType.tracing),
        ],
        chapterWords: [word],
      ),
    );
  }

  @override
  Future<void> initialize(int chapterId, int nodeIndex) async {
    state = AsyncValue.data(
      GameLessonState(
        queue: [
          WordQuestion(word: word, type: GameType.tracing),
        ],
        chapterWords: [word],
      ),
    );
  }
}

double _contrastRatio(Color fg, Color bg) {
  final l1 = fg.computeLuminance();
  final l2 = bg.computeLuminance();
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'completed_adventure_nodes': <String>[],
      'language_preference': 'sk',
    });
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets(
      'MatchPairsGame selected card in dark mode uses opaque fill and high-contrast readable text',
      (tester) async {
    const word1 = Word(
      id: 1,
      chapterId: 1,
      th: 'สวัสดี',
      cz: 'Ahoj',
      sk: 'Ahoj',
      czph: 'sa-wat-dii',
      skph: 'sa-wat-dii',
      en: 'Hello',
    );
    const word2 = Word(
      id: 2,
      chapterId: 1,
      th: 'ขอบคุณ',
      cz: 'Děkuji',
      sk: 'Ďakujem',
      czph: 'khop-khun',
      skph: 'khop-khun',
      en: 'Thank you',
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: MatchPairsGame(
              word: word1,
              chapterWords: const [word1, word2],
              onAnswer: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('สวัสดี'));
    await tester.pumpAndSettle();

    final textWidget = tester.widget<Text>(find.text('สวัสดี'));
    final fgColor = textWidget.style?.color;
    expect(fgColor, isNotNull);

    final cardContainer = tester
        .widgetList<Container>(
          find.ancestor(
            of: find.text('สวัสดี'),
            matching: find.byType(Container),
          ),
        )
        .firstWhere((c) {
          final dec = c.decoration;
          return dec is BoxDecoration && dec.borderRadius != null;
        });
    final boxDec = cardContainer.decoration as BoxDecoration;
    final bgColor = boxDec.color!;
    expect(bgColor.a, equals(1.0),
        reason: 'Selected card fill must be opaque so boxShadow cannot bleed');
    expect(_contrastRatio(fgColor!, bgColor), greaterThanOrEqualTo(4.5),
        reason: 'Selected card text in dark mode must remain clearly legible');
  });

  testWidgets(
      'CharacterTracingWidget inside GameLessonScreen fits 360x640 with Check button visible and working',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const word = Word(
      id: 10,
      chapterId: 1,
      th: 'ก',
      cz: 'Kuře',
      sk: 'Kura',
      czph: 'ko kai',
      skph: 'ko kai',
      en: 'Chicken',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          gameLessonProvider.overrideWith(() => _TracingLessonViewModel(word)),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const GameLessonScreen(chapterId: 1, nodeIndex: 2),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);

    final checkFinder = find.text(AppTexts.checkButton('sk'));
    expect(checkFinder, findsOneWidget);
    final checkRect = tester.getRect(checkFinder);
    expect(checkRect.bottom, lessThanOrEqualTo(640.0));
    expect(checkRect.right, lessThanOrEqualTo(360.0));

    final canvasFinder = find.byKey(const Key('tracing_canvas'));
    final canvasRect = tester.getRect(canvasFinder);
    final start =
        CharacterTracingWidget.calculateStartPoint('ก', canvasRect.size);
    final gesture = await tester.startGesture(canvasRect.topLeft + start);
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(5, -15));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(10, -20));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(15, -15));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(15, 10));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(10, 25));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(checkFinder);
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text(AppTexts.continueButton('sk')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('StrokeAssessment accepts vertical/thin Thai dependent marks', () {
    final start =
        CharacterTracingWidget.calculateStartPoint('่', const Size(300, 300));
    final points = List<Offset?>.generate(
      7,
      (i) => start + Offset(2.0, i * 6.0),
    );
    final result = StrokeAssessment.evaluate(
      points: points,
      targetChar: '่',
      size: const Size(300, 300),
    );
    expect(result.isValid, isTrue);
  });

  testWidgets(
      'ListeningEarsGame works in Czech locale and exposes fallback Thai text when TTS is unavailable',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const w1 = Word(
      id: 1,
      chapterId: 1,
      th: 'ขอบคุณ',
      cz: 'Děkuji mnohokrát příteli',
      sk: 'Ďakujem pekne',
      czph: 'khop-khun',
      skph: 'khop-khun',
      en: 'Thank you',
    );
    const w2 = Word(
      id: 2,
      chapterId: 1,
      th: 'สวัสดี',
      cz: 'Dobrý den',
      sk: 'Dobrý deň',
      czph: 'sa-wat-dii',
      skph: 'sa-wat-dii',
      en: 'Hello',
    );

    bool? answered;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          languageProvider.overrideWith(() => _TestLanguageNotifier('cz')),
          ttsServiceProvider.overrideWithValue(_FailingTtsService()),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: ListeningEarsGame(
              word: w1,
              chapterWords: const [w1, w2],
              onAnswer: (val) => answered = val,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('listening_ears_hint_content')), findsOneWidget);
    expect(find.text('ขอบคุณ'), findsOneWidget);
    expect(find.text('Děkuji mnohokrát příteli'), findsOneWidget);

    await tester.tap(find.text('Děkuji mnohokrát příteli'));
    await tester.pump(const Duration(seconds: 1));
    expect(answered, isTrue);
  });

  testWidgets(
      'AdventureMapTabWidget & AboutScreen fit 360x640 cleanly with First Footsteps visible/startable and no Settings overflow',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final storyRepo = StoryContentRepository();
    final jsonString = File('assets/story_curriculum.json').readAsStringSync();
    await storyRepo.load(jsonString: jsonString);

    final chapter1 = ChapterWithStats(
      chapter: const Chapter(id: 1, name: 'Pozdravy', orderIndex: 1),
      newCount: 4,
      learningCount: 0,
      learnedCount: 0,
      dueCount: 0,
      totalCount: 4,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          storyContentRepositoryProvider.overrideWithValue(storyRepo),
          homeChaptersProvider.overrideWith((ref) => Stream.value([chapter1])),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: AdventureMapTabWidget()),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);

    // Settings icon must fit inside 360x640 without clipping or overflow
    final settingsFinder = find.byIcon(Icons.settings);
    expect(settingsFinder, findsOneWidget);
    final settingsRect = tester.getRect(settingsFinder);
    expect(settingsRect.top, greaterThanOrEqualTo(0));
    expect(settingsRect.right, lessThanOrEqualTo(360.0));

    // Act 1 ("Prvé kroky") & its direct start button must be visible above the fold
    final firstStepsFinder = find.text('Prvé kroky');
    expect(firstStepsFinder, findsOneWidget);
    expect(tester.getRect(firstStepsFinder).bottom, lessThanOrEqualTo(640.0));

    final startButtonFinder = find.byKey(const Key('act_start_act_01_first_footsteps'));
    expect(startButtonFinder, findsOneWidget);
    expect(tester.getRect(startButtonFinder).bottom, lessThanOrEqualTo(640.0));

    // Tap Settings -> open AboutScreen -> verify no overflow on 360x640
    await tester.tap(settingsFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AboutScreen), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Pop AboutScreen and launch First Steps directly via the Act 1 Start button
    await tester.tap(find.byTooltip('Back').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(startButtonFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(GameLessonScreen), findsOneWidget);
  });

  test('20-word chapter nodeIndex: 0 queues at most 3 GameType.matchPairs rounds', () async {
    await db.into(db.chapters).insert(
      const ChaptersCompanion(
        id: Value(20),
        name: Value('Chapter 20'),
        orderIndex: Value(20),
      ),
    );

    for (int i = 1; i <= 20; i++) {
      await db.into(db.words).insert(
        WordsCompanion.insert(
          id: Value(100 + i),
          chapterId: 20,
          th: 'คำ$i',
          cz: 'Slovo $i',
          sk: 'Slovo $i',
          czph: 'kham $i',
          skph: 'kham $i',
        ),
      );
    }

    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
      ],
    );
    addTearDown(container.dispose);

    await container.read(gameLessonProvider.notifier).initialize(20, 0);
    final state = container.read(gameLessonProvider).value!;
    final matchPairsQuestions =
        state.queue.where((q) => q.type == GameType.matchPairs).toList();
    expect(matchPairsQuestions.length, lessThanOrEqualTo(3));
    expect(matchPairsQuestions.length, equals(3));
  });

  testWidgets(
      'GameLessonScreen(chapterId: 1, nodeIndex: 0) under AppTheme.darkTheme at 360x640 advances from MatchPairsGame to StoryEncounterGame/MultiTurnDialogueRunner with zero exceptions and falls back for subsequent story steps',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final storyRepo = StoryContentRepository();
    final jsonString = File('assets/story_curriculum.json').readAsStringSync();
    await storyRepo.load(jsonString: jsonString);
    final storyService = StoryService(db, storyRepo);

    await db.into(db.chapters).insert(
      const ChaptersCompanion(
        id: Value(1),
        name: Value('Pozdravy'),
        orderIndex: Value(1),
      ),
    );

    const testWords = [
      Word(
        id: 1,
        chapterId: 1,
        th: 'สวัสดี',
        cz: 'Ahoj',
        sk: 'Ahoj',
        czph: 'sawatdii',
        skph: 'sawatdii',
        en: 'Hello',
      ),
      Word(
        id: 2,
        chapterId: 1,
        th: 'ยินดีต้อนรับสู่เมืองไทย',
        cz: 'Vítejte v Thajsku',
        sk: 'Vitajte v Thajsku',
        czph: 'yindii',
        skph: 'yindii',
        en: 'Welcome to Thailand',
      ),
      Word(
        id: 3,
        chapterId: 1,
        th: 'ขอบคุณ',
        cz: 'Děkuji',
        sk: 'Ďakujem',
        czph: 'khopkhun',
        skph: 'khopkhun',
        en: 'Thank you',
      ),
      Word(
        id: 4,
        chapterId: 1,
        th: 'สบายดีไหม',
        cz: 'Jak se máš',
        sk: 'Ako sa máš',
        czph: 'sabaaidii mai',
        skph: 'sabaaidii mai',
        en: 'How are you',
      ),
      Word(
        id: 5,
        chapterId: 1,
        th: 'ไม่เป็นไร',
        cz: 'Nevadí',
        sk: 'Nevadí',
        czph: 'mai pen rai',
        skph: 'mai pen rai',
        en: 'No problem',
      ),
      Word(
        id: 6,
        chapterId: 1,
        th: 'ลาก่อน',
        cz: 'Nashledanou',
        sk: 'Dovidenia',
        czph: 'laa kon',
        skph: 'laa kon',
        en: 'Goodbye',
      ),
      Word(
        id: 7,
        chapterId: 1,
        th: 'ใช่',
        cz: 'Ano',
        sk: 'Áno',
        czph: 'chai',
        skph: 'chai',
        en: 'Yes',
      ),
      Word(
        id: 8,
        chapterId: 1,
        th: 'ไม่ใช่',
        cz: 'Ne',
        sk: 'Nie',
        czph: 'mai chai',
        skph: 'mai chai',
        en: 'No',
      ),
    ];

    for (final w in testWords) {
      await db.into(db.words).insert(
        WordsCompanion.insert(
          id: Value(w.id),
          chapterId: w.chapterId,
          th: w.th,
          cz: w.cz,
          sk: w.sk,
          czph: w.czph,
          skph: w.skph,
          en: Value(w.en),
        ),
      );
      await db.into(db.cardProgress).insert(
        CardProgressCompanion.insert(
          wordId: Value(w.id),
          lastRating: const Value(3),
          interval: 1,
          easeFactor: 2.5,
          repetitions: 1,
          nextReviewDate: DateTime.now(),
          lapseCount: const Value(0),
        ),
      );
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          storyContentRepositoryProvider.overrideWithValue(storyRepo),
          storyServiceProvider.overrideWithValue(storyService),
          languageProvider.overrideWith(() => _TestLanguageNotifier('sk')),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const GameLessonScreen(chapterId: 1, nodeIndex: 0),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);

    expect(find.byType(MatchPairsGame), findsOneWidget);

    for (final w in testWords) {
      final thaiFinder = find.text(w.th);
      final skFinder = find.text(w.sk);
      if (thaiFinder.evaluate().isNotEmpty && skFinder.evaluate().isNotEmpty) {
        await tester.tap(thaiFinder);
        await tester.pump(const Duration(milliseconds: 50));
        await tester.tap(skFinder);
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await tester.pump(const Duration(milliseconds: 800));
    expect(tester.takeException(), isNull);

    final lessonContinueBtn =
        find.widgetWithText(ElevatedButton, AppTexts.continueButton('sk'));
    expect(lessonContinueBtn, findsOneWidget);
    await tester.tap(lessonContinueBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);

    expect(find.byType(MultiTurnDialogueRunner), findsOneWidget);
    expect(find.text('สวัสดีครับ'), findsOneWidget);
    final runnerContinue =
        find.widgetWithText(ElevatedButton, AppTexts.continueButton('sk'));
    expect(runnerContinue, findsOneWidget);

    await tester.tap(runnerContinue);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(find.text('สวัสดีค่ะ ยินดีต้อนรับสู่เมืองไทยค่ะ'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, AppTexts.continueButton('sk')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('ขอบคุณครับ'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);

    final resolvedContinueFinder =
        find.widgetWithText(ElevatedButton, AppTexts.continueButton('sk'));
    await tester.ensureVisible(resolvedContinueFinder);
    await tester.tap(resolvedContinueFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);

    final lessonBannerContinue =
        find.widgetWithText(ElevatedButton, AppTexts.continueButton('sk')).last;
    await tester.ensureVisible(lessonBannerContinue);
    await tester.tap(lessonBannerContinue);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);

    expect(find.byType(MultiTurnDialogueRunner), findsNothing);
    expect(find.text('สวัสดีครับ'), findsNothing);
    expect(find.text('ยินดีต้อนรับสู่เมืองไทย'), findsOneWidget);
  });

  testWidgets(
      'MemoryEchoSheet renders rating buttons cleanly under AppTheme.darkTheme at 360x640',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const testWord = Word(
      id: 1,
      chapterId: 1,
      th: 'สวัสดี',
      cz: 'Ahoj',
      sk: 'Ahoj',
      czph: 'sawatdii',
      skph: 'sawatdii',
      en: 'Hello',
    );

    final progress = CardProgressData(
      wordId: 1,
      easeFactor: 2.5,
      interval: 1,
      repetitions: 1,
      nextReviewDate: DateTime.now(),
      isHidden: false,
      isSynced: true,
      lapseCount: 0,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          languageProvider.overrideWith(() => _TestLanguageNotifier('sk')),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: MemoryEchoSheet(
              word: testWord,
              progress: progress,
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final revealBtn = find.text('Odhaliť význam');
    expect(revealBtn, findsOneWidget);
    await tester.tap(revealBtn);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    for (final label in ['Znovu', 'Ťažké', 'Dobre', 'Ľahké']) {
      final btnFinder = find.widgetWithText(ElevatedButton, label);
      expect(btnFinder, findsOneWidget);
      final rect = tester.getRect(btnFinder);
      expect(rect.left, greaterThanOrEqualTo(0.0));
      expect(rect.right, lessThanOrEqualTo(360.0));
      expect(rect.bottom, lessThanOrEqualTo(640.0));
    }
  });

  testWidgets(
      'SyllableLegoGame loads w_1_9 (ยินดีที่ได้รู้จัก) at 360x640, stacks tone->vowel->initial on ที่, and completes all 6 syllables',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final file = File('assets/chapters/chapter_01.json');
    final chapterJson =
        jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final wordsList = chapterJson['words'] as List<dynamic>;
    final rawWord =
        wordsList.firstWhere((w) => w['id'] == 'w_1_9') as Map<String, dynamic>;

    final word = Word(
      id: 1009,
      chapterId: 1,
      th: rawWord['th'] as String,
      cz: rawWord['cz'] as String,
      sk: rawWord['sk'] as String,
      czph: rawWord['czph'] as String,
      skph: (rawWord['skph'] ?? rawWord['czph']) as String,
      en: rawWord['en'] as String? ?? '',
      syllablesJson: jsonEncode(rawWord['syllables']),
    );

    bool? answered;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          languageProvider.overrideWith(() => _TestLanguageNotifier('sk')),
          ttsServiceProvider.overrideWithValue(_FailingTtsService()),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SyllableLegoGame(
              word: word,
              onAnswer: (val) {
                answered = val;
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> placePiece(String char) async {
      final finder = find.byKey(Key('piece_$char'));
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pump();
    }

    Future<void> submitAndAnimate(bool hasTone) async {
      final checkBtn = find.text('Skontrolovať');
      await tester.ensureVisible(checkBtn);
      await tester.tap(checkBtn);
      await tester.pump();

      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump(const Duration(milliseconds: 700));
      if (hasTone) {
        await tester.pump(const Duration(milliseconds: 700));
      }
      await tester.pump(const Duration(milliseconds: 900));
      await tester.pumpAndSettle();
    }

    // Syllable 1: ยิน
    expect(find.text('Slabika 1/6'), findsOneWidget);
    expect(find.byKey(const Key('slot_initial')), findsOneWidget);
    expect(find.byKey(const Key('slot_vowel')), findsOneWidget);
    expect(find.byKey(const Key('slot_final')), findsOneWidget);
    expect(find.byKey(const Key('slot_tone')), findsNothing);

    await placePiece('ย');
    await placePiece('ิ');
    await placePiece('น');
    await submitAndAnimate(false);
    expect(answered, isNull);

    // Syllable 2: ดี
    expect(find.text('Slabika 2/6'), findsOneWidget);
    expect(find.byKey(const Key('slot_initial')), findsOneWidget);
    expect(find.byKey(const Key('slot_vowel')), findsOneWidget);
    expect(find.byKey(const Key('slot_final')), findsNothing);
    expect(find.byKey(const Key('slot_tone')), findsNothing);

    await placePiece('ด');
    await placePiece('ี');
    await submitAndAnimate(false);
    expect(answered, isNull);

    // Syllable 3: ที่
    expect(find.text('Slabika 3/6'), findsOneWidget);
    expect(find.byKey(const Key('slot_initial')), findsOneWidget);
    expect(find.byKey(const Key('slot_vowel')), findsOneWidget);
    expect(find.byKey(const Key('slot_tone')), findsOneWidget);
    expect(find.byKey(const Key('slot_final')), findsNothing);

    final toneRect = tester.getRect(find.byKey(const Key('slot_tone')));
    final vowelRect = tester.getRect(find.byKey(const Key('slot_vowel')));
    final initialRect = tester.getRect(find.byKey(const Key('slot_initial')));
    expect(toneRect.top, lessThan(vowelRect.top));
    expect(vowelRect.top, lessThan(initialRect.top));

    await placePiece('ท');
    await placePiece('ี');
    await placePiece('่');
    await submitAndAnimate(true);
    expect(answered, isNull);

    // Syllable 4: ได้
    expect(find.text('Slabika 4/6'), findsOneWidget);
    expect(find.byKey(const Key('slot_initial')), findsOneWidget);
    expect(find.byKey(const Key('slot_vowel')), findsOneWidget);
    expect(find.byKey(const Key('slot_tone')), findsOneWidget);
    expect(find.byKey(const Key('slot_final')), findsNothing);

    await placePiece('ด');
    await placePiece('ไ');
    await placePiece('้');
    await submitAndAnimate(true);
    expect(answered, isNull);

    // Syllable 5: รู้
    expect(find.text('Slabika 5/6'), findsOneWidget);
    expect(find.byKey(const Key('slot_initial')), findsOneWidget);
    expect(find.byKey(const Key('slot_vowel')), findsOneWidget);
    expect(find.byKey(const Key('slot_tone')), findsOneWidget);
    expect(find.byKey(const Key('slot_final')), findsNothing);

    await placePiece('ร');
    await placePiece('ู');
    await placePiece('้');
    await submitAndAnimate(true);
    expect(answered, isNull);

    // Syllable 6: จัก
    expect(find.text('Slabika 6/6'), findsOneWidget);
    expect(find.byKey(const Key('slot_initial')), findsOneWidget);
    expect(find.byKey(const Key('slot_vowel')), findsOneWidget);
    expect(find.byKey(const Key('slot_final')), findsOneWidget);
    expect(find.byKey(const Key('slot_tone')), findsNothing);

    await placePiece('จ');
    await placePiece('ั');
    await placePiece('ก');
    await submitAndAnimate(false);

    expect(answered, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Toggling writing_games_switch in AboutScreen updates GameLessonViewModel node 2 tracing generation',
      (tester) async {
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

    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
      ],
    );
    addTearDown(container.dispose);

    // Initial state: writingGamesEnabled is true, so nodeIndex: 2 generates GameType.tracing
    await container.read(gameLessonProvider.notifier).initialize(1, 2);
    var lessonState = container.read(gameLessonProvider).value!;
    expect(
      lessonState.queue.where((q) => q.type == GameType.tracing).isNotEmpty,
      isTrue,
    );

    // Pump AboutScreen with UncontrolledProviderScope
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: AboutScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final switchFinder = find.byKey(const ValueKey('writing_games_switch'));
    await tester.ensureVisible(switchFinder);
    expect(switchFinder, findsOneWidget);

    // Toggle writing games switch off
    await tester.tap(switchFinder);
    await tester.pumpAndSettle();

    expect(
      container.read(appSettingsStateProvider).value?.writingGamesEnabled,
      isFalse,
    );

    // Re-initialize node 2 and verify zero GameType.tracing
    await container.read(gameLessonProvider.notifier).initialize(1, 2);
    lessonState = container.read(gameLessonProvider).value!;
    expect(
      lessonState.queue.where((q) => q.type == GameType.tracing),
      isEmpty,
    );

    // Toggle back on
    await tester.tap(switchFinder);
    await tester.pumpAndSettle();
    expect(
      container.read(appSettingsStateProvider).value?.writingGamesEnabled,
      isTrue,
    );

    await container.read(gameLessonProvider.notifier).initialize(1, 2);
    lessonState = container.read(gameLessonProvider).value!;
    expect(
      lessonState.queue.where((q) => q.type == GameType.tracing).isNotEmpty,
      isTrue,
    );
  });

  testWidgets(
      'WordExtension.parsedSyllables normalizes w_1_2, w_13_4, w_13_7 and solves w_1_2 in SyllableLegoGame',
      (tester) async {
    final ch1Json = jsonDecode(
            File('assets/chapters/chapter_01.json').readAsStringSync())
        as Map<String, dynamic>;
    final wordsCh1 = ch1Json['words'] as List<dynamic>;
    final rawW1_2 =
        wordsCh1.firstWhere((w) => w['id'] == 'w_1_2') as Map<String, dynamic>;

    final word1_2 = Word(
      id: 1002,
      chapterId: 1,
      th: rawW1_2['th'] as String,
      cz: rawW1_2['cz'] as String,
      sk: rawW1_2['sk'] as String,
      czph: rawW1_2['czph'] as String,
      skph: (rawW1_2['skph'] ?? rawW1_2['czph']) as String,
      en: rawW1_2['en'] as String? ?? '',
      syllablesJson: jsonEncode(rawW1_2['syllables']),
    );

    // w_1_2 merges ค่ and ะ into a single syllable ค่ะ
    final syllables1_2 = word1_2.parsedSyllables;
    expect(syllables1_2.length, equals(1));
    expect(syllables1_2.first.rawSyllable, equals('ค่ะ'));
    expect(syllables1_2.first.initialConsonantChar, equals('ค'));
    expect(syllables1_2.first.vowelPatternChar, equals('ะ'));
    expect(syllables1_2.first.toneMark, equals('่'));

    final ch13Json = jsonDecode(
            File('assets/chapters/chapter_13.json').readAsStringSync())
        as Map<String, dynamic>;
    final wordsCh13 = ch13Json['words'] as List<dynamic>;

    // w_13_4 drops /
    final rawW13_4 =
        wordsCh13.firstWhere((w) => w['id'] == 'w_13_4') as Map<String, dynamic>;
    final word13_4 = Word(
      id: 1304,
      chapterId: 13,
      th: rawW13_4['th'] as String,
      cz: rawW13_4['cz'] as String,
      sk: rawW13_4['sk'] as String,
      czph: rawW13_4['czph'] as String,
      skph: (rawW13_4['skph'] ?? rawW13_4['czph']) as String,
      en: rawW13_4['en'] as String? ?? '',
      syllablesJson: jsonEncode(rawW13_4['syllables']),
    );
    final syllables13_4 = word13_4.parsedSyllables;
    expect(syllables13_4.length, equals(2));
    expect(syllables13_4.map((s) => s.rawSyllable).toList(),
        equals(['ชอบ', 'รัก']));

    // w_13_7 drops ( and )
    final rawW13_7 =
        wordsCh13.firstWhere((w) => w['id'] == 'w_13_7') as Map<String, dynamic>;
    final word13_7 = Word(
      id: 1307,
      chapterId: 13,
      th: rawW13_7['th'] as String,
      cz: rawW13_7['cz'] as String,
      sk: rawW13_7['sk'] as String,
      czph: rawW13_7['czph'] as String,
      skph: (rawW13_7['skph'] ?? rawW13_7['czph']) as String,
      en: rawW13_7['en'] as String? ?? '',
      syllablesJson: jsonEncode(rawW13_7['syllables']),
    );
    final syllables13_7 = word13_7.parsedSyllables;
    expect(syllables13_7.length, equals(2));
    expect(syllables13_7.map((s) => s.rawSyllable).toList(),
        equals(['ทํา', 'งาน']));

    // Solve w_1_2 in SyllableLegoGame
    bool? answered;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          languageProvider.overrideWith(() => _TestLanguageNotifier('sk')),
          ttsServiceProvider.overrideWithValue(_FailingTtsService()),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SyllableLegoGame(
              word: word1_2,
              onAnswer: (val) {
                answered = val;
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('slot_initial')), findsOneWidget);
    expect(find.byKey(const Key('slot_vowel')), findsOneWidget);
    expect(find.byKey(const Key('slot_tone')), findsOneWidget);
    expect(find.byKey(const Key('slot_final')), findsNothing);

    await tester.tap(find.byKey(const Key('piece_ค')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('piece_ะ')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('piece_่')));
    await tester.pump();

    final checkBtn = find.text('Skontrolovať');
    await tester.ensureVisible(checkBtn);
    await tester.tap(checkBtn);
    await tester.pump();

    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    expect(answered, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'CharacterTracingWidget with ชอบ / รัก traces only the 6 Thai characters (ชอบรัก)',
      (tester) async {
    const word = Word(
      id: 1304,
      chapterId: 13,
      th: 'ชอบ / รัก',
      cz: 'mít rád, líbit se',
      sk: 'mať rád, páčiť sa',
      czph: 'čób, rak',
      skph: 'čób, rak',
      en: 'like, like',
    );

    bool? tracingAnswered;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          languageProvider.overrideWith(() => _TestLanguageNotifier('sk')),
          ttsServiceProvider.overrideWithValue(_FailingTtsService()),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: CharacterTracingWidget(
                word: word,
                onAnswer: (val) => tracingAnswered = val,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.drawWordCharPrompt('sk', 'ชอบ / รัก')),
        findsOneWidget);

    const expectedChars = ['ช', 'อ', 'บ', 'ร', 'ั', 'ก'];

    for (final char in expectedChars) {
      final canvasFinder = find.byKey(const Key('tracing_canvas'));
      final canvasRect = tester.getRect(canvasFinder);
      final start =
          CharacterTracingWidget.calculateStartPoint(char, canvasRect.size);

      final gesture = await tester.startGesture(canvasRect.topLeft + start);
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.moveBy(const Offset(5, -15));
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.moveBy(const Offset(10, -20));
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.moveBy(const Offset(15, -15));
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.moveBy(const Offset(15, 10));
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.moveBy(const Offset(10, 25));
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 200));

      final checkBtn = find.text(AppTexts.checkButton('sk'));
      await tester.ensureVisible(checkBtn);
      await tester.tap(checkBtn);
      await tester.pump(const Duration(milliseconds: 300));
    }

    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(tracingAnswered, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'SyllableLegoGame assembler and Prečítaj button speak wrong/partial syllable without submitting',
      (tester) async {
    // 1. SyllableLegoGame.assembleSyllableFromSlots cases
    expect(
      SyllableLegoGame.assembleSyllableFromSlots(
        initial: 'ก',
        vowel: 'ี',
        tone: '่',
        finalConsonant: '',
      ),
      equals('กี่'),
    );
    expect(
      SyllableLegoGame.assembleSyllableFromSlots(
        initial: 'ก',
        vowel: 'ไ',
        tone: '่',
        finalConsonant: '',
      ),
      equals('ไก่'),
    );
    expect(
      SyllableLegoGame.assembleSyllableFromSlots(
        initial: '',
        vowel: 'ี',
        tone: '่',
        finalConsonant: '',
      ),
      equals('อี่'),
    );
    expect(
      SyllableLegoGame.assembleSyllableFromSlots(
        initial: 'ก',
        vowel: 'เ-ีย',
        tone: '้',
        finalConsonant: 'น',
      ),
      equals('เกี้ยน'),
    );
    expect(
      SyllableLegoGame.assembleSyllableFromSlots(),
      equals(''),
    );

    // 2. In SyllableLegoGame at Size(360, 640)
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final recordingTts = _RecordingTtsService();
    bool? answered;

    const testWord = Word(
      id: 200,
      chapterId: 1,
      th: 'กา',
      cz: 'Vrána',
      sk: 'Vrana',
      czph: 'kaa',
      skph: 'kaa',
      en: 'Crow',
      syllablesJson:
          '[{"raw_syllable":"กา","initial_consonant":"ก (ko kai)","vowel_pattern":"า (sara aa)","final_consonant":"","tone_mark":"","transcribed_syllable":"kaa"}]',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          languageProvider.overrideWith(() => _TestLanguageNotifier('sk')),
          ttsServiceProvider.overrideWithValue(recordingTts),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SyllableLegoGame(
              word: testWord,
              onAnswer: (val) {
                answered = val;
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final readButtonFinder =
        find.byKey(const Key('read_current_syllable_button'));
    expect(readButtonFinder, findsOneWidget);
    expect(find.text('Prečítaj'), findsOneWidget);

    // Disabled when empty
    var readBtn = tester.widget<OutlinedButton>(readButtonFinder);
    expect(readBtn.onPressed, isNull);

    // Partial combination: place initial 'ก'
    await tester.tap(find.byKey(const Key('piece_ก')));
    await tester.pumpAndSettle();

    // Becomes enabled
    readBtn = tester.widget<OutlinedButton>(readButtonFinder);
    expect(readBtn.onPressed, isNotNull);

    // Tapping "Prečítaj" calls TtsService.speak with partial syllable without submitting or calling onAnswer
    await tester.tap(find.text('Prečítaj'));
    await tester.pump();
    expect(recordingTts.spoken, equals(['ก']));
    expect(answered, isNull);

    // Place wrong combination: place piece 'ด' into empty vowel slot
    await tester.tap(find.byKey(const Key('piece_ด')));
    await tester.pumpAndSettle();

    readBtn = tester.widget<OutlinedButton>(readButtonFinder);
    expect(readBtn.onPressed, isNotNull);

    // Tapping "Prečítaj" calls TtsService.speak with exact wrong syllable without submitting or calling onAnswer
    await tester.tap(find.text('Prečítaj'));
    await tester.pump();
    expect(recordingTts.spoken.last, equals('กด'));
    expect(answered, isNull);
    expect(tester.takeException(), isNull);
  });
}
