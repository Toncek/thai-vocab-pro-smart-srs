import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/script_element.dart';
import 'package:thajcina/data/repositories/story_content_repository.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/models/study_workload.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/story_service.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/ui/screens/tabs/alphabet_studio_tab.dart';
import 'package:thajcina/ui/screens/tone_studio_screen.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';
import 'package:thajcina/ui/widgets/alphabet_overview_sheet.dart';
import 'package:thajcina/ui/widgets/drills/srs_flashcard_flipper.dart';
import 'package:thajcina/ui/widgets/flashcard_widget.dart';
import 'package:thajcina/ui/widgets/memory_echo_sheet.dart';
import 'package:thajcina/ui/widgets/npc_rapport_sheet.dart';
import 'package:thajcina/ui/widgets/study_workload_widget.dart';
import 'package:thajcina/ui/widgets/travel_journal_sheet.dart';
import 'package:thajcina/utils/language_helper.dart';

class _TestLanguageNotifier extends LanguageNotifier {
  final String _lang;
  _TestLanguageNotifier(this._lang);

  @override
  String build() => _lang;
}

class _FakeTtsService extends TtsService {
  @override
  Future<void> initTts() async {}

  @override
  Future<void> speak(String text, {double? rate}) async {}

  @override
  Future<void> stop() async {}
}

class _MockVocabRepository implements VocabRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;

  @override
  Future<List<Word>> searchWords(String query) async => [];

  @override
  Future<Map<String, ScriptProgressData>> getAllScriptProgress() async => {};

  @override
  Future<void> recordScriptReadingPractice(String charId,
      {required bool isCorrect, DateTime? now}) async {}

  @override
  Future<void> recordScriptWritingPractice(String charId,
      {required bool isCorrect, DateTime? now}) async {}
}

const List<String> _forbiddenTokens = [
  'Precvičiť',
  'Kategórie',
  'Spomienková',
  'Spoluhlásky',
  'Samohlásky',
  'Cestovateľský',
  'Vzťahy',
  'stredná',
  'střední',
  'souhláska',
  'spoluhláska',
  'skryté',
];

