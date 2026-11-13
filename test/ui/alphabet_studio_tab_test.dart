import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/ui/screens/tabs/alphabet_studio_tab.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';
import 'package:thajcina/data/models/script_element.dart';
import 'package:thajcina/services/language_provider.dart';

class FakeLanguageNotifier extends LanguageNotifier {
  final String _lang;
  FakeLanguageNotifier(this._lang);

  @override
  String build() => _lang;
}

class MockVocabRepository implements VocabRepository {
  final List<({String charId, bool isCorrect})> readingPracticeCalls = [];
  final List<({String charId, bool isCorrect})> writingPracticeCalls = [];
  Map<String, ScriptProgressData> progressMap = {};

  @override
  dynamic noSuchMethod(Invocation invocation) => null;

  @override
  Future<List<Word>> searchWords(String query) async {
    return [];
  }

  @override
  Future<Map<String, ScriptProgressData>> getAllScriptProgress() async {
    return progressMap;
  }

  @override
  Future<void> recordScriptReadingPractice(String charId,
      {required bool isCorrect, DateTime? now}) async {
    readingPracticeCalls.add((charId: charId, isCorrect: isCorrect));
  }

  @override
  Future<void> recordScriptWritingPractice(String charId,
      {required bool isCorrect, DateTime? now}) async {
    writingPracticeCalls.add((charId: charId, isCorrect: isCorrect));
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  final mockCurriculum = ScriptCurriculum(
    consonants: [
      ScriptConsonant(
        char: 'ก',
        name: 'ก ไก่ (ko kai)',
        meaning: '',
        consonantClass: 'stredná',
        initial: 'k',
        finalSound: '-k',
        hint: 'tvrdé k',
        explanation: '',
        freq: 1,
      )
    ],
    vowels: [
      ScriptVowel(
        char: 'ะ',
        name: 'Sára a',
        type: 'vowel',
        transcription: 'a',
        explanation: 'krátke a',
        freq: 1,
      )
    ],
    scriptModules: [],
  );

  testWidgets('AlphabetStudioTabWidget renders correctly with models',
      (WidgetTester tester) async {
    final mockRepo = MockVocabRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          scriptModulesProvider.overrideWith((ref) => mockCurriculum),
          vocabRepositoryProvider.overrideWith((ref) => mockRepo),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: AlphabetStudioTabWidget()),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Spoluhlásky (44)'), findsOneWidget);
    expect(find.text('Samohlásky (32)'), findsOneWidget);

    // Check consonant is rendered
    expect(find.text('ก'), findsOneWidget);

    // Tap on consonant
    await tester.tap(find.text('ก'));
    await tester.pumpAndSettle();

    expect(find.text('ก ไก่ (ko kai)'), findsOneWidget);

    // Dismiss bottom sheet
    await tester.tap(find.byKey(const Key('alphabet_sheet_close_button')));
    await tester.pumpAndSettle();

    // Tap second tab
    await tester.tap(find.text('Samohlásky (32)'));
    await tester.pumpAndSettle();

    // Check vowel is rendered
    expect(find.text('ะ'), findsOneWidget);
  });

  testWidgets('browsing consonants and vowels does not record reading practice',
      (WidgetTester tester) async {
    final mockRepo = MockVocabRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          scriptModulesProvider.overrideWith((ref) => mockCurriculum),
          vocabRepositoryProvider.overrideWith((ref) => mockRepo),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: AlphabetStudioTabWidget()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tap on consonant tile to open bottom sheet
    await tester.tap(find.text('ก'));
    await tester.pumpAndSettle();

    // Verify consonant sheet is shown
    expect(find.text('ก ไก่ (ko kai)'), findsOneWidget);

    // Verify NO reading practice was recorded by opening/browsing
    expect(mockRepo.readingPracticeCalls, isEmpty);

    // Dismiss bottom sheet
    Navigator.of(tester.element(find.text('ก ไก่ (ko kai)'))).pop();
    await tester.pumpAndSettle();

    // Switch to vowels tab
    await tester.tap(find.text('Samohlásky (32)'));
    await tester.pumpAndSettle();

    // Tap on vowel tile to open bottom sheet
    await tester.tap(find.text('ะ'));
    await tester.pumpAndSettle();

    // Verify vowel sheet is shown
    expect(find.text('Výslovnosť'), findsOneWidget);

    // Verify STILL no reading practice was recorded
    expect(mockRepo.readingPracticeCalls, isEmpty);
  });

