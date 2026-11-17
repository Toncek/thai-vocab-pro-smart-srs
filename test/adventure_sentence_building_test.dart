import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/story_content_repository.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/story_service.dart';
import 'package:thajcina/ui/view_models/game_lesson_view_model.dart';
import 'package:thajcina/ui/widgets/games/sentence_word_bank_game.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Chapter assets sentence segments', () {
    test(
        'All 450 sentences across chapters 1..80 have >= 2 non-empty segments matching th without spaces',
        () {
      final chaptersDir = Directory('assets/chapters');
      expect(chaptersDir.existsSync(), isTrue);

      int totalSentences = 0;

      for (int i = 1; i <= 80; i++) {
        final fileName = 'chapter_${i.toString().padLeft(2, '0')}.json';
        final file = File('${chaptersDir.path}/$fileName');
        expect(file.existsSync(), isTrue, reason: '$fileName must exist');

        final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
        final sentences = data['sentences'] as List<dynamic>? ?? const [];

        for (final raw in sentences) {
          totalSentences++;
          final s = raw as Map<String, dynamic>;
          final th = (s['th'] as String).replaceAll(' ', '');
          final segments = (s['segments'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList();

          expect(segments, isNotNull,
              reason: '$fileName ${s['id']} missing segments');
          expect(segments!.length, greaterThanOrEqualTo(2),
              reason: '$fileName ${s['id']} needs >= 2 segments');
          expect(segments.every((seg) => seg.trim().isNotEmpty), isTrue,
              reason: '$fileName ${s['id']} has empty segment');
          expect(segments.join(''), equals(th),
              reason: '$fileName ${s['id']} segments join mismatch');
        }
      }

      expect(totalSentences, equals(450));
    });
  });

  group('GameLessonViewModel Node 3 sentence building', () {
    late AppDatabase db;
    late VocabRepository vocabRepo;
    late StoryContentRepository storyRepo;
    late StoryService storyService;
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase.forTesting(NativeDatabase.memory());
      vocabRepo = VocabRepository(db);
      storyRepo = StoryContentRepository();
      storyService = StoryService(db, storyRepo);

      await db.into(db.chapters).insert(ChaptersCompanion.insert(
            id: const Value(1),
            name: 'Kapitola 1',
            orderIndex: 0,
          ));
      await db.into(db.chapters).insert(ChaptersCompanion.insert(
            id: const Value(46),
            name: 'Kapitola 46',
            orderIndex: 45,
          ));

      await db.into(db.words).insert(WordsCompanion.insert(
            id: const Value(1),
            chapterId: 1,
            th: 'สวัสดี',
            cz: 'Dobrý den',
            sk: 'Dobrý deň',
            czph: 'savat dý',
            skph: 'savat dý',
          ));
      await db.into(db.words).insert(WordsCompanion.insert(
            id: const Value(2),
            chapterId: 1,
            th: 'ครับ',
            cz: 'ano',
            sk: 'áno',
            czph: 'khrap',
            skph: 'khrap',
          ));
      await db.into(db.words).insert(WordsCompanion.insert(
            id: const Value(3),
            chapterId: 1,
            th: 'ขอบคุณ',
            cz: 'děkuji',
            sk: 'ďakujem',
            czph: 'khóp khun',
            skph: 'khóp khun',
          ));
      await db.into(db.words).insert(WordsCompanion.insert(
            id: const Value(4),
            chapterId: 1,
            th: 'ค่ะ',
            cz: 'ano',
            sk: 'áno',
            czph: 'kha',
            skph: 'kha',
          ));

      await db.into(db.words).insert(WordsCompanion.insert(
            id: const Value(4601),
            chapterId: 46,
            th: 'ซื้อของ',
            cz: 'nakupovat',
            sk: 'nakupovať',
            czph: 'sý khóng',
            skph: 'sý khóng',
            syllablesJson: const Value(
              '[{"raw_syllable":"ซื้อ","initial_consonant":"ซ (s)","vowel_pattern":"ือ (ý)","final_consonant":"","tone_mark":"้","transcribed_syllable":"sý"},{"raw_syllable":"ของ","initial_consonant":"ข (kh)","vowel_pattern":"อ (ó)","final_consonant":"ง (ng)","tone_mark":"","transcribed_syllable":"khóng"}]',
            ),
          ));
      await db.into(db.words).insert(WordsCompanion.insert(
            id: const Value(4602),
            chapterId: 46,
            th: 'ลดราคา',
            cz: 'sleva',
            sk: 'zľava',
            czph: 'lot rákhá',
            skph: 'lot rákhá',
            syllablesJson: const Value(
              '[{"raw_syllable":"ลด","initial_consonant":"ล (l)","vowel_pattern":"(implicit \'o\') (o)","final_consonant":"ด (t)","tone_mark":"","transcribed_syllable":"lot"},{"raw_syllable":"ราคา","initial_consonant":"ร (r)","vowel_pattern":"า (á)","final_consonant":"","tone_mark":"","transcribed_syllable":"rá"}]',
            ),
          ));

      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          vocabRepositoryProvider.overrideWithValue(vocabRepo),
          storyServiceProvider.overrideWithValue(storyService),
        ],
      );

      await container.read(appSettingsStateProvider.future);
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test(
        'initialize(1, 3) generates SentenceQuestion with segmentsJson and when segmentsJson is null',
        () async {
      await db.into(db.sentences).insert(SentencesCompanion.insert(
            id: const Value(1),
            contentKey: 's_1_0',
            chapterId: 1,
            sourceId: 's_1_0',
            th: 'สวัสดีครับ',
            cz: 'Dobrý den',
            sk: 'Dobrý deň',
            segmentsJson: const Value('["สวัสดี", "ครับ"]'),
          ));
      await db.into(db.sentences).insert(SentencesCompanion.insert(
            id: const Value(2),
            contentKey: 's_1_1',
            chapterId: 1,
            sourceId: 's_1_1',
            th: 'ขอบคุณค่ะ',
            cz: 'Děkuji',
            sk: 'Ďakujem',
            segmentsJson: const Value(null),
          ));

      final vm = container.read(gameLessonProvider.notifier);
      await vm.initialize(1, 3);

      final state = container.read(gameLessonProvider).value!;
      final sentenceQuestions =
          state.queue.whereType<SentenceQuestion>().toList();

      expect(sentenceQuestions.length, equals(2));
      expect(sentenceQuestions[0].segments, equals(['สวัสดี', 'ครับ']));
      expect(sentenceQuestions[1].segments, equals(['ขอบคุณ', 'ค่ะ']));
    });

    test(
        'initialize(46, 3) without sentences generates WordQuestion with GameType.sentenceBank',
        () async {
      final vm = container.read(gameLessonProvider.notifier);
      await vm.initialize(46, 3);

      final state = container.read(gameLessonProvider).value!;
      final sentenceBankWords = state.queue
          .whereType<WordQuestion>()
          .where((q) => q.type == GameType.sentenceBank)
          .toList();

      expect(sentenceBankWords.length, equals(2));
      expect(
        sentenceBankWords.map((q) => q.word.id).toSet(),
        equals({4601, 4602}),
      );
    });
  });

  group('SentenceWordBankGame 360x640 layout', () {
    testWidgets(
        'renders 8-segment sentence + distractors at 360x640 without overflow and solves on check',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final recordedErrors = <FlutterErrorDetails>[];
      final previousOnError = FlutterError.onError;
      FlutterError.onError = (details) {
        recordedErrors.add(details);
      };
      addTearDown(() => FlutterError.onError = previousOnError);

      bool? answeredCorrectly;
      const segments = [
        'ฉัน',
        'อยาก',
        'ไป',
        'เดิน',
        'เล่น',
        'ที่',
        'ตลาด',
        'ครับ',
      ];
      const sentence = Sentence(
        id: 99,
        contentKey: 's_test_8',
        chapterId: 1,
        sourceId: 's_test_8',
        th: 'ฉันอยากไปเดินเล่นที่ตลาดครับ',
        cz: 'Chci se jít projít na trh.',
        sk: 'Chcem sa ísť prejsť na trh.',
        en: 'I want to go for a walk at the market.',
        czph: 'čan ják paj dén lén thý talát khrap',
        skph: 'čan ják paj dén lén thý talát khrap',
        sortIndex: 0,
        difficulty: 1,
        reviewable: true,
      );
      const chapterWords = [
        Word(
          id: 1,
          chapterId: 1,
          th: 'น้ำ',
          cz: 'voda',
          sk: 'voda',
          en: 'water',
          czph: 'nám',
          skph: 'nám',
        ),
        Word(
          id: 2,
          chapterId: 1,
          th: 'ข้าว',
          cz: 'rýže',
          sk: 'ryža',
          en: 'rice',
          czph: 'kháo',
          skph: 'kháo',
        ),
        Word(
          id: 3,
          chapterId: 1,
          th: 'บ้าน',
          cz: 'dům',
          sk: 'dom',
          en: 'house',
          czph: 'bán',
          skph: 'bán',
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SentenceWordBankGame(
                sentence: sentence,
                segments: segments,
                chapterWords: chapterWords,
                onAnswer: (val) => answeredCorrectly = val,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(recordedErrors, isEmpty);

      for (final seg in segments) {
        final chipFinder = find.descendant(
          of: find.byType(Wrap).last,
          matching: find.text(seg),
        );
        expect(chipFinder, findsOneWidget);
        await tester.ensureVisible(chipFinder);
        await tester.tap(chipFinder);
        await tester.pumpAndSettle();
      }

      final checkButton = find.widgetWithText(ElevatedButton, 'Skontrolovať');
      expect(checkButton, findsOneWidget);
      await tester.ensureVisible(checkButton);
      await tester.tap(checkButton);
      await tester.pumpAndSettle();

      expect(recordedErrors, isEmpty);
      expect(answeredCorrectly, isTrue);
    });
  });
}
