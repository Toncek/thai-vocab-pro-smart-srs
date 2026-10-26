import 'dart:io';

void main() {
  var file = File('test/models/syllable_breakdown_test.dart');
  var contents = file.readAsStringSync();

  contents = contents.replaceFirst(
    '''
      expect(breakdown.vowelPatternChar, "(implicit 'a')");
      expect(breakdown.vowelPatternPhonetic, 'a');
''',
    '''
      expect(breakdown.vowelPatternChar, "");
      expect(breakdown.isImplicitVowel, true);
      expect(breakdown.vowelExplanation, "skryté 'a'");
'''
  );

  file.writeAsStringSync(contents);
}
