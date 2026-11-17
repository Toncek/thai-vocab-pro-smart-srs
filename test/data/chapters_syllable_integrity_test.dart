import 'dart:convert';
import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/word_extension.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/widgets/games/syllable_lego_game.dart';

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

  group('Chapter Syllable Integrity Tests', () {
    test('Zero PUA characters exist across all 80 chapter JSON files', () {
      final puaRegex = RegExp(r'[\uF700-\uF71F]');
      for (int i = 1; i <= 80; i++) {
        final path =
            'assets/chapters/chapter_${i.toString().padLeft(2, '0')}.json';
        final file = File(path);
        expect(file.existsSync(), isTrue, reason: 'File $path must exist');
        final content = file.readAsStringSync();
        final matches = puaRegex.allMatches(content).toList();
        expect(matches.isEmpty, isTrue,
            reason:
                'Found ${matches.length} PUA codepoints in $path: ${matches.map((m) => '\\u${m.group(0)!.codeUnitAt(0).toRadixString(16).toUpperCase()}').toList()}');
      }
    });

    test('เปรี้ยว breakdown is correctly structured in chapter 5 and 16', () {
      for (final chNum in [5, 16]) {
        final path =
            'assets/chapters/chapter_${chNum.toString().padLeft(2, '0')}.json';
        final jsonMap =
            jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
        final words = jsonMap['words'] as List<dynamic>;
        final wordMap = words.firstWhere(
          (w) => w['id'] == (chNum == 5 ? 'w_5_9' : 'w_16_5'),
        ) as Map<String, dynamic>;

        expect(wordMap['th'], equals('เปรี้ยว'));
        final syllables = wordMap['syllables'] as List<dynamic>;
        expect(syllables.length, equals(1));
        final s = syllables.first as Map<String, dynamic>;
        expect(s['raw_syllable'], equals('เปรี้ยว'));
        expect(s['initial_consonant'], equals('ปร (pr)'));
        expect(s['vowel_pattern'], equals('เีย (ía)'));
        expect(s['final_consonant'], equals('ว (u)'));
        expect(s['tone_mark'], equals('้'));
        expect(s['transcribed_syllable'], equals('príau'));
      }
    });

    test(
        'Constructive syllable assembly matches target raw syllable across all 80 chapters',
        () {
      for (int i = 1; i <= 80; i++) {
        final path =
            'assets/chapters/chapter_${i.toString().padLeft(2, '0')}.json';
        final jsonMap =
            jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
        final wordsList = jsonMap['words'] as List<dynamic>;

        for (final w in wordsList) {
          final wordMap = w as Map<String, dynamic>;
          final word = Word(
            id: int.tryParse(
                    (wordMap['id'] as String).replaceAll(RegExp(r'[^0-9]'), '')) ??
                1,
            chapterId: i,
            th: wordMap['th'] as String,
            cz: wordMap['cz'] as String? ?? '',
            sk: wordMap['sk'] as String? ?? '',
            czph: wordMap['czph'] as String? ?? '',
            skph: (wordMap['skph'] ?? wordMap['czph'] ?? '') as String,
            en: wordMap['en'] as String? ?? '',
            syllablesJson: jsonEncode(wordMap['syllables']),
          );

          final parsed = word.parsedSyllables;
          for (final s in parsed) {
            final normalizedRaw =
                s.rawSyllable.replaceAll('\u0E4D\u0E32', '\u0E33');
            final needsLoanKarantTarget =
                const {'ร์ฟ', 'ล์ก', 'ร์ด', 'ร์ต', 'ใ'}.contains(normalizedRaw);
            final assembled = SyllableLegoGame.assembleSyllableFromSlots(
              initial: s.initialConsonantChar,
              vowel: s.vowelPatternChar,
              tone: s.toneMark,
              finalConsonant: s.finalConsonantChar,
              targetSyllable: needsLoanKarantTarget ? s : null,
            ).replaceAll('\u0E4D\u0E32', '\u0E33');
            expect(
              assembled,
              equals(normalizedRaw),
              reason:
                  'Constructive assembly mismatch in $path word ${wordMap['id']} (${wordMap['th']}): '
                  'got "$assembled" but expected "${s.rawSyllable}" (init: "${s.initialConsonantChar}", '
                  'vow: "${s.vowelPatternChar}", tone: "${s.toneMark}", fin: "${s.finalConsonantChar}")',
            );
          }
        }
      }
    });

    test(
        'SyllableLegoGame.assembleSyllableFromSlots correctly places karant after fin',
        () {
      // Direct test of the assembler rule: karant goes after fin
      final beer = SyllableLegoGame.assembleSyllableFromSlots(
        initial: 'บ',
        vowel: 'เีย',
        tone: '์',
        finalConsonant: 'ร',
      );
      expect(beer, equals('เบียร์'));

      final card = SyllableLegoGame.assembleSyllableFromSlots(
        initial: 'ก',
        vowel: 'า',
        tone: '์',
        finalConsonant: 'ร',
      );
      expect(card, equals('การ์'));

      final priau = SyllableLegoGame.assembleSyllableFromSlots(
        initial: 'ปร',
        vowel: 'เีย',
        tone: '้',
        finalConsonant: 'ว',
      );
      expect(priau, equals('เปรี้ยว'));
    });
  });

  group('SyllableLegoGame Widget Tests', () {
    testWidgets(
        'SyllableLegoGame solves w_5_9 (เปรี้ยว) at 360x640 with cluster and tone',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final file = File('assets/chapters/chapter_05.json');
      final chapterJson =
          jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final wordsList = chapterJson['words'] as List<dynamic>;
      final rawWord =
          wordsList.firstWhere((w) => w['id'] == 'w_5_9') as Map<String, dynamic>;

      final word = Word(
        id: 5009,
        chapterId: 5,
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

      // Expect 5 horizontal boxes (เ, ป, ร, ย, ว) + 2 extra UP boxes (ี, ้) aligned over ร
      final vowLeftRect = tester.getRect(find.byKey(const Key('slot_vowel')));
      final init1Rect = tester.getRect(find.byKey(const Key('slot_initial')));
      final init2Rect = tester.getRect(find.byKey(const Key('slot_initial_2')));
      final vowTopRect = tester.getRect(find.byKey(const Key('slot_vowel_2')));
      final toneRect = tester.getRect(find.byKey(const Key('slot_tone')));
      final vowRightRect = tester.getRect(find.byKey(const Key('slot_vowel_3')));
      final finRect = tester.getRect(find.byKey(const Key('slot_final')));

      // Horizontal left-to-right alignment on base row
      expect(vowLeftRect.left, lessThan(init1Rect.left));
      expect(init1Rect.left, lessThan(init2Rect.left));
      expect(init2Rect.left, lessThan(vowRightRect.left));
      expect(vowRightRect.left, lessThan(finRect.left));
      expect((vowLeftRect.top - init2Rect.top).abs(), lessThan(1.0));
      expect((vowRightRect.top - init2Rect.top).abs(), lessThan(1.0));
      expect((finRect.top - init2Rect.top).abs(), lessThan(1.0));

      // 2 UP boxes aligned vertically directly above second initial consonant (ร)
      expect(toneRect.top, lessThan(vowTopRect.top));
      expect(vowTopRect.top, lessThan(init2Rect.top));
      expect((toneRect.center.dx - init2Rect.center.dx).abs(), lessThan(1.0));
      expect((vowTopRect.center.dx - init2Rect.center.dx).abs(), lessThan(1.0));

      // Tap all 7 individual character pieces for เปรี้ยว: เ, ป, ร, ี, ้, ย, ว
      for (final ch in ['เ', 'ป', 'ร', 'ี', '้', 'ย', 'ว']) {
        final pieceFinder = find.byKey(Key('piece_$ch'));
        await tester.ensureVisible(pieceFinder);
        await tester.tap(pieceFinder);
        await tester.pump();
      }

      // Submit
      final checkBtn = find.text('Skontrolovať');
      await tester.ensureVisible(checkBtn);
      await tester.tap(checkBtn);
      await tester.pump();

      // Sakot Kham animation steps
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump(const Duration(milliseconds: 900));
      await tester.pumpAndSettle();

      expect(answered, isTrue);
    });

    testWidgets(
        'SyllableLegoGame solves w_4_13 (ยาย) with shared piece ย at 360x640',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final file = File('assets/chapters/chapter_04.json');
      final chapterJson =
          jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final wordsList = chapterJson['words'] as List<dynamic>;
      final rawWord =
          wordsList.firstWhere((w) => w['id'] == 'w_4_13') as Map<String, dynamic>;

      final word = Word(
        id: 4013,
        chapterId: 4,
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

      expect(find.byKey(const Key('slot_initial')), findsOneWidget);
      expect(find.byKey(const Key('slot_vowel')), findsOneWidget);
      expect(find.byKey(const Key('slot_final')), findsOneWidget);
      expect(find.byKey(const Key('slot_tone')), findsNothing);

      // Verify that both occurrences of ย are available with distinct keys
      final firstYFinder = find.byKey(const Key('piece_ย'));
      final dupYFinder = find.byKey(const Key('piece_ย_dup_1'));
      expect(firstYFinder, findsOneWidget);
      expect(dupYFinder, findsOneWidget);

      // Tap first piece_ย (goes into initial slot)
      await tester.ensureVisible(firstYFinder);
      await tester.tap(firstYFinder);
      await tester.pump();

      // Tap piece_า (goes into vowel slot)
      final vowFinder = find.byKey(const Key('piece_า'));
      await tester.ensureVisible(vowFinder);
      await tester.tap(vowFinder);
      await tester.pump();

      // Now tap remaining duplicate piece_ย (now rendered as piece_ย since only 1 remains in available)
      final remainingYFinder = find.byKey(const Key('piece_ย'));
      await tester.ensureVisible(remainingYFinder);
      await tester.tap(remainingYFinder);
      await tester.pump();

      // Submit
      final checkBtn = find.text('Skontrolovať');
      await tester.ensureVisible(checkBtn);
      await tester.tap(checkBtn);
      await tester.pump();

      // Sakot Kham animation steps (no tone slot)
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump(const Duration(milliseconds: 900));
      await tester.pumpAndSettle();

      expect(answered, isTrue);
    });
  });
}