  testWidgets('legacy preference does not falsely mark characters mastered',
      (WidgetTester tester) async {
    // Populate legacy SharedPreferences with mastered_characters
    SharedPreferences.setMockInitialValues({
      'mastered_characters': ['ก', 'ะ'],
    });

    final mockRepo = MockVocabRepository();
    // Progress map is empty, so ScriptMasteryService.isCharacterMastered is false
    mockRepo.progressMap = {};

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          scriptModulesProvider.overrideWith((ref) => mockCurriculum),
          vocabRepositoryProvider.overrideWith((ref) => mockRepo),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: AlphabetStudioTabWidget()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Legacy preference must NOT cause check_circle to appear
    expect(find.byIcon(Icons.check_circle), findsNothing);

    // Now supply genuine SM-2 mastery progress for 'ก'
    mockRepo.progressMap = {
      'ก': ScriptProgressData(
        charId: 'ก',
        readingRepetitions: 2,
        readingInterval: 6,
        readingEaseFactor: 2.5,
        readingNextReviewDate: DateTime.now(),
        writingRepetitions: 1,
        writingInterval: 6,
        writingEaseFactor: 2.5,
        writingNextReviewDate: DateTime.now(),
      ),
    };

    // Re-pump widget with fresh key to trigger initState and reload mastery
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          scriptModulesProvider.overrideWith((ref) => mockCurriculum),
          vocabRepositoryProvider.overrideWith((ref) => mockRepo),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(body: AlphabetStudioTabWidget(key: UniqueKey())),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Genuine SM-2 mastery MUST show check_circle
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });

  testWidgets('reading recall quiz records practice only upon explicit answer',
      (WidgetTester tester) async {
    final mockRepo = MockVocabRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          scriptModulesProvider.overrideWith((ref) => mockCurriculum),
          vocabRepositoryProvider.overrideWith((ref) => mockRepo),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: AlphabetStudioTabWidget()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tap on consonant tile
    await tester.tap(find.text('ก'));
    await tester.pumpAndSettle();

    // Reading recall quiz is visible
    expect(find.byKey(const Key('recall_quiz_ก')), findsOneWidget);
    expect(mockRepo.readingPracticeCalls, isEmpty);

    // Scroll to the quiz choice button if needed
    final correctChoiceFinder = find.byKey(const Key('recall_option_k'));
    await tester.ensureVisible(correctChoiceFinder);
    await tester.pumpAndSettle();

    // Explicitly tap the correct option ('k')
    await tester.tap(correctChoiceFinder);
    await tester.pumpAndSettle();

    // Verify reading practice was recorded with isCorrect: true
    expect(mockRepo.readingPracticeCalls.length, equals(1));
    expect(mockRepo.readingPracticeCalls.first.charId, equals('ก'));
    expect(mockRepo.readingPracticeCalls.first.isCorrect, isTrue);

    // Close bottom sheet
    Navigator.of(tester.element(find.byKey(const Key('recall_quiz_ก')))).pop();
    await tester.pumpAndSettle();

    // Switch to vowels tab
    await tester.tap(find.text('Samohlásky (32)'));
    await tester.pumpAndSettle();

    // Tap vowel tile
    await tester.tap(find.text('ะ'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('recall_quiz_ะ')), findsOneWidget);

    // Tap an incorrect distractor (e.g. 'e')
    final incorrectChoiceFinder = find.byKey(const Key('recall_option_e'));
    await tester.ensureVisible(incorrectChoiceFinder);
    await tester.pumpAndSettle();

    await tester.tap(incorrectChoiceFinder);
    await tester.pumpAndSettle();

    // Verify practice was recorded with isCorrect: false
    expect(mockRepo.readingPracticeCalls.length, equals(2));
    expect(mockRepo.readingPracticeCalls.last.charId, equals('ะ'));
    expect(mockRepo.readingPracticeCalls.last.isCorrect, isFalse);
  });

