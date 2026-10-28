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

    test('isLiveSyllable handles Kham Taai (dead)', () {
      final breakdown = SyllableBreakdown(
        rawSyllable: 'รัก',
        initialConsonant: 'ร (r)',
        vowelPattern: 'ั (a)',
        finalConsonant: 'ก (k)',
        toneMark: '',
        transcribedSyllable: 'rak',
      );
      expect(breakdown.isLiveSyllable, false);
    });

    test('isLiveSyllable handles Kham Pen (live)', () {
      final breakdown = SyllableBreakdown(
        rawSyllable: 'มา',
        initialConsonant: 'ม (m)',
        vowelPattern: 'า (a)',
        finalConsonant: '',
        toneMark: '',
        transcribedSyllable: 'ma',
      );
      expect(breakdown.isLiveSyllable, true);
    });

    test('vowelSpatialZone identifies zone correctly', () {
      final breakdownLeft = SyllableBreakdown(
        rawSyllable: 'เม',
        initialConsonant: 'ม (m)',
        vowelPattern: 'เ-',
        finalConsonant: '',
        toneMark: '',
        transcribedSyllable: 'me',
      );
      expect(breakdownLeft.vowelSpatialZone, 'left');

      final breakdownTop = SyllableBreakdown(
        rawSyllable: 'มิ',
        initialConsonant: 'ม (m)',
        vowelPattern: '-ิ',
        finalConsonant: '',
        toneMark: '',
        transcribedSyllable: 'mi',
      );
      expect(breakdownTop.vowelSpatialZone, 'top');
    });
  });
}