void _expectNoForbiddenTokens(WidgetTester tester, {required String label}) {
  final rendered = <String>[];
  for (final widget in tester.widgetList(find.byType(Text))) {
    final text = widget as Text;
    if (text.data != null) rendered.add(text.data!);
    if (text.textSpan != null) rendered.add(text.textSpan!.toPlainText());
  }
  for (final widget in tester.widgetList(find.byType(RichText))) {
    final richText = widget as RichText;
    rendered.add(richText.text.toPlainText());
  }
  final combined = rendered.join('\n');
  for (final token in _forbiddenTokens) {
    expect(
      combined.toLowerCase().contains(token.toLowerCase()),
      isFalse,
      reason: 'Forbidden token "$token" rendered in $label:\n$combined',
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final scriptJson = jsonDecode(
    File('assets/script_curriculum.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final realScriptCurriculum = ScriptCurriculum.fromJson(scriptJson);

  group('Phase 4 Unit Tests: AppTexts & Script Localization (en / enph)', () {
    test('AppTexts.toEnglishPhonetic converts Slovak/Czech phonetics accurately',
        () {
      expect(AppTexts.toEnglishPhonetic('savat dý'), 'sawat dii');
      expect(AppTexts.toEnglishPhonetic('džamúk'), 'jamuuk');
      expect(AppTexts.toEnglishPhonetic('khóp khun'), 'khoop khun');
      expect(AppTexts.toEnglishPhonetic('tón ný'), 'toon nii');
      expect(AppTexts.toEnglishPhonetic('čóp'), 'choop');
      expect(AppTexts.toEnglishPhonetic(''), '');
    });

    test('AppTexts.phoneticFor respects explicit enph and converts fallback',
        () {
      for (final lang in ['en', 'enph']) {
        expect(
          AppTexts.phoneticFor(
            lang,
            skph: 'savat dý',
            czph: 'savat dý',
            enph: 'sawat dii',
          ),
          'sawat dii',
        );
        expect(
          AppTexts.phoneticFor(
            lang,
            skph: 'khóp khun',
            czph: 'khóp khun',
          ),
          'khoop khun',
        );
        expect(
          AppTexts.phoneticFor(
            lang,
            skph: '',
            czph: 'čóp',
          ),
          'choop',
        );
      }
    });

    test('AppTexts.secondaryText returns empty string for en and enph', () {
      for (final lang in ['en', 'enph']) {
        expect(AppTexts.secondaryText(lang, 'Ahoj', 'Ahoj', 'Hello'), '');
        expect(AppTexts.secondaryText(lang, 'Voda', 'Voda'), '');
      }
    });

    test('AppTexts.chapterTitle returns English titles for all 80 chapters',
        () {
      final czSkDiacritics = RegExp(r'[áčďéěíĺľňóôřšťúůýžÁČĎÉĚÍĹĽŇÓÔŘŠŤÚŮÝŽ]');
      for (int id = 1; id <= 80; id++) {
        for (final lang in ['en', 'enph']) {
          final title = AppTexts.chapterTitle(id, 'Slovenský názov $id', lang);
          expect(title.isNotEmpty, isTrue, reason: 'Empty title for ch $id');
          expect(title, isNot('Slovenský názov $id'),
              reason: 'Fell back to Slovak for ch $id');
          expect(czSkDiacritics.hasMatch(title), isFalse,
              reason: 'Diacritic leak in chapterTitle($id): $title');
        }
      }
    });

    test(
        'ScriptConsonant & ScriptVowel translate class, explanation, and mnemonics to English',
        () {
      final sampleConsonant = ScriptConsonant(
        char: 'ก',
        name: 'ก ไก่ (k kài)',
        meaning: 'kuře',
        consonantClass: 'stredná',
        initial: 'k',
        finalSound: 'k',
        hint: 'hint',
        explanation: 'Střední souhláska, čte se jako K.',
        freq: 500,
        anchorWordTh: 'ไก่',
        anchorMeaningSk: 'Kura',
        anchorMeaningCs: 'Kuře',
        anchorMeaningEn: 'Chicken',
        traiyangMnemonicHint:
            'Gai jik dek taai bon paak oong – Kura ďobe dieťa na okraji džbánu',
      );

      final sampleVowel = ScriptVowel(
        char: 'ะ',
        name: 'Sára a',
        type: 'vowel',
        transcription: 'a',
        explanation: 'Krátké A na konci',
        freq: 145,
      );

      for (final lang in ['en', 'enph']) {
        expect(sampleConsonant.localizedClass(lang), 'mid');
        expect(
          sampleConsonant.localizedExplanation(lang),
          'Mid-class consonant, pronounced as K.',
        );
        expect(
          sampleConsonant.localizedMnemonicHint(lang),
          'Gai jik dek taai bon paak oong – A chicken pecks a child on the rim of a jar',
        );
        expect(sampleVowel.localizedExplanation(lang), 'Short A at the end');
      }

      const bannedFragments = [
        'stredná',
        'střední',
        'souhláska',
        'spoluhláska',
        'Kura ďobe',
      ];

      for (final lang in ['en', 'enph']) {
        for (final c in realScriptCurriculum.consonants) {
          final cls = c.localizedClass(lang);
          final exp = c.localizedExplanation(lang);
          final mnem = c.localizedMnemonicHint(lang);
          final combined = '$cls\n$exp\n$mnem';
          for (final banned in bannedFragments) {
            expect(
              combined.toLowerCase().contains(banned.toLowerCase()),
              isFalse,
              reason:
                  'Consonant ${c.char} leaked "$banned" for $lang: $combined',
            );
          }
        }

        for (final v in realScriptCurriculum.vowels) {
          final exp = v.localizedExplanation(lang);
          for (final banned in bannedFragments) {
            expect(
              exp.toLowerCase().contains(banned.toLowerCase()),
              isFalse,
              reason: 'Vowel ${v.char} leaked "$banned" for $lang: $exp',
            );
          }
        }
      }
    });
  });

  group('Phase 4 Widget Tests: Zero Slovak/Czech UI & phonetic leaks (en / enph)',
      () {
    late AppDatabase db;
    late StoryContentRepository storyRepo;
    late StoryService storyService;
    late _FakeTtsService fakeTts;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase.forTesting(NativeDatabase.memory());
      storyRepo = StoryContentRepository();
      final rawStory = File('assets/story_curriculum.json').readAsStringSync();
      await storyRepo.load(jsonString: rawStory);
      storyService = StoryService(db, storyRepo);
      fakeTts = _FakeTtsService();
    });

    tearDown(() async {
      await db.close();
    });

    final helloWord = Word(
      id: 1,
      chapterId: 1,
      cz: 'Ahoj',
      sk: 'Ahoj',
      th: 'สวัสดี',
      czph: 'savat dý',
      skph: 'savat dý',
      syllablesJson:
          '[{"raw_syllable":"สวัส","initial_consonant":"ส (high)","vowel_pattern":"(implicit \'a\')","final_consonant":"ต","tone_mark":"","transcribed_syllable":"sà-wàt"},{"raw_syllable":"ดี","initial_consonant":"ด (mid)","vowel_pattern":"ี","final_consonant":"","tone_mark":"","transcribed_syllable":"dii"}]',
      en: 'Hello',
    );

    final dogWord = Word(
      id: 2,
      chapterId: 1,
      cz: 'pes',
      sk: 'pes',
      th: 'หมา',
      czph: 'mǎa',
      skph: 'mǎa',
      syllablesJson:
          '[{"raw_syllable":"หมา","initial_consonant":"หม (high)","vowel_pattern":"า","final_consonant":"","tone_mark":"","transcribed_syllable":"mǎa"}]',
      en: 'dog',
    );

    for (final lang in ['en', 'enph']) {
      testWidgets(
          'FlashcardWidget normal front/back and reverse mode show English and enph ($lang)',
          (tester) async {
        // Normal mode
        SharedPreferences.setMockInitialValues({
          'reverse_card_direction': false,
          'show_phonetics_in_games': true,
        });

        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              languageProvider.overrideWith(() => _TestLanguageNotifier(lang)),
              ttsServiceProvider.overrideWithValue(fakeTts),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: Scaffold(
                body: SizedBox(
                  height: 500,
                  child: FlashcardWidget(word: helloWord),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Hello'), findsOneWidget);
        expect(find.text('Ahoj'), findsNothing);
        _expectNoForbiddenTokens(tester,
            label: 'FlashcardWidget normal front ($lang)');

        // Flip to back
        await tester.tap(find.byType(FlashcardWidget));
        await tester.pumpAndSettle();

        expect(find.text('sawat dii'), findsOneWidget);
        expect(find.text('savat dý'), findsNothing);
        expect(find.text('Ahoj'), findsNothing);
        _expectNoForbiddenTokens(tester,
            label: 'FlashcardWidget normal back ($lang)');

        // Reverse mode
        SharedPreferences.setMockInitialValues({
          'reverse_card_direction': true,
          'show_phonetics_in_games': true,
        });

        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              languageProvider.overrideWith(() => _TestLanguageNotifier(lang)),
              ttsServiceProvider.overrideWithValue(fakeTts),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: Scaffold(
                body: SizedBox(
                  height: 500,
                  child: FlashcardWidget(
                    key: UniqueKey(),
                    word: helloWord,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('สวัสดี'), findsOneWidget);
        expect(find.text('sawat dii'), findsOneWidget);
        expect(find.text('savat dý'), findsNothing);
        expect(find.text('Ahoj'), findsNothing);
        _expectNoForbiddenTokens(tester,
            label: 'FlashcardWidget reverse front ($lang)');

        // Flip reverse card to back
        await tester.tap(find.byType(FlashcardWidget));
        await tester.pumpAndSettle();

        expect(find.text('Hello'), findsOneWidget);
        expect(find.text('Ahoj'), findsNothing);
        _expectNoForbiddenTokens(tester,
            label: 'FlashcardWidget reverse back ($lang)');
      });

      testWidgets(
          'SrsFlashcardFlipper shows maa and dog, NOT mǎa and NOT pes ($lang)',
          (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              languageProvider.overrideWith(() => _TestLanguageNotifier(lang)),
              ttsServiceProvider.overrideWithValue(fakeTts),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: Scaffold(
                body: SrsFlashcardFlipper(
                  word: dogWord,
                  onRate: (_) {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        _expectNoForbiddenTokens(tester,
            label: 'SrsFlashcardFlipper front ($lang)');

        // Flip to back
        await tester.tap(find.byType(GestureDetector).first);
        await tester.pumpAndSettle();

        expect(find.text('maa'), findsOneWidget);
        expect(find.text('dog'), findsOneWidget);
        expect(find.text('mǎa'), findsNothing);
        expect(find.text('pes'), findsNothing);
        _expectNoForbiddenTokens(tester,
            label: 'SrsFlashcardFlipper back ($lang)');
      });

      testWidgets('StudyWorkloadWidget renders English without leaks ($lang)',
          (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              languageProvider.overrideWith(() => _TestLanguageNotifier(lang)),
              studyWorkloadProvider.overrideWith(
                (ref) async => StudyWorkload(
                  dueCount: 4,
                  newCount: 10,
                  studiedToday: 6,
                  streakDays: 3,
                ),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const Scaffold(body: StudyWorkloadWidget()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text("Today's overview"), findsOneWidget);
        _expectNoForbiddenTokens(tester, label: 'StudyWorkloadWidget ($lang)');
      });

      testWidgets('TravelJournalSheet renders English without leaks ($lang)',
          (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              languageProvider.overrideWith(() => _TestLanguageNotifier(lang)),
              appDatabaseProvider.overrideWithValue(db),
              storyContentRepositoryProvider.overrideWithValue(storyRepo),
              storyServiceProvider.overrideWithValue(storyService),
              ttsServiceProvider.overrideWithValue(fakeTts),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const Scaffold(body: TravelJournalSheet()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Travel Journal'), findsOneWidget);
        _expectNoForbiddenTokens(tester, label: 'TravelJournalSheet ($lang)');
      });

      testWidgets('NpcRapportSheet renders English without leaks ($lang)',
          (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              languageProvider.overrideWith(() => _TestLanguageNotifier(lang)),
              appDatabaseProvider.overrideWithValue(db),
              storyContentRepositoryProvider.overrideWithValue(storyRepo),
              storyServiceProvider.overrideWithValue(storyService),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const Scaffold(body: NpcRapportSheet()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Character Relationships'), findsOneWidget);
        _expectNoForbiddenTokens(tester, label: 'NpcRapportSheet ($lang)');
      });

      testWidgets('MemoryEchoSheet renders English without leaks ($lang)',
          (tester) async {
        final progress = CardProgressData(
          wordId: helloWord.id,
          easeFactor: 2.5,
          interval: 3,
          repetitions: 2,
          nextReviewDate: DateTime.now(),
          isHidden: false,
          lastRating: 3,
          isSynced: false,
          lapseCount: 2,
          lastReviewedAt: DateTime.now(),
        );

        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              languageProvider.overrideWith(() => _TestLanguageNotifier(lang)),
              appDatabaseProvider.overrideWithValue(db),
              storyContentRepositoryProvider.overrideWithValue(storyRepo),
              storyServiceProvider.overrideWithValue(storyService),
              ttsServiceProvider.overrideWithValue(fakeTts),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: Scaffold(
                body: SingleChildScrollView(
                  child: MemoryEchoSheet(word: helloWord, progress: progress),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Memory Echo'), findsOneWidget);
        _expectNoForbiddenTokens(tester,
            label: 'MemoryEchoSheet unrevealed ($lang)');

        // Reveal meaning
        await tester.tap(find.text('Reveal meaning'));
        await tester.pumpAndSettle();

        expect(find.text('sawat dii'), findsOneWidget);
        expect(find.text('Hello'), findsOneWidget);
        _expectNoForbiddenTokens(tester,
            label: 'MemoryEchoSheet revealed ($lang)');
      });

      testWidgets('ToneStudioScreen renders English without leaks ($lang)',
          (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              languageProvider.overrideWith(() => _TestLanguageNotifier(lang)),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const ToneStudioScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Tones & Rules'), findsOneWidget);
        _expectNoForbiddenTokens(tester, label: 'ToneStudioScreen tab 0 ($lang)');

        await tester.tap(find.text('Rule Matrix'));
        await tester.pumpAndSettle();
        _expectNoForbiddenTokens(tester, label: 'ToneStudioScreen tab 1 ($lang)');

        await tester.tap(find.text('Tone Practice'));
        await tester.pumpAndSettle();
        _expectNoForbiddenTokens(tester, label: 'ToneStudioScreen tab 2 ($lang)');
      });

      testWidgets(
          'AlphabetStudioTabWidget and ScriptConsonant detail render English without leaks ($lang)',
          (tester) async {
        final mockRepo = _MockVocabRepository();
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              languageProvider.overrideWith(() => _TestLanguageNotifier(lang)),
              scriptModulesProvider.overrideWith((ref) => realScriptCurriculum),
              vocabRepositoryProvider.overrideWith((ref) => mockRepo),
              ttsServiceProvider.overrideWithValue(fakeTts),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const Scaffold(body: AlphabetStudioTabWidget()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        _expectNoForbiddenTokens(tester,
            label: 'AlphabetStudioTabWidget ($lang)');

        // Open consonant sheet for 'ก' (ScriptConsonant class/explanation/mnemonic)
        await tester.tap(find.text('ก').first);
        await tester.pumpAndSettle();
        _expectNoForbiddenTokens(tester,
            label: 'ScriptConsonant detail sheet ($lang)');

        await tester.tap(find.byKey(const Key('alphabet_sheet_close_button')));
        await tester.pumpAndSettle();
      });

      testWidgets('AlphabetOverviewSheet renders English without leaks ($lang)',
          (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              languageProvider.overrideWith(() => _TestLanguageNotifier(lang)),
              scriptModulesProvider.overrideWith((ref) => realScriptCurriculum),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: Builder(
                builder: (context) => Scaffold(
                  body: ElevatedButton(
                    onPressed: () => AlphabetOverviewSheet.show(context),
                    child: const Text('OpenOverview'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('OpenOverview'));
        await tester.pumpAndSettle();
        expect(find.text('Consonants (44)'), findsOneWidget);
        expect(find.text('Vowels (32)'), findsOneWidget);
        _expectNoForbiddenTokens(tester,
            label: 'AlphabetOverviewSheet consonants ($lang)');

        await tester.tap(find.text('Vowels (32)'));
        await tester.pumpAndSettle();
        _expectNoForbiddenTokens(tester,
            label: 'AlphabetOverviewSheet vowels ($lang)');
      });
    }
  });
}
