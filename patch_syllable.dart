import 'dart:io';

void main() {
  var file = File('lib/data/models/syllable_breakdown.dart');
  var contents = file.readAsStringSync();

  contents = contents.replaceFirst(
    'return s.split(\') \').first + \')\';',
    'return \'\';'
  );

  contents = contents.replaceFirst(
    'String get vowelPatternPhonetic => _extractPhonetic(vowelPattern);',
    'String get vowelPatternPhonetic => _extractPhonetic(vowelPattern);\n\n  bool get isImplicitVowel => vowelPattern.startsWith("(implicit");\n  String get vowelExplanation => isImplicitVowel ? (vowelPattern.contains("\'o\'") ? "skryté \'o\'" : "skryté \'a\'") : "";'
  );

  file.writeAsStringSync(contents);
}
