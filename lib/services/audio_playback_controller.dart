import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'dart:async';
import 'package:flutter/foundation.dart';

final audioPlaybackControllerProvider = Provider<AudioPlaybackController>((ref) {
  final controller = AudioPlaybackController();
  ref.onDispose(() {
    controller.dispose();
  });
  return controller;
});

class AudioPlaybackController {
  final AudioPlayer _audioPlayer;
  bool _isPlaying = false;
  bool _shouldStop = false;
  int _currentPlayId = 0;

  AudioPlaybackController({AudioPlayer? player}) : _audioPlayer = player ?? AudioPlayer();

  Future<void> play(String assetPath, {
    double tempo = 1.0,
    int loopCount = 1,
    Duration pauseInterval = const Duration(milliseconds: 500),
  }) async {
    _shouldStop = false;
    _isPlaying = true;
    _currentPlayId++;
    final int playId = _currentPlayId;

    try {
      await _audioPlayer.setAsset(assetPath);
      // setSpeed explicitly preserves pitch in just_audio by default via platform implementation
      // Just audio platform interfaces support pitch preservation when adjusting speed
      await _audioPlayer.setSpeed(tempo);

      for (int i = 0; i < loopCount; i++) {
        if (_shouldStop || _currentPlayId != playId) break;
        
        await _audioPlayer.seek(Duration.zero);
        await _audioPlayer.play();
        
        if (i < loopCount - 1 && !_shouldStop && _currentPlayId == playId) {
          await Future.delayed(pauseInterval);
        }
      }
    } catch (e, st) {
      debugPrint('Error during audio playback: $e\n$st');
    } finally {
      if (_currentPlayId == playId) {
        _isPlaying = false;
        await _audioPlayer.stop();
      }
    }
  }

  Future<void> stop() async {
    _shouldStop = true;
    _isPlaying = false;
    _currentPlayId++;
    await _audioPlayer.stop();
  }

  bool get isPlaying => _isPlaying;
  
  void dispose() {
    _audioPlayer.dispose();
  }
}
