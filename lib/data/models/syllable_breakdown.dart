import 'package:thajcina/utils/language_helper.dart';

class SyllableBreakdown {
  final String rawSyllable;
  final String initialConsonant;
  final String vowelPattern;
  final String finalConsonant;
  final String toneMark;
  final String transcribedSyllable;

  SyllableBreakdown({
    required this.rawSyllable,
    required this.initialConsonant,
    required this.vowelPattern,
    required this.finalConsonant,
    required this.toneMark,
    required this.transcribedSyllable,
  });

  factory SyllableBreakdown.fromJson(Map<String, dynamic> json) {
    return SyllableBreakdown(
      rawSyllable: json['raw_syllable'] as String? ?? '',
      initialConsonant: json['initial_consonant'] as String? ?? '',
      vowelPattern: json['vowel_pattern'] as String? ?? '',
      finalConsonant: json['final_consonant'] as String? ?? '',
      toneMark: json['tone_mark'] as String? ?? '',
      transcribedSyllable: json['transcribed_syllable'] as String? ?? '',
    );
  }

  String get initialConsonantChar => _extractChar(initialConsonant);
  String get initialConsonantPhonetic => _extractPhonetic(initialConsonant);

  String get finalConsonantChar => _extractChar(finalConsonant);
  String get finalConsonantPhonetic => _extractPhonetic(finalConsonant);

  String get vowelPatternChar => _extractChar(vowelPattern);
  String get vowelPatternPhonetic => _extractPhonetic(vowelPattern);

  bool get isKarant => toneMark == '์' || rawSyllable.contains('์');
  bool get isSilent => isKarant;

  bool get isImplicitVowel => !isSilent && vowelPattern.startsWith("(implicit");
  String get vowelExplanation => isImplicitVowel
      ? (vowelPattern.contains("'o'") ? "skryté 'o'" : "skryté 'a'")
      : "";

  String transcribedFor(String lang) =>
      AppTexts.isEnglish(lang) || lang == 'th'
          ? AppTexts.toEnglishPhonetic(transcribedSyllable)
          : transcribedSyllable;

  String localizedVowelExplanation(String lang) {
    if (isImplicitVowel && (AppTexts.isEnglish(lang) || lang == 'th')) {
      return vowelPattern.contains("'o'") ? "implicit 'o'" : "implicit 'a'";
    }
    return vowelExplanation;
  }

  bool get isLiveSyllable {
    // Ends in stop sound k/p/t -> Kham Taai
    const stopFinals = [
      'ก',
      'ข',
      'ค',
      'บ',
      'ป',
      'พ',
      'ด',
      'จ',
      'ต',
      'ถ',
      'ท',
      'ส',
      'ศ',
      'ษ'
    ];
    final finalChar = finalConsonantChar;
    if (stopFinals.contains(finalChar)) return false;

    // Ends in sonorant -> Kham Pen
    const sonorantFinals = ['ม', 'น', 'ง', 'ย', 'ว', 'ณ', 'ญ', 'ร', 'ล', 'ฬ'];
    if (sonorantFinals.contains(finalChar)) return true;

    // No final consonant. Depends on vowel length.
    if (finalChar.isEmpty) {
      // We do a simple heuristic if it's not a short open vowel.
      // Or we can check if it's a short open vowel: -ะ, -ิ, -ึ, -ุ, เ-ะ, แ-ะ, โ-ะ, เ-าะ, เ-อะ, เอียะ, เอือะ, อัวะ
      const shortVowels = [
        'ะ',
        'ิ',
        'ึ',
        'ุ',
        'เ-ะ',
        'แ-ะ',
        'โ-ะ',
        'เ-าะ',
        'เ-อะ',
        'เอียะ',
        'เอือะ',
        'อัวะ'
      ];
      if (shortVowels.contains(vowelPatternChar)) return false;

      // Compound short am, ai, ai, ao are technically considered sonorant endings (m, y, y, w) in traditional grammar for live/dead rules.
      const specialShort = ['ำ', 'ใ-', 'ไ-', 'เ-า', 'ฤ', 'ฦ'];
      if (specialShort.contains(vowelPatternChar)) return true;

      return true; // Assume long vowel open syllable
    }

    return true; // Fallback to live
  }

  String get vowelSpatialZone {
    final v = vowelPatternChar;
    if (['เ-', 'แ-', 'ไ-', 'ใ-', 'โ-'].contains(v)) {
      return 'left';
    }
    if (['-า', 'า', '-ะ', 'ะ', '-ำ', 'ำ'].contains(v)) {
      return 'right';
    }
    if (['-ิ', 'ิ', '-ี', 'ี', '-ึ', 'ึ', '-ื', 'ื', '-ั', 'ั'].contains(v)) {
      return 'top';
    }
    if (['-ุ', 'ุ', '-ู', 'ู'].contains(v)) {
      return 'bottom';
    }
    return 'compound';
  }

  String _extractChar(String s) {
    if (s.isEmpty) return '';
    if (s.startsWith("(implicit")) {
      return '';
    }
    final match = RegExp(r'^([^\s(]+)').firstMatch(s);
    if (match != null) {
      return match.group(1) ?? '';
    }
    return s; // Fallback
  }

  String _extractPhonetic(String s) {
    if (s.isEmpty) return '';
    if (s.startsWith("(implicit vowel)") || s.startsWith("(implicit 'o')")) {
      final match = RegExp(r'\)\s*\((.*?)\)').firstMatch(s);
      if (match != null) {
        return match.group(1) ?? '';
      }
    }
    final match = RegExp(r'\((.*?)\)').firstMatch(s);
    if (match != null) {
      return match.group(1) ?? '';
    }
    return '';
  }
}
