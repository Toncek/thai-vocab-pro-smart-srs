import 'dart:io';

void main() {
  var file = File('lib/services/tts_service.dart');
  var contents = file.readAsStringSync();

  contents = contents.replaceFirst(
    '''
  Future<void> speak(String text) async {
    if (text.isEmpty) return;

    if (!_isInitialized) {
      await _initTts();
    }

    try {
      await _flutterTts.speak(text);
    } catch (e, st) {
      debugPrint('Error playing TTS: \$e\\n\$st');
    }
  }
''',
    '''
  Future<void> speak(String text, {double rate = 1.0}) async {
    if (text.isEmpty) return;

    if (!_isInitialized) {
      await _initTts();
    }

    try {
      // 0.4 is the baseline normal rate for th-TH in flutter_tts
      await _flutterTts.setSpeechRate(0.4 * rate);
      await _flutterTts.speak(text);
    } catch (e, st) {
      debugPrint('Error playing TTS: \$e\\n\$st');
    }
  }
'''
  );

  file.writeAsStringSync(contents);
}
