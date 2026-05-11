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
      if (kDebugMode) {
        debugPrint('Failed to initialize TTS: $e\n$st');
      }
    }
  }

  Future<void> speak(String text) async {
    if (text.isEmpty) return;

    if (!_isInitialized) {
      await _initTts();
    }

    try {
      await _flutterTts.speak(text);
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('Error playing TTS: $e\n$st');
      }
    }
  }
}
