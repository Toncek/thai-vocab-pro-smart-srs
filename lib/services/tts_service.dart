import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

final ttsServiceProvider = Provider<TtsService>((ref) {
  return TtsService();
});

class TtsService {
  final FlutterTts _flutterTts = FlutterTts();
  bool _isInitialized = false;

  TtsService() {
    _initTts();
  }

  Future<void> _initTts() async {
    try {
      await _flutterTts.setLanguage('th-TH');
      await _flutterTts.setSpeechRate(0.4);
      _isInitialized = true;
    } catch (e, st) {
      debugPrint('Failed to initialize TTS: $e\n$st');
    }
  }

  Future<bool> isLanguageAvailable(String lang) async {
    return (await _flutterTts.isLanguageAvailable(lang)) as bool? ?? false;
  }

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
      debugPrint('Error playing TTS: $e\n$st');
    }
  }

  Future<void> stop() async {
    try {
      await _flutterTts.stop();
    } catch (e, st) {
      debugPrint('Error stopping TTS: $e\n$st');
    }
  }
}
