import 'dart:io';

void main() {
  var file = File('lib/ui/widgets/syllable_xray_widget.dart');
  var contents = file.readAsStringSync();

  contents = contents.replaceFirst(
    '''
          RichText(
            text: TextSpan(
              style: GoogleFonts.sarabun(fontSize: 22, height: 1.5),
              children: [
                if (s.initialConsonant.isNotEmpty)
                  TextSpan(text: _extractChar(s.initialConsonant), style: const TextStyle(color: Colors.blue)),
                if (s.vowelPattern.isNotEmpty)
                  TextSpan(text: _extractChar(s.vowelPattern), style: const TextStyle(color: Colors.orange)),
                if (s.finalConsonant.isNotEmpty)
                  TextSpan(text: _extractChar(s.finalConsonant), style: const TextStyle(color: Colors.green)),
                if (s.toneMark.isNotEmpty)
                  TextSpan(text: s.toneMark, style: const TextStyle(color: Colors.purple)),
              ],
            ),
          ),
''',
    '''
          RichText(
            text: TextSpan(
              style: GoogleFonts.sarabun(fontSize: 22, height: 1.5),
              children: [
                if (s.initialConsonantChar.isNotEmpty)
                  TextSpan(text: s.initialConsonantChar, style: const TextStyle(color: Colors.blue)),
                if (s.vowelPatternChar.isNotEmpty)
                  TextSpan(text: s.vowelPatternChar, style: const TextStyle(color: Colors.orange)),
                if (s.finalConsonantChar.isNotEmpty)
                  TextSpan(text: s.finalConsonantChar, style: const TextStyle(color: Colors.green)),
                if (s.toneMark.isNotEmpty)
                  TextSpan(text: s.toneMark, style: const TextStyle(color: Colors.purple)),
              ],
            ),
          ),
          if (s.isImplicitVowel) ...[
            const SizedBox(height: 2),
            Text(s.vowelExplanation, style: const TextStyle(fontSize: 12, color: Colors.orange, fontStyle: FontStyle.italic)),
          ],
'''
  );

  // also need to change _extractChar to use properties directly because we already have them in SyllableBreakdown
  contents = contents.replaceFirst(
    '  String _extractChar(String part) {\n    if (part.contains(\'(\')) {\n      return part.split(\' \').first;\n    }\n    return part;\n  }',
    ''
  );

  file.writeAsStringSync(contents);
}
