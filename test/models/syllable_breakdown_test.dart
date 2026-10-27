import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/data/models/syllable_breakdown.dart';

void main() {
  group('SyllableBreakdown', () {
    test('extracts char and phonetic correctly from initial_consonant', () {
      final breakdown = SyllableBreakdown(
        rawSyllable: 'ศูน',
        initialConsonant: 'ศ (s)',
        vowelPattern: 'ู (ú)',
        finalConsonant: 'น (n)',
        toneMark: '',
        transcribedSyllable: 'sún',
      );

      expect(breakdown.initialConsonantChar, 'ศ');
      expect(breakdown.initialConsonantPhonetic, 's');
      expect(breakdown.vowelPatternChar, 'ู');
      expect(breakdown.vowelPatternPhonetic, 'ú');
      expect(breakdown.finalConsonantChar, 'น');
      expect(breakdown.finalConsonantPhonetic, 'n');
    });

    test('extracts implicit a', () {
      final breakdown = SyllableBreakdown(
        rawSyllable: 'ส',
        initialConsonant: 'ส (s)',
        vowelPattern: "(implicit 'a') (a)",
        finalConsonant: '',
        toneMark: '',
        transcribedSyllable: 'sa',
      );

      expect(breakdown.vowelPatternChar, "");
      expect(breakdown.isImplicitVowel, true);
      expect(breakdown.vowelExplanation, "skryté 'a'");
    });

    test('handles silent karant correctly', () {
      final breakdown = SyllableBreakdown(
        rawSyllable: 'ย์',
        initialConsonant: 'ย (j)',
        vowelPattern: "(implicit 'a') (a)",
        finalConsonant: '',
        toneMark: '์',
        transcribedSyllable: 'ja',
      );

      expect(breakdown.isKarant, true);
      expect(breakdown.isSilent, true);
      expect(breakdown.isImplicitVowel, false);
      expect(breakdown.vowelExplanation, "");
    });
  });
}
