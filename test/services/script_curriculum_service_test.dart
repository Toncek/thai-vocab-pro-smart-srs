import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/data/models/script_element.dart';
import 'package:thajcina/services/script_curriculum_service.dart';

void main() {
  group('ScriptCurriculumService', () {
    late ScriptCurriculumService service;

    setUp(() {
      service = ScriptCurriculumService();
    });

    test('getUnlockedStageForChapter returns correct stage', () {
      expect(service.getUnlockedStageForChapter(1, {}), 1);
      expect(service.getUnlockedStageForChapter(5, {}), 1);
      expect(service.getUnlockedStageForChapter(6, {}), 2);
      expect(service.getUnlockedStageForChapter(15, {}), 2);
      expect(service.getUnlockedStageForChapter(16, {}), 3);
      expect(service.getUnlockedStageForChapter(30, {}), 3);
      expect(service.getUnlockedStageForChapter(31, {}), 4);
      expect(service.getUnlockedStageForChapter(80, {}), 4);
    });

    test('getConfusablePairsForPractice returns correct pairs', () {
      final pairs = service.getConfusablePairsForPractice(['บ']);
      expect(pairs.contains('บ'), true);
      expect(pairs.contains('ป'), true);
      expect(pairs.contains('ษ'), true);
      expect(pairs.contains('ด'), false);
    });

    test('stageForElement correctly resolves stage for consonants, vowels and overrides', () {
      // Consonants
      expect(ScriptCurriculumService.stageForElement('ก'), 1);
      expect(ScriptCurriculumService.stageForElement('ข'), 2);
      expect(ScriptCurriculumService.stageForElement('ฉ'), 3);
      expect(ScriptCurriculumService.stageForElement('ฃ'), 4);

      // Vowels
      expect(ScriptCurriculumService.stageForElement('ะ'), 1);
      expect(ScriptCurriculumService.stageForElement('ั'), 2);
      expect(ScriptCurriculumService.stageForElement('เา'), 3);
      expect(ScriptCurriculumService.stageForElement('ํ'), 4);

      // Unknown char fallback
      expect(ScriptCurriculumService.stageForElement('unknown_char'), 1);

      // Custom curriculum override
      final customCurriculum = ScriptCurriculum(
        consonants: [
          ScriptConsonant(
            char: 'ก',
            name: 'ก ไก่',
            meaning: '',
            consonantClass: 'mid',
            initial: 'k',
            finalSound: 'k',
            hint: '',
            explanation: '',
            freq: 100,
            obecStage: 4,
          ),
        ],
        vowels: [
          ScriptVowel(
            char: 'ะ',
            name: 'sara a',
            type: 'short',
            transcription: 'a',
            explanation: '',
            freq: 100,
            obecStage: 3,
          ),
        ],
        scriptModules: [],
      );

      expect(ScriptCurriculumService.stageForElement('ก', curriculum: customCurriculum), 4);
      expect(ScriptCurriculumService.stageForElement('ะ', curriculum: customCurriculum), 3);
    });

    test('getFallbackCurriculum provides valid obecStage 1..4 for all elements', () {
      final fallback = ScriptCurriculumService.getFallbackCurriculum();

      expect(fallback.consonants, isNotEmpty);
      expect(fallback.vowels, isNotEmpty);

      for (final cons in fallback.consonants) {
        expect(cons.obecStage, inInclusiveRange(1, 4),
            reason: 'Consonant ${cons.char} obecStage out of range');
      }

      for (final vow in fallback.vowels) {
        expect(vow.obecStage, inInclusiveRange(1, 4),
            reason: 'Vowel ${vow.char} obecStage out of range');
      }

      expect(fallback.consonants.firstWhere((c) => c.char == 'ก').obecStage, 1);
      expect(fallback.consonants.firstWhere((c) => c.char == 'ข').obecStage, 2);
      expect(fallback.consonants.firstWhere((c) => c.char == 'ฉ').obecStage, 3);
      expect(fallback.consonants.firstWhere((c) => c.char == 'ฃ').obecStage, 4);
    });

    test('ScriptConsonant.localizedAnchorMeaning resolves sk, cs, and en correctly', () {
      final cons = ScriptConsonant(
        char: 'ก',
        name: 'ก ไก่ (ko kai)',
        meaning: 'fallback meaning',
        consonantClass: 'mid',
        initial: 'k',
        finalSound: 'k',
        hint: '',
        explanation: '',
        freq: 100,
        anchorWordTh: 'ไก่',
        anchorMeaningSk: 'Kura',
        anchorMeaningCs: 'Kuře',
        anchorMeaningEn: 'Chicken',
      );

      expect(cons.localizedAnchorMeaning('en'), 'Chicken');
      expect(cons.localizedAnchorMeaning('sk'), 'Kura');
      expect(cons.localizedAnchorMeaning('cs'), 'Kuře');
      expect(cons.localizedAnchorMeaning('cz'), 'Kuře');

      // Fallback when specific language is missing
      final consNoEn = ScriptConsonant(
        char: 'ข',
        name: 'ข ไข่',
        meaning: 'fallback egg',
        consonantClass: 'high',
        initial: 'kh',
        finalSound: 'k',
        hint: '',
        explanation: '',
        freq: 90,
        anchorWordTh: 'ไข่',
        anchorMeaningSk: 'Vajce',
        anchorMeaningCs: '',
      );
      expect(consNoEn.localizedAnchorMeaning('en'), 'Vajce');
    });

    test('assets/script_curriculum.json has all 44 consonants & 32 vowels with obecStage 1..4, valid anchor meanings, and no Thai anchorEmoji', () {
      final file = File('assets/script_curriculum.json');
      expect(file.existsSync(), isTrue, reason: 'assets/script_curriculum.json must exist');

      final jsonMap = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final consonants = (jsonMap['consonants'] as List<dynamic>).cast<Map<String, dynamic>>();
      final vowels = (jsonMap['vowels'] as List<dynamic>).cast<Map<String, dynamic>>();

      expect(consonants.length, 44, reason: 'Must contain exactly 44 consonants');
      expect(vowels.length, 32, reason: 'Must contain exactly 32 vowels');

      final thaiCharRegex = RegExp(r'[\u0E00-\u0E7F]');

      for (final cons in consonants) {
        final char = cons['char'] as String;
        final stage = cons['obecStage'] as int?;
        expect(stage, isNotNull, reason: 'Consonant $char must have obecStage');
        expect(stage!, inInclusiveRange(1, 4), reason: 'Consonant $char obecStage must be 1..4');

        final en = cons['anchorMeaningEn'] as String?;
        final sk = cons['anchorMeaningSk'] as String?;
        final cs = cons['anchorMeaningCs'] as String?;

        expect(en, isNotNull, reason: 'Consonant $char must have anchorMeaningEn');
        expect(en!.trim(), isNotEmpty, reason: 'Consonant $char anchorMeaningEn must not be empty');

        expect(sk, isNotNull, reason: 'Consonant $char must have anchorMeaningSk');
        expect(sk!.trim(), isNotEmpty, reason: 'Consonant $char anchorMeaningSk must not be empty');

        expect(cs, isNotNull, reason: 'Consonant $char must have anchorMeaningCs');
        expect(cs!.trim(), isNotEmpty, reason: 'Consonant $char anchorMeaningCs must not be empty');

        final emoji = cons['anchorEmoji'] as String? ?? '';
        expect(thaiCharRegex.hasMatch(emoji), isFalse,
            reason: 'Consonant $char anchorEmoji "$emoji" must not contain Thai script characters');
      }

      for (final vow in vowels) {
        final char = vow['char'] as String;
        final stage = vow['obecStage'] as int?;
        expect(stage, isNotNull, reason: 'Vowel $char must have obecStage');
        expect(stage!, inInclusiveRange(1, 4), reason: 'Vowel $char obecStage must be 1..4');
      }
    });
  });
}
