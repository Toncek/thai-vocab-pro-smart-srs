import 'dart:io';
import 'dart:math' as math;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/chapter_with_stats.dart';
import 'package:thajcina/data/repositories/story_content_repository.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/language_provider.dart';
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
}
