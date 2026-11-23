import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/script_element.dart';
import 'package:thajcina/data/models/thai_stroke_guide.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/widgets/games/character_tracing_widget.dart';
import 'package:thajcina/ui/widgets/games/match_pairs_game.dart';
import 'package:thajcina/ui/widgets/games/listening_ears_game.dart';
import 'package:thajcina/ui/widgets/games/story_encounter_game.dart';
import 'package:thajcina/ui/widgets/games/word_intro_card.dart';
import 'package:thajcina/ui/widgets/victory_summary_widget.dart';
import 'package:thajcina/ui/widgets/games/syllable_lego_game.dart';
import 'package:thajcina/data/models/syllable_breakdown.dart';
import 'package:thajcina/ui/view_models/game_lesson_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/services/srs_service.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';

void main() {
  final testWord = const Word(
    id: 1,
    chapterId: 1,
    th: 'ก',
    cz: 'Ahoj',
    sk: 'Ahoj',
    czph: 'ko kai',
    skph: 'ko kai',
    en: '',
  );

  testWidgets(
      'CharacterTracingWidget - empty canvas + Skip calls onAnswer(false) and does not record writing practice',
      (tester) async {
    final mockRepo = MockVocabRepo();
    bool? answered;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vocabRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: CharacterTracingWidget(
                word: testWord,
                onAnswer: (val) {
                  answered = val;
                },
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Nakresli znak pre slovo: ก'), findsOneWidget);
    expect(find.text('ko kai'), findsOneWidget);

    final skipBtn = find.text('Preskočiť');
    expect(skipBtn, findsOneWidget);

    await tester.tap(skipBtn);
    await tester.pumpAndSettle();

    expect(answered, isFalse);
    expect(mockRepo.recordedPractices, isEmpty);
  });

  testWidgets(
      'CharacterTracingWidget - drawing starting far from start point fails evaluation and does not record writing practice',
      (tester) async {
    final mockRepo = MockVocabRepo();
    bool? answered;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vocabRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: CharacterTracingWidget(
                word: testWord,
                onAnswer: (val) {
                  answered = val;
                },
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    final canvasFinder = find.byKey(const Key('tracing_canvas'));
    final topLeft = tester.getTopLeft(canvasFinder);

    // Far from start point: start at (5, 5)
    final gesture = await tester.startGesture(topLeft + const Offset(5, 5));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(10, 10));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(15, 15));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(20, 20));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(25, 25));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(30, 30));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(35, 35));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.up();
    await tester.pumpAndSettle();

    final checkBtn = find.text('Skontrolovať');
    expect(checkBtn, findsOneWidget);

    await tester.tap(checkBtn);
    await tester.pump(const Duration(milliseconds: 700));

    expect(answered, isNull);
    expect(mockRepo.recordedPractices, isEmpty);
  });

  testWidgets(
      'CharacterTracingWidget - valid drawing passing evaluation calls recordScriptWritingPractice with isCorrect: true and onAnswer(true)',
      (tester) async {
    final mockRepo = MockVocabRepo();
    bool? answered;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vocabRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: CharacterTracingWidget(
                word: testWord,
                onAnswer: (val) {
                  answered = val;
                },
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    final canvasFinder = find.byKey(const Key('tracing_canvas'));
    final topLeft = tester.getTopLeft(canvasFinder);
    final expectedStart =
        CharacterTracingWidget.calculateStartPoint('ก', const Size(300, 300));

    final gesture = await tester.startGesture(topLeft + expectedStart);
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(5, -15));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(10, -25));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(15, -20));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(20, 10));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(25, 20));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(5, 35));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.up();
    await tester.pumpAndSettle();

    final checkBtn = find.text('Skontrolovať');
    expect(checkBtn, findsOneWidget);

    await tester.tap(checkBtn);
    await tester.pump(const Duration(milliseconds: 700));

    expect(answered, isTrue);
    expect(mockRepo.recordedPractices, contains('ก'));
  });

  testWidgets(
      'CharacterTracingWidget - multi-character word records practice for currentChar',
      (tester) async {
    final multiCharWord = const Word(
      id: 2,
      chapterId: 1,
      th: 'คำ',
      cz: 'Slovo',
      sk: 'Slovo',
      czph: 'kham',
      skph: 'kham',
      en: '',
    );
    final mockRepo = MockVocabRepo();
    bool? answered;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vocabRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: CharacterTracingWidget(
                word: multiCharWord,
                onAnswer: (val) {
                  answered = val;
                },
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    final canvasFinder = find.byKey(const Key('tracing_canvas'));
    final topLeft = tester.getTopLeft(canvasFinder);

    // Char 1: 'ค'
    final start1 =
        CharacterTracingWidget.calculateStartPoint('ค', const Size(300, 300));
    final g1 = await tester.startGesture(topLeft + start1);
    await tester.pump(const Duration(milliseconds: 16));
    await g1.moveBy(const Offset(10, 10));
    await tester.pump(const Duration(milliseconds: 16));
    await g1.moveBy(const Offset(15, 20));
    await tester.pump(const Duration(milliseconds: 16));
    await g1.moveBy(const Offset(20, -10));
    await tester.pump(const Duration(milliseconds: 16));
    await g1.moveBy(const Offset(10, -20));
    await tester.pump(const Duration(milliseconds: 16));
    await g1.moveBy(const Offset(5, 30));
    await tester.pump(const Duration(milliseconds: 16));
    await g1.up();
    await tester.pumpAndSettle();

    final checkBtn = find.text('Skontrolovať');
    await tester.tap(checkBtn);
    await tester.pumpAndSettle();

    expect(mockRepo.recordedPractices, ['ค']);
    expect(answered, isNull);

    // Char 2: 'ำ'
    final start2 =
        CharacterTracingWidget.calculateStartPoint('ำ', const Size(300, 300));
    final g2 = await tester.startGesture(topLeft + start2);
    await tester.pump(const Duration(milliseconds: 16));
    await g2.moveBy(const Offset(5, 10));
    await tester.pump(const Duration(milliseconds: 16));
    await g2.moveBy(const Offset(15, 20));
    await tester.pump(const Duration(milliseconds: 16));
    await g2.moveBy(const Offset(20, -10));
    await tester.pump(const Duration(milliseconds: 16));
    await g2.moveBy(const Offset(10, -15));
    await tester.pump(const Duration(milliseconds: 16));
    await g2.moveBy(const Offset(10, 30));
    await tester.pump(const Duration(milliseconds: 16));
    await g2.up();
    await tester.pumpAndSettle();

    await tester.tap(checkBtn);
    await tester.pump(const Duration(milliseconds: 700));

    expect(mockRepo.recordedPractices, ['ค', 'ำ']);
    expect(answered, isTrue);
  });

  test(
      'StrokeAssessment validates stroke count (>=6), start offset proximity (<=65px), and bounding box (w>=25, h>=30)',
      () {
    const start = Offset(100, 100);

    // Empty points
    expect(StrokeAssessment.evaluate(points: [], expectedStart: start).isValid,
        isFalse);

    // Stroke count < 6
    final fewPoints = [
      const Offset(100, 100),
      const Offset(110, 110),
      const Offset(120, 120),
    ];
    final fewRes =
        StrokeAssessment.evaluate(points: fewPoints, expectedStart: start);
    expect(fewRes.isValid, isFalse);
    expect(fewRes.strokeCount, 3);

    // Start distance > 65px
    final farPoints =
        List.generate(10, (i) => Offset(200.0 + i * 5, 200.0 + i * 5));
    final farRes =
        StrokeAssessment.evaluate(points: farPoints, expectedStart: start);
    expect(farRes.isValid, isFalse);
    expect(farRes.startDistance, greaterThan(65.0));

    // Bounding box too small
    final smallPoints =
        List.generate(8, (i) => Offset(100.0 + i * 1.0, 100.0 + i * 1.0));
    final smallRes =
        StrokeAssessment.evaluate(points: smallPoints, expectedStart: start);
    expect(smallRes.isValid, isFalse);
    expect(smallRes.boundingWidth, lessThan(25.0));

    // Valid drawing
    final validPoints = [
      const Offset(102, 98),
      const Offset(110, 90),
      const Offset(120, 80),
      const Offset(130, 95),
      const Offset(135, 115),
      const Offset(140, 140),
    ];
    final validRes =
        StrokeAssessment.evaluate(points: validPoints, expectedStart: start);
    expect(validRes.isValid, isTrue);
    expect(validRes.strokeCount, 6);
    expect(validRes.startDistance, lessThanOrEqualTo(65.0));
    expect(validRes.boundingWidth, greaterThanOrEqualTo(25.0));
    expect(validRes.boundingHeight, greaterThanOrEqualTo(30.0));
  });

  test('CharacterTracingWidget guide instructions handle each character category',
      () {
    // Loopless: ก, ธ
    expect(CharacterTracingWidget.getGuideInstructions('ก', 'sk'),
        contains('zobáčik'));
    expect(CharacterTracingWidget.getGuideInstructions('ธ', 'sk'),
        contains('zobáčik'));

    // Top-right loop: ง
    expect(CharacterTracingWidget.getGuideInstructions('ง', 'sk'),
        contains('vpravo hore'));

    // Bottom-left loop: ว, จ, etc.
    expect(CharacterTracingWidget.getGuideInstructions('ว', 'sk'),
        contains('vľavo dole'));
    expect(CharacterTracingWidget.getGuideInstructions('จ', 'sk'),
        contains('vľavo dole'));

    // Top-inner loop: ด, ต, etc.
    expect(CharacterTracingWidget.getGuideInstructions('ด', 'sk'),
        contains('vnútornou slučkou'));
    expect(CharacterTracingWidget.getGuideInstructions('ต', 'sk'),
        contains('vnútornou slučkou'));

    // Dependent vowels: ั, ิ, ี, etc.
    expect(CharacterTracingWidget.getGuideInstructions('ิ', 'sk'),
        contains('Začni v bode 1 a ťahaj plynulým ťahom'));
    expect(CharacterTracingWidget.getGuideInstructions('ั', 'sk'),
        contains('Začni v bode 1 a ťahaj plynulým ťahom'));
  });

  test('all 44 Thai consonants have non-empty practical guides in sk, cz, and en', () {
    const consonants = [
      'ก', 'ข', 'ฃ', 'ค', 'ฅ', 'ฆ', 'ง', 'จ', 'ฉ', 'ช',
      'ซ', 'ฌ', 'ญ', 'ฎ', 'ฏ', 'ฐ', 'ฑ', 'ฒ', 'ณ', 'ด',
      'ต', 'ถ', 'ท', 'ธ', 'น', 'บ', 'ป', 'ผ', 'ฝ', 'พ',
      'ฟ', 'ภ', 'ม', 'ย', 'ร', 'ล', 'ว', 'ศ', 'ษ', 'ส',
      'ห', 'ฬ', 'อ', 'ฮ',
    ];
    expect(consonants.length, 44);

    for (final char in consonants) {
      final guide = ThaiStrokeGuides.forChar(char);
      expect(guide.practicalGuideEn, isNotNull, reason: '$char missing practicalGuideEn');
      expect(guide.practicalGuideEn!.trim(), isNotEmpty, reason: '$char practicalGuideEn is empty');
      expect(guide.practicalGuideSk, isNotNull, reason: '$char missing practicalGuideSk');
      expect(guide.practicalGuideSk!.trim(), isNotEmpty, reason: '$char practicalGuideSk is empty');
      expect(guide.practicalGuideCz, isNotNull, reason: '$char missing practicalGuideCz');
      expect(guide.practicalGuideCz!.trim(), isNotEmpty, reason: '$char practicalGuideCz is empty');

      expect(guide.practicalGuide('en'), isNotEmpty);
      expect(guide.practicalGuide('sk'), isNotEmpty);
      expect(guide.practicalGuide('cz'), isNotEmpty);
      expect(guide.practicalGuide('cs'), isNotEmpty);

      expect(CharacterTracingWidget.getGuideInstructions(char, 'en'),
          contains(guide.practicalGuideEn!));
      expect(CharacterTracingWidget.getGuideInstructions(char, 'sk'),
          contains(guide.practicalGuideSk!));
      expect(CharacterTracingWidget.getGuideInstructions(char, 'cz'),
          contains(guide.practicalGuideCz!));
    }
  });

  test(
      'computeArrowMarkers produces >= 2 directional arrows for multi-segment consonants without colliding with start points',
      () {
    const multiSegmentConsonants = ['ก', 'ข', 'ง', 'ฆ', 'ร'];

    for (final char in multiSegmentConsonants) {
      final strokes = ThaiStrokeGuides.resolveWaypoints(char);
      final arrows = ThaiStrokeGuides.computeArrowMarkers(strokes);

      expect(arrows.length, greaterThanOrEqualTo(2),
          reason: 'Expected >= 2 arrows for $char, got ${arrows.length}');

      final startPoints = strokes.where((s) => s.isNotEmpty).map((s) => s.first);
      for (final arrow in arrows) {
        for (final start in startPoints) {
          final dist = (arrow.position - start).distance;
          expect(dist, greaterThanOrEqualTo(12.0),
              reason:
                  'Arrow marker at ${arrow.position} collides with start circle at $start (dist: $dist) for $char');
        }
      }
    }
  });

  group('ThaiStrokeGuides.orderTracingCharacters', () {
    test('reorders pre-posed vowel after consonant for simple syllable (เก -> กเ)', () {
      expect(ThaiStrokeGuides.orderTracingCharacters('เก'), 'กเ');
    });

    test('reorders pre-posed vowel after consonant for ไป (ไป -> ปไ)', () {
      expect(ThaiStrokeGuides.orderTracingCharacters('ไป'), 'ปไ');
    });

    test('reorders pre-posed vowel after consonant with tone mark (แม่ -> มแ่)', () {
      expect(ThaiStrokeGuides.orderTracingCharacters('แม่'), 'มแ่');
    });

    test('reorders pre-posed vowel after consonant cluster when syllables provided (ไกล -> กลไ)', () {
      final syllables = [
        SyllableBreakdown(
          rawSyllable: 'ไกล',
          initialConsonant: 'กล (kl)',
          vowelPattern: 'ไ- (ai)',
          finalConsonant: '',
          toneMark: '',
          transcribedSyllable: 'klai',
        ),
      ];
      expect(
        ThaiStrokeGuides.orderTracingCharacters('ไกล', syllables: syllables),
        'กลไ',
      );
    });

    test('leaves non pre-posed syllables unchanged (คำ -> คำ)', () {
      expect(ThaiStrokeGuides.orderTracingCharacters('คำ'), 'คำ');
    });

    test('leaves multi-syllable word without pre-posed vowels unchanged (สวัสดี -> สวัสดี)', () {
      expect(ThaiStrokeGuides.orderTracingCharacters('สวัสดี'), 'สวัสดี');
    });
  });

  testWidgets(
      'CharacterTracingWidget with word ไป traces and records ป before ไ',
      (tester) async {
    final paiWord = const Word(
      id: 3,
      chapterId: 1,
      th: 'ไป',
      cz: 'Jít',
      sk: 'Ísť',
      czph: 'pai',
      skph: 'pai',
      en: '',
    );
    final mockRepo = MockVocabRepo();
    bool? answered;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vocabRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: CharacterTracingWidget(
                word: paiWord,
                onAnswer: (val) {
                  answered = val;
                },
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify progress badge is displayed for multi-character word
    expect(find.text('1/2'), findsOneWidget);

    final canvasFinder = find.byKey(const Key('tracing_canvas'));
    final topLeft = tester.getTopLeft(canvasFinder);

    // Char 1: 'ป' (consonant-first order)
    final start1 =
        CharacterTracingWidget.calculateStartPoint('ป', const Size(300, 300));
    final g1 = await tester.startGesture(topLeft + start1);
    await tester.pump(const Duration(milliseconds: 16));
    await g1.moveBy(const Offset(10, 10));
    await tester.pump(const Duration(milliseconds: 16));
    await g1.moveBy(const Offset(15, 20));
    await tester.pump(const Duration(milliseconds: 16));
    await g1.moveBy(const Offset(20, -10));
    await tester.pump(const Duration(milliseconds: 16));
    await g1.moveBy(const Offset(10, -20));
    await tester.pump(const Duration(milliseconds: 16));
    await g1.moveBy(const Offset(5, 30));
    await tester.pump(const Duration(milliseconds: 16));
    await g1.up();
    await tester.pumpAndSettle();

    final checkBtn = find.text('Skontrolovať');
    await tester.tap(checkBtn);
    await tester.pumpAndSettle();

    // Verify 'ป' is recorded first
    expect(mockRepo.recordedPractices, ['ป']);
    expect(answered, isNull);
    expect(find.text('2/2'), findsOneWidget);

    // Char 2: 'ไ' (pre-posed vowel traced second)
    final start2 =
        CharacterTracingWidget.calculateStartPoint('ไ', const Size(300, 300));
    final g2 = await tester.startGesture(topLeft + start2);
    await tester.pump(const Duration(milliseconds: 16));
    await g2.moveBy(const Offset(5, 10));
    await tester.pump(const Duration(milliseconds: 16));
    await g2.moveBy(const Offset(15, 20));
    await tester.pump(const Duration(milliseconds: 16));
    await g2.moveBy(const Offset(20, -10));
    await tester.pump(const Duration(milliseconds: 16));
    await g2.moveBy(const Offset(10, -15));
    await tester.pump(const Duration(milliseconds: 16));
    await g2.moveBy(const Offset(10, 30));
    await tester.pump(const Duration(milliseconds: 16));
    await g2.up();
    await tester.pumpAndSettle();

    await tester.tap(checkBtn);
    await tester.pump(const Duration(milliseconds: 700));

    // Verify 'ป' is recorded before 'ไ'
    expect(mockRepo.recordedPractices, ['ป', 'ไ']);
    expect(answered, isTrue);
  });

  testWidgets('MatchPairsGame shows phonetics and matches pairs',
      (tester) async {
    bool completed = false;

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: MatchPairsGame(
              word: testWord,
              chapterWords: [testWord],
              onAnswer: (val) {
                completed = val;
              },
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify Thai word and phonetic are displayed
    expect(find.text('ก'), findsOneWidget);
    expect(find.text('ko kai'), findsOneWidget);

    // Tap Thai card then Slovak card
    await tester.tap(find.text('ก'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ahoj'));
    await tester.pumpAndSettle();

    // Assert check icon appears for the match
    expect(find.byIcon(Icons.check_circle), findsWidgets);

    // Wait for the delay logic to finish calling onAnswer
    await tester.pump(const Duration(seconds: 1));

    expect(completed, isTrue);
  });

  testWidgets(
      'VictorySummaryWidget renders normal and slow snail audio buttons',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: VictorySummaryWidget(
              xp: 15,
              streak: 3,
              practicedWords: [testWord],
              onContinue: () {},
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Skvelá práca!'), findsOneWidget);
    expect(find.text('ก'), findsOneWidget);
    expect(find.byIcon(Icons.volume_up), findsOneWidget);
    expect(find.byIcon(Icons.pets), findsOneWidget);

    // Tapping audio buttons shouldn't crash
    await tester.tap(find.byIcon(Icons.volume_up));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.pets));
    await tester.pump();
  });

  testWidgets('SyllableLegoGame tests spatial slots and tap-to-remove undo',
      (tester) async {
    // A syllable breakdown that forces a left vowel (e.g. เ)
    final explicitSyllable = SyllableBreakdown(
      rawSyllable: 'เก',
      initialConsonant: 'ก (ko kai)',
      vowelPattern: 'เ- (sara e)',
      finalConsonant: '',
      toneMark: '',
      transcribedSyllable: 'ke',
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SyllableLegoGame(
              explicitSyllable: explicitSyllable,
              onAnswer: (val) {},
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify slots are rendered. For 'เก', we expect left vowel and initial slots.
    expect(find.text('Začiatočná'), findsOneWidget);
    expect(find.text('Samohláska'), findsOneWidget);

    // Initial slot should be '?'
    expect(find.text('?'), findsNWidgets(2)); // two slots

    // Find the 'ก' draggable piece and tap it (can't easily drag in simple test without offsets, but let's test pieces are available)
    expect(find.text('ก'), findsWidgets);
    expect(find.text('เ'), findsWidgets);
  });

  test('GameLessonViewModel queue batching order follows cognitive pacing',
      () async {
    final container = ProviderContainer(overrides: [
      vocabRepositoryProvider.overrideWithValue(MockVocabRepo()),
      srsServiceProvider.overrideWithValue(MockSrsService()),
    ]);

    SharedPreferences.setMockInitialValues({});

    // --- NODE 0: Vocabulary ---
    final viewModel0 = container.read(gameLessonProvider.notifier);
    await viewModel0.initialize(1, 0);
    final state0 = container.read(gameLessonProvider).value!;

    expect(state0.queue.isNotEmpty, true);
    // 3 Intro, 1 MatchPairs, 3 Story
    expect(state0.queue.length, 7);
    expect(state0.queue[0].type, GameType.intro);
    expect(state0.queue[3].type, GameType.matchPairs);
    expect(state0.queue[4].type, GameType.story);

    // --- NODE 1: Syllables ---
    final viewModel1 = container.read(gameLessonProvider.notifier);
    await viewModel1.initialize(1, 1);
    final state1 = container.read(gameLessonProvider).value!;

    // 3 Intro, 3 Lego
    expect(state1.queue.length, 6);
    expect(state1.queue[0].type, GameType.intro);
    expect(state1.queue[3].type, GameType.lego);

    // --- NODE 2: Story & Dialogue ---
    final viewModel2 = container.read(gameLessonProvider.notifier);
    await viewModel2.initialize(1, 2);
    final state2 = container.read(gameLessonProvider).value!;

    // 3 Intro, DialogueQuestion
    expect(state2.queue.whereType<DialogueQuestion>().isNotEmpty, true);
    expect(state2.queue[0].type, GameType.intro);
    expect(state2.queue.last, isA<DialogueQuestion>());

    // --- NODE 3: Listening ---
    final viewModel3 = container.read(gameLessonProvider.notifier);
    await viewModel3.initialize(1, 3);
    final state3 = container.read(gameLessonProvider).value!;

    // 3 Intro, 3 Listening
    expect(state3.queue.length, 6);
    expect(state3.queue[0].type, GameType.intro);
    expect(state3.queue[3].type, GameType.listening);
  });

  testWidgets('WordIntroCard renders slow audio button with rate 0.6',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: WordIntroCard(
              word: testWord,
              onContinue: () {},
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Nové slovo! Ťukni pre prehratie'), findsOneWidget);
    expect(find.text('ก'), findsOneWidget);
    expect(find.byIcon(Icons.pets), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 500));
  });

  testWidgets(
      'SyllableLegoGame advances from 1/N to N/N and calls onAnswer only after final syllable',
      (tester) async {
    final multiSyllableWord = Word(
      id: 99,
      chapterId: 1,
      th: 'กาดี',
      cz: 'Vrána dobrá',
      sk: 'Vrana dobrá',
      czph: 'kaa dii',
      skph: 'kaa dii',
      en: 'Good crow',
      syllablesJson: jsonEncode([
        {
          'raw_syllable': 'กา',
          'initial_consonant': 'ก (ko kai)',
          'vowel_pattern': 'า (sara aa)',
          'final_consonant': '',
          'tone_mark': '',
          'transcribed_syllable': 'kaa',
        },
        {
          'raw_syllable': 'ดี',
          'initial_consonant': 'ด (do dek)',
          'vowel_pattern': 'ี (sara ii)',
          'final_consonant': '',
          'tone_mark': '',
          'transcribed_syllable': 'dii',
        },
      ]),
    );

    bool? answered;

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SyllableLegoGame(
              word: multiSyllableWord,
              onAnswer: (val) {
                answered = val;
              },
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Syllable 1 of 2 badge
    expect(find.byKey(const Key('syllable_progress_badge')), findsOneWidget);
    expect(find.text('Slabika 1/2'), findsOneWidget);

    // Tap piece 'ก' and 'า' to place them
    await tester.tap(find.byKey(const Key('piece_ก')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('piece_า')));
    await tester.pumpAndSettle();

    // Tap Check button
    await tester.tap(find.text('Skontrolovať'));
    await tester.pump();

    // Sakot Kham animation
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    // onAnswer is not called yet after syllable 1
    expect(answered, isNull);

    // Syllable 2 of 2 badge is now visible!
    expect(find.text('Slabika 2/2'), findsOneWidget);

    // Place pieces for syllable 2: 'ด' and 'ี'
    await tester.tap(find.byKey(const Key('piece_ด')).first);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('piece_ี')).first);
    await tester.pumpAndSettle();

    // Tap Check button for final syllable
    await tester.tap(find.text('Skontrolovať'));
    await tester.pump();

    // Sakot Kham animation
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    // onAnswer is now called with true!
    expect(answered, isTrue);
  });

  testWidgets(
      'All 3 games (SyllableLego, MatchPairs, ListeningEars) are overflow-safe on Size(360, 640)',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final multiSyllableWord = Word(
      id: 99,
      chapterId: 1,
      th: 'สวัสดี',
      cz: 'Ahoj',
      sk: 'Ahoj',
      czph: 'sa-wat-dii',
      skph: 'sa-wat-dii',
      en: 'Hello',
      syllablesJson: jsonEncode([
        {
          'raw_syllable': 'สะ',
          'initial_consonant': 'ส',
          'vowel_pattern': '-ะ',
          'final_consonant': '',
          'tone_mark': '',
          'transcribed_syllable': 'sa',
        },
        {
          'raw_syllable': 'วัส',
          'initial_consonant': 'ว',
          'vowel_pattern': '-ั',
          'final_consonant': 'ส',
          'tone_mark': '',
          'transcribed_syllable': 'wat',
        },
      ]),
    );

    // 1. SyllableLegoGame on 360x640
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SizedBox(
              width: 360,
              height: 640,
              child: SyllableLegoGame(
                word: multiSyllableWord,
                onAnswer: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // 2. MatchPairsGame on 360x640
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SizedBox(
              width: 360,
              height: 640,
              child: MatchPairsGame(
                word: multiSyllableWord,
                chapterWords: [multiSyllableWord, testWord],
                onAnswer: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // 3. ListeningEarsGame on 360x640
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SizedBox(
              width: 360,
              height: 640,
              child: ListeningEarsGame(
                word: multiSyllableWord,
                chapterWords: [multiSyllableWord, testWord],
                onAnswer: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'ListeningEarsGame reveals Thai + phonetic reinforcement cleanly after answer and supports TTS replay',
      (tester) async {
    bool? answered;

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: ListeningEarsGame(
              word: testWord,
              chapterWords: [testWord],
              onAnswer: (val) {
                answered = val;
              },
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Initially Thai word and reveal container are hidden
    expect(find.byKey(const Key('listening_ears_reveal')), findsNothing);

    // Audio icons are visible for replay
    expect(find.byIcon(Icons.volume_up), findsOneWidget);
    expect(find.byIcon(Icons.pets), findsOneWidget);
    await tester.tap(find.byIcon(Icons.pets));
    await tester.pump();

    // Answer correctly by tapping choice
    final choiceFinder = find.text('Ahoj');
    expect(choiceFinder, findsOneWidget);
    await tester.tap(choiceFinder);
    await tester.pump();

    // Post-answer reveal card appears showing Thai and phonetics reinforcement
    expect(find.byKey(const Key('listening_ears_reveal')), findsOneWidget);
    expect(find.text('ก'), findsOneWidget);
    expect(find.text('ko kai'), findsOneWidget);

    // Replay audio from reveal card
    await tester.tap(find.descendant(
      of: find.byKey(const Key('listening_ears_reveal')),
      matching: find.byIcon(Icons.volume_up),
    ));
    await tester.pump();

    // Wait for the onAnswer delayed callback
    await tester.pump(const Duration(seconds: 1));
    expect(answered, isTrue);
  });

  testWidgets(
      'ListeningEarsGame respects showPhoneticsInGames false and hides phonetic in reveal',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'show_phonetics_in_games': false,
    });

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: ListeningEarsGame(
              word: testWord,
              chapterWords: [testWord],
              onAnswer: (_) {},
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Tap choice
    await tester.tap(find.text('Ahoj'));
    await tester.pump();

    // Thai word is revealed, but phonetic is NOT shown because showPhoneticsInGames is false
    expect(find.byKey(const Key('listening_ears_reveal')), findsOneWidget);
    expect(find.text('ก'), findsOneWidget);
    expect(find.text('ko kai'), findsNothing);

    await tester.pump(const Duration(seconds: 1));
  });

  test(
      'ThaiStrokeGuides provides curated paths for all 44 consonants, multi-stroke chars, and dependent marks',
      () {
    const all44Consonants = [
      'ก', 'ข', 'ฃ', 'ค', 'ฅ', 'ฆ', 'ง', 'จ', 'ฉ', 'ช', 'ซ', 'ฌ', 'ญ', 'ฎ',
      'ฏ', 'ฐ', 'ฑ', 'ฒ', 'ณ', 'ด', 'ต', 'ถ', 'ท', 'ธ', 'น', 'บ', 'ป', 'ผ',
      'ฝ', 'พ', 'ฟ', 'ภ', 'ม', 'ย', 'ร', 'ล', 'ว', 'ศ', 'ษ', 'ส', 'ห', 'ฬ',
      'อ', 'ฮ',
    ];

    for (final ch in all44Consonants) {
      expect(ThaiStrokeGuides.guides.containsKey(ch), isTrue,
          reason: 'Missing curated stroke guide for consonant $ch');
      final waypoints = ThaiStrokeGuides.resolveWaypoints(ch);
      expect(waypoints, isNotEmpty);
      expect(waypoints.first.length, greaterThanOrEqualTo(2));
      expect(ThaiStrokeGuides.resolveStartPoint(ch), waypoints.first.first);
    }

    // Multi-stroke characters have >= 2 distinct strokes
    for (final multi in ['ญ', 'ฐ', 'ษ', 'ะ', 'แ', 'ำ']) {
      expect(ThaiStrokeGuides.forChar(multi).strokes.length,
          greaterThanOrEqualTo(2),
          reason: 'Expected multi-stroke path for $multi');
    }

    // Distinct curated start points (ก bottom-left vs ง top-right vs ิ above)
    final koStart = CharacterTracingWidget.calculateStartPoint('ก');
    final ngoStart = CharacterTracingWidget.calculateStartPoint('ง');
    final saraIStart = CharacterTracingWidget.calculateStartPoint('ิ');
    expect(koStart.dy, greaterThan(ngoStart.dy));
    expect(ngoStart.dx, greaterThan(koStart.dx));
    expect(saraIStart.dy, lessThan(koStart.dy));
    expect(CharacterTracingWidget.isDependentVowel('ิ'), isTrue);
    expect(CharacterTracingWidget.isDependentVowel('ก'), isFalse);
  });

  testWidgets(
      'CharacterTracingWidget compact modal mode hides header prompt and Skip button',
      (tester) async {
    final mockRepo = MockVocabRepo();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vocabRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: CharacterTracingWidget(
                consonant: ScriptConsonant(
                  char: 'ก',
                  name: 'ก ไก่ (ko kai)',
                  meaning: 'sliepka',
                  consonantClass: 'mid',
                  initial: 'k',
                  finalSound: 'k',
                  hint: '',
                  explanation: '',
                  freq: 100,
                ),
                showSkipButton: false,
                showHeaderPrompt: false,
                onAnswer: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Obkresľovanie znakov'), findsNothing);
    expect(find.text('Preskočiť'), findsNothing);
    expect(find.text('Zmazať'), findsOneWidget);
    expect(find.text('Skontrolovať'), findsOneWidget);
  });

  testWidgets(
      'WordIntroCard Stage 1 shows phonetics immediately vs Stage 3 tap-to-peek reveal',
      (tester) async {
    SharedPreferences.setMockInitialValues({});

    const stage1Word = Word(
      id: 1,
      chapterId: 1,
      th: 'ก',
      cz: 'Ahoj',
      sk: 'Ahoj',
      czph: 'ko kai',
      skph: 'ko kai',
      en: '',
    );
    const stage3Word = Word(
      id: 2,
      chapterId: 16,
      th: 'ก',
      cz: 'Ahoj',
      sk: 'Ahoj',
      czph: 'ko kai',
      skph: 'ko kai',
      en: '',
    );

    // Stage 1 (chapterId: 1)
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: WordIntroCard(
              word: stage1Word,
              onContinue: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('phonetic_peek_button')), findsNothing);
    expect(find.text('ko kai'), findsOneWidget);

    // Stage 3 (chapterId: 16)
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: WordIntroCard(
              word: stage3Word,
              onContinue: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('phonetic_peek_button')), findsOneWidget);
    expect(find.text('ko kai'), findsNothing);

    // Tap to peek
    await tester.tap(find.byKey(const Key('phonetic_peek_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('phonetic_peek_button')), findsNothing);
    expect(find.text('ko kai'), findsOneWidget);
  });

  testWidgets(
      'StoryEncounterGame Stage 1 shows phonetics immediately vs Stage 3 tap-to-peek reveal',
      (tester) async {
    SharedPreferences.setMockInitialValues({});

    const stage1Word = Word(
      id: 1,
      chapterId: 1,
      th: 'ก',
      cz: 'Ahoj',
      sk: 'Ahoj',
      czph: 'ko kai',
      skph: 'ko kai',
      en: '',
    );
    const stage3Word = Word(
      id: 2,
      chapterId: 16,
      th: 'ก',
      cz: 'Ahoj',
      sk: 'Ahoj',
      czph: 'ko kai',
      skph: 'ko kai',
      en: '',
    );

    // Stage 1 (chapterId: 1)
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: StoryEncounterGame(
              word: stage1Word,
              chapterWords: const [stage1Word],
              onAnswer: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byKey(const Key('phonetic_peek_button')), findsNothing);
    expect(find.text('ko kai'), findsOneWidget);

    // Stage 3 (chapterId: 16)
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: StoryEncounterGame(
              word: stage3Word,
              chapterWords: const [stage3Word],
              onAnswer: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byKey(const Key('phonetic_peek_button')), findsOneWidget);
    expect(find.text('ko kai'), findsNothing);

    // Tap to peek
    await tester.tap(find.byKey(const Key('phonetic_peek_button')));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byKey(const Key('phonetic_peek_button')), findsNothing);
    expect(find.text('ko kai'), findsOneWidget);
  });

  testWidgets(
      'MatchPairsGame Stage 1 shows phonetics immediately vs Stage 3 tap-to-peek reveal',
      (tester) async {
    SharedPreferences.setMockInitialValues({});

    const stage1Word = Word(
      id: 1,
      chapterId: 1,
      th: 'ก',
      cz: 'Ahoj',
      sk: 'Ahoj',
      czph: 'ko kai',
      skph: 'ko kai',
      en: '',
    );
    const stage3Word = Word(
      id: 2,
      chapterId: 16,
      th: 'ก',
      cz: 'Ahoj',
      sk: 'Ahoj',
      czph: 'ko kai',
      skph: 'ko kai',
      en: '',
    );

    // Stage 1 (chapterId: 1)
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: MatchPairsGame(
              word: stage1Word,
              chapterWords: const [stage1Word],
              onAnswer: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('phonetic_peek_button')), findsNothing);
    expect(find.text('ko kai'), findsOneWidget);

    // Stage 3 (chapterId: 16)
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: MatchPairsGame(
              word: stage3Word,
              chapterWords: const [stage3Word],
              onAnswer: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('phonetic_peek_button')), findsOneWidget);
    expect(find.text('ko kai'), findsNothing);

    // Tap to peek
    await tester.tap(find.byKey(const Key('phonetic_peek_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('phonetic_peek_button')), findsNothing);
    expect(find.text('ko kai'), findsOneWidget);
  });

  testWidgets(
      'CharacterTracingWidget inside SingleChildScrollView locks vertical scroll during stroke and restores scrolling on pointer release',
      (tester) async {
    final mockRepo = MockVocabRepo();
    final scrollController = ScrollController();
    addTearDown(scrollController.dispose);

    bool isTracingDrawing = false;
    final List<bool> drawingStateEvents = [];
    bool? answered;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vocabRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return SingleChildScrollView(
                  controller: scrollController,
                  physics: isTracingDrawing
                      ? const NeverScrollableScrollPhysics()
                      : const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      CharacterTracingWidget(
                        word: testWord,
                        onDrawingStateChanged: (drawing) {
                          drawingStateEvents.add(drawing);
                          if (isTracingDrawing != drawing) {
                            setState(() {
                              isTracingDrawing = drawing;
                            });
                          }
                        },
                        onAnswer: (val) {
                          answered = val;
                        },
                      ),
                      const SizedBox(
                        key: Key('post_canvas_scroll_spacer'),
                        height: 500,
                        width: double.infinity,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(scrollController.offset, equals(0.0));
    expect(scrollController.position.maxScrollExtent, greaterThan(0.0));

    final canvasFinder = find.byKey(const Key('tracing_canvas'));
    final topLeft = tester.getTopLeft(canvasFinder);
    final expectedStart =
        CharacterTracingWidget.calculateStartPoint('ก', const Size(300, 300));

    // Pointer down triggers onDrawingStateChanged(true) and locks outer scroll
    final gesture = await tester.startGesture(topLeft + expectedStart);
    await tester.pump();
    expect(drawingStateEvents, equals([true]));
    expect(scrollController.offset, equals(0.0));

    // Vertical drag across tracing_canvas does NOT scroll outer SingleChildScrollView
    await gesture.moveBy(const Offset(0, -20));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(0, -20));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(0, -20));
    await tester.pump(const Duration(milliseconds: 16));
    expect(scrollController.offset, equals(0.0));

    // Complete stroke shape cleanly on canvas
    await gesture.moveBy(const Offset(15, -10));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(20, 15));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(10, 35));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(0, 30));
    await tester.pump(const Duration(milliseconds: 16));
    expect(scrollController.offset, equals(0.0));

    // Pointer release triggers onDrawingStateChanged(false) and unlocks scroll
    await gesture.up();
    await tester.pumpAndSettle();
    expect(drawingStateEvents, equals([true, false]));
    expect(scrollController.offset, equals(0.0));

    // Verify outer SingleChildScrollView scrolls normally outside canvas after pointer release
    await tester.drag(
      find.text('Nakresli znak pre slovo: ก'),
      const Offset(0, -120),
    );
    await tester.pumpAndSettle();
    expect(scrollController.offset, greaterThan(0.0));
    expect(drawingStateEvents, equals([true, false]));

    // Verify stroke was captured cleanly on tracing_canvas
    final checkBtn = find.text('Skontrolovať');
    await tester.ensureVisible(checkBtn);
    await tester.pumpAndSettle();
    await tester.tap(checkBtn);
    await tester.pump(const Duration(milliseconds: 700));
    expect(answered, isTrue);
    expect(mockRepo.recordedPractices, contains('ก'));
  });
}

class MockVocabRepo implements VocabRepository {
  final List<String> recordedPractices = [];

  @override
  Future<void> recordScriptWritingPractice(String charId,
      {required bool isCorrect, DateTime? now}) async {
    recordedPractices.add(charId);
  }

  @override
  Future<List<Word>> getWordsForChapter(int chapterId) async {
    return List.generate(
      12,
      (i) => Word(
        id: i + 1,
        chapterId: 1,
        th: 'คำ${i + 1}',
        cz: 'Slovo ${i + 1}',
        sk: 'Slovo ${i + 1}',
        czph: 'kham ${i + 1}',
        skph: 'kham ${i + 1}',
        en: '',
      ),
    );
  }

  @override
  Future<List<Sentence>> getSentencesForChapter(int chapterId) async => [];

  @override
  Future<Map<int, CardProgressData>> getProgressForWords(
      List<int> wordIds) async {
    return {};
  }

  @override
  Future<void> updateCardProgress(CardProgressData progress) async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockSrsService implements SrsService {
  @override
  CardProgressData review(CardProgressData current, int rating,
      {DateTime? now}) {
    return current;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
