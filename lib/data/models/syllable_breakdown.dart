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
}
