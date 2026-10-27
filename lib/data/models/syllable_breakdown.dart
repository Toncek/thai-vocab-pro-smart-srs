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
  String get vowelExplanation => isImplicitVowel ? (vowelPattern.contains("'o'") ? "skryté 'o'" : "skryté 'a'") : "";

  String _extractChar(String s) {
    if (s.isEmpty) return '';
    if (s.startsWith("(implicit 'a')") || s.startsWith("(implicit 'o')")) {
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
    if (s.startsWith("(implicit 'a')") || s.startsWith("(implicit 'o')")) {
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