  testWidgets('AlphabetStudioTabWidget localization works for sk, cz, and en',
      (WidgetTester tester) async {
    final mockRepo = MockVocabRepository();

    // 1. Test Slovak (sk)
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          languageProvider.overrideWith(() => FakeLanguageNotifier('sk')),
          scriptModulesProvider.overrideWith((ref) => mockCurriculum),
          vocabRepositoryProvider.overrideWith((ref) => mockRepo),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: AlphabetStudioTabWidget()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Spoluhlásky (44)'), findsOneWidget);
    expect(find.text('Samohlásky (32)'), findsOneWidget);
    expect(find.text('Učenie'), findsOneWidget);
    expect(find.byTooltip('Tóny & Pravidlá'), findsOneWidget);

    // Open consonant sheet
    await tester.tap(find.text('ก'));
    await tester.pumpAndSettle();

    expect(find.text('Trieda'), findsOneWidget);
    expect(find.text('Začiatok'), findsOneWidget);
    expect(find.text('Koniec'), findsOneWidget);
    expect(find.text('Aký zvuk má tento znak?'), findsOneWidget);
    expect(find.text('Kvíz čítania'), findsOneWidget);

    final optKSk = find.byKey(const Key('recall_option_k'));
    await tester.ensureVisible(optKSk);
    await tester.tap(optKSk);
    await tester.pumpAndSettle();
    expect(find.text('Správne!'), findsOneWidget);

    Navigator.of(tester.element(find.text('Správne!'))).pop();
    await tester.pumpAndSettle();

    // 2. Test Czech (cz)
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          languageProvider.overrideWith(() => FakeLanguageNotifier('cz')),
          scriptModulesProvider.overrideWith((ref) => mockCurriculum),
          vocabRepositoryProvider.overrideWith((ref) => mockRepo),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(body: AlphabetStudioTabWidget(key: UniqueKey())),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Souhlásky (44)'), findsOneWidget);
    expect(find.text('Samohlásky (32)'), findsOneWidget);
    expect(find.text('Učení'), findsOneWidget);
    expect(find.byTooltip('Tóny & Pravidla'), findsOneWidget);

    // Open consonant sheet
    await tester.tap(find.text('ก'));
    await tester.pumpAndSettle();

    expect(find.text('Třída'), findsOneWidget);
    expect(find.text('Začátek'), findsOneWidget);
    expect(find.text('Konec'), findsOneWidget);
    expect(find.text('Jaký zvuk má tento znak?'), findsOneWidget);
    expect(find.text('Kvíz čtení'), findsOneWidget);

    final optKCz = find.byKey(const Key('recall_option_k'));
    await tester.ensureVisible(optKCz);
    await tester.tap(optKCz);
    await tester.pumpAndSettle();
    expect(find.text('Správně!'), findsOneWidget);

    Navigator.of(tester.element(find.text('Správně!'))).pop();
    await tester.pumpAndSettle();

    // 3. Test English (en)
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          languageProvider.overrideWith(() => FakeLanguageNotifier('en')),
          scriptModulesProvider.overrideWith((ref) => mockCurriculum),
          vocabRepositoryProvider.overrideWith((ref) => mockRepo),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(body: AlphabetStudioTabWidget(key: UniqueKey())),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Consonants (44)'), findsOneWidget);
    expect(find.text('Vowels (32)'), findsOneWidget);
    expect(find.text('Learning'), findsOneWidget);
    expect(find.byTooltip('Tones & Rules'), findsOneWidget);

    // Open consonant sheet
    await tester.tap(find.text('ก'));
    await tester.pumpAndSettle();

    expect(find.text('Class'), findsOneWidget);
    expect(find.text('Initial'), findsOneWidget);
    expect(find.text('Final'), findsOneWidget);
    expect(find.text('What sound does this character make?'), findsOneWidget);
    expect(find.text('Reading Quiz'), findsOneWidget);

    final optKEn = find.byKey(const Key('recall_option_k'));
    await tester.ensureVisible(optKEn);
    await tester.tap(optKEn);
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);

    Navigator.of(tester.element(find.text('Correct!'))).pop();
    await tester.pumpAndSettle();

    // Tap third tab (Learning) in English
    await tester.tap(find.text('Learning'));
    await tester.pumpAndSettle();

    expect(find.text('Pick a random character to practice'), findsOneWidget);
    expect(find.text('Random character'), findsOneWidget);
    expect(find.text('Tone Studio & Rules'), findsOneWidget);
  });

  testWidgets(
      'AlphabetStudioTabWidget shows safe error state without exposing raw exception details',
      (WidgetTester tester) async {
    final mockRepo = MockVocabRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          languageProvider.overrideWith(() => FakeLanguageNotifier('sk')),
          scriptModulesProvider.overrideWith((ref) =>
              throw Exception('CRITICAL_DATABASE_CRASH_SECRET_USER_PASSWORD')),
          vocabRepositoryProvider.overrideWith((ref) => mockRepo),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: AlphabetStudioTabWidget()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify raw exception string is NOT leaked
    expect(find.textContaining('CRITICAL_DATABASE_CRASH'), findsNothing);
    expect(find.textContaining('SECRET_USER_PASSWORD'), findsNothing);
    expect(find.textContaining('Exception:'), findsNothing);

    // Verify localized safe error message is displayed
    expect(find.text('Nepodarilo sa načítať osnovy abecedy.'), findsOneWidget);
  });

  testWidgets(
      'AlphabetStudioTabWidget tracing modal consolidates actions and fits 360x640 with scroll lock',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final mockRepo = MockVocabRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          languageProvider.overrideWith(() => FakeLanguageNotifier('sk')),
          scriptModulesProvider.overrideWith((ref) => mockCurriculum),
          vocabRepositoryProvider.overrideWith((ref) => mockRepo),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: AlphabetStudioTabWidget()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // open 'ก' sheet
    await tester.tap(find.text('ก'));
    await tester.pumpAndSettle();

    // assert Key('alphabet_sheet_close_button'), Zmazať, Skontrolovať are present
    // and 'Obkresľovanie znakov' and 'Preskočiť' are absent with tester.takeException() == null
    expect(
        find.byKey(const Key('alphabet_sheet_close_button')), findsOneWidget);
    expect(find.text('Zmazať'), findsOneWidget);
    expect(find.text('Skontrolovať'), findsOneWidget);
    expect(find.text('Obkresľovanie znakov'), findsNothing);
    expect(find.text('Preskočiť'), findsNothing);

    // scroll Key('tracing_canvas') into view
    final canvasFinder = find.byKey(const Key('tracing_canvas'));
    await tester.ensureVisible(canvasFinder);
    await tester.pumpAndSettle();

    // drag vertically on it and verify sheet Scrollable offset does not change while NeverScrollableScrollPhysics is active
    final sheetScrollable = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(Scrollable),
    );
    final scrollOffsetBefore =
        tester.state<ScrollableState>(sheetScrollable).position.pixels;

    final gesture = await tester.startGesture(tester.getCenter(canvasFinder));
    await tester.pump();

    final singleChildScrollView = tester.widget<SingleChildScrollView>(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(SingleChildScrollView),
      ),
    );
    expect(singleChildScrollView.physics, isA<NeverScrollableScrollPhysics>());

    await gesture.moveBy(const Offset(0, -50));
    await tester.pump();

    final scrollOffsetDuring =
        tester.state<ScrollableState>(sheetScrollable).position.pixels;
    expect(scrollOffsetDuring, equals(scrollOffsetBefore));

    await gesture.up();
    await tester.pumpAndSettle();

    final scrollOffsetAfter =
        tester.state<ScrollableState>(sheetScrollable).position.pixels;
    expect(scrollOffsetAfter, equals(scrollOffsetBefore));

    // tap close button to dismiss without recording writingPracticeCalls
    final closeButtonFinder =
        find.byKey(const Key('alphabet_sheet_close_button'));
    await tester.ensureVisible(closeButtonFinder);
    await tester.pumpAndSettle();
    await tester.tap(closeButtonFinder);
    await tester.pumpAndSettle();

    expect(mockRepo.writingPracticeCalls, isEmpty);
    expect(tester.takeException(), isNull);

    // switch to 'Samohlásky (32)', open 'ะ', assert same modal polish and zero overflow, and close cleanly
    await tester.tap(find.text('Samohlásky (32)'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ะ'));
    await tester.pumpAndSettle();

    expect(
        find.byKey(const Key('alphabet_sheet_close_button')), findsOneWidget);
    expect(find.text('Zmazať'), findsOneWidget);
    expect(find.text('Skontrolovať'), findsOneWidget);
    expect(find.text('Obkresľovanie znakov'), findsNothing);
    expect(find.text('Preskočiť'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('alphabet_sheet_close_button')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(mockRepo.writingPracticeCalls, isEmpty);
  });
}
