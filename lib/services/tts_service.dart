import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

final ttsServiceProvider = Provider<TtsService>((ref) {
  return TtsService();
});

class TtsService {
  final FlutterTts _flutterTts = FlutterTts();
  bool _isInitialized = false;
  Completer<void>? _initCompleter;

  TtsService() {
    initTts();
  }

  Future<void> initTts() async {
    if (_isInitialized) return;
    if (_initCompleter != null) return _initCompleter!.future;

    final completer = Completer<void>();
    _initCompleter = completer;

    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        try {
          final dynamic engines = await _flutterTts.getEngines;
          if (engines is List && engines.contains('com.google.android.tts')) {
            await _flutterTts.setEngine('com.google.android.tts');
          }
        } catch (e) {
          debugPrint('TTS engine query error: $e');
        }
      }

      // Try preferred language code first, fallback if unavailable
      bool langSet = false;
      for (final lang in ['th-TH', 'th_TH', 'th']) {
        try {
          final res = await _flutterTts.setLanguage(lang);
          if (res == 1 || res == true) {
            langSet = true;
            break;
          }
        } catch (_) {}
      }
      if (!langSet) {
        try {
          await _flutterTts.setLanguage('th-TH');
        } catch (_) {}
      }

      await _flutterTts.setSpeechRate(0.4);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);
      await _flutterTts.awaitSpeakCompletion(true);

      if (defaultTargetPlatform == TargetPlatform.iOS) {
        try {
          await _flutterTts.setIosAudioCategory(
            IosTextToSpeechAudioCategory.ambient,
            [
              IosTextToSpeechAudioCategoryOptions.allowBluetooth,
              IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
              IosTextToSpeechAudioCategoryOptions.mixWithOthers,
              IosTextToSpeechAudioCategoryOptions.defaultToSpeaker,
            ],
          );
        } catch (e) {
          debugPrint('iOS audio category setup error: $e');
        }
      }

      _isInitialized = true;
      completer.complete();
    } catch (e, st) {
      debugPrint('Failed to initialize TTS: $e\n$st');
      completer.complete();
    } finally {
      _initCompleter = null;
    }
  }

  Future<bool> isLanguageAvailable(String lang) async {
    try {
      return (await _flutterTts.isLanguageAvailable(lang)) as bool? ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<dynamic> speak(String text, {double rate = 1.0}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;

    if (!_isInitialized) {
      await initTts();
    }

    try {
      await _flutterTts.stop();
      // 0.4 is the baseline normal rate for th-TH in flutter_tts
      await _flutterTts.setSpeechRate(0.4 * rate);
      final dynamic res = await _flutterTts.speak(trimmed);
      return res == 1 || res == true;
    } catch (e, st) {
      debugPrint('Error playing TTS: $e\n$st');
      return false;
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
