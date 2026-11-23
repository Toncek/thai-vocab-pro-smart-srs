import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:thajcina/services/app_settings_service.dart';

// ignore: experimental_member_use
class _WavStreamAudioSource extends StreamAudioSource {
  final Uint8List bytes;

  _WavStreamAudioSource(this.bytes);

  @override
  // ignore: experimental_member_use
  Future<StreamAudioResponse> request([int? start, int? end]) async {
    final offset = start ?? 0;
    final limit = end ?? bytes.length;
    final chunk = (offset == 0 && limit == bytes.length)
        ? bytes
        : bytes.sublist(offset, limit.clamp(offset, bytes.length));
    // ignore: experimental_member_use
    return StreamAudioResponse(
      sourceLength: bytes.length,
      contentLength: chunk.length,
      offset: offset,
      stream: Stream.value(chunk),
      contentType: 'audio/wav',
    );
  }
}

class SoundEffectsService {
  final Ref ref;
  AudioPlayer? _player;

  SoundEffectsService(this.ref);

  bool get _soundEnabled =>
      ref.read(appSettingsStateProvider).value?.soundEffectsEnabled ?? true;
  bool get _hapticsEnabled =>
      ref.read(appSettingsStateProvider).value?.hapticsEnabled ?? true;

  Uint8List synthesizeJingleWav(List<double> frequenciesHz,
      {int noteDurationMs = 110}) {
    final int sampleRate = 44100;
    final int channels = 1;
    final int bitDepth = 16;
    final int bytesPerSample = bitDepth ~/ 8;

    final int numSamplesPerNote = (sampleRate * noteDurationMs) ~/ 1000;
    final int totalSamples = numSamplesPerNote * frequenciesHz.length;
    final int dataSize = totalSamples * bytesPerSample;
    final int fileSize = 36 + dataSize;

    final ByteData byteData = ByteData(44 + dataSize);

    // "RIFF" chunk descriptor
    byteData.setUint8(0, 0x52); // R
    byteData.setUint8(1, 0x49); // I
    byteData.setUint8(2, 0x46); // F
    byteData.setUint8(3, 0x46); // F
    byteData.setUint32(4, fileSize, Endian.little);

    // "WAVE" format
    byteData.setUint8(8, 0x57); // W
    byteData.setUint8(9, 0x41); // A
    byteData.setUint8(10, 0x56); // V
    byteData.setUint8(11, 0x45); // E

    // "fmt " subchunk
    byteData.setUint8(12, 0x66); // f
    byteData.setUint8(13, 0x6D); // m
    byteData.setUint8(14, 0x74); // t
    byteData.setUint8(15, 0x20); // ' '
    byteData.setUint32(16, 16, Endian.little); // Subchunk1Size
    byteData.setUint16(20, 1, Endian.little); // AudioFormat (PCM)
    byteData.setUint16(22, channels, Endian.little); // NumChannels
    byteData.setUint32(24, sampleRate, Endian.little); // SampleRate
    byteData.setUint32(
        28, sampleRate * channels * bytesPerSample, Endian.little); // ByteRate
    byteData.setUint16(
        32, channels * bytesPerSample, Endian.little); // BlockAlign
    byteData.setUint16(34, bitDepth, Endian.little); // BitsPerSample

    // "data" subchunk
    byteData.setUint8(36, 0x64); // d
    byteData.setUint8(37, 0x61); // a
    byteData.setUint8(38, 0x74); // t
    byteData.setUint8(39, 0x61); // a
    byteData.setUint32(40, dataSize, Endian.little); // Subchunk2Size

    int offset = 44;
    for (int n = 0; n < frequenciesHz.length; n++) {
      final double freq = frequenciesHz[n];
      for (int i = 0; i < numSamplesPerNote; i++) {
        // Attack / Release envelope
        double envelope = 1.0;
        final double attackTime = 0.1;
        final double releaseTime = 0.2;
        final double progress = i / numSamplesPerNote;

        if (progress < attackTime) {
          envelope = progress / attackTime;
        } else if (progress > (1.0 - releaseTime)) {
          envelope = (1.0 - progress) / releaseTime;
        }

        final double t = i / sampleRate;
        final double raw = 0.78 * math.sin(2 * math.pi * freq * t) +
            0.22 * math.sin(2 * math.pi * (freq * 2) * t);
        final double sample = raw * 0.42 * envelope;

        final int intSample = (sample * 32767).toInt().clamp(-32768, 32767);
        byteData.setInt16(offset, intSample, Endian.little);
        offset += bytesPerSample;
      }
    }

    return byteData.buffer.asUint8List();
  }

  Future<void> _playWav(Uint8List bytes, {SystemSoundType? fallback}) async {
    if (const bool.fromEnvironment('FLUTTER_TEST')) {
      if (fallback != null) {
        try {
          await SystemSound.play(fallback);
        } catch (_) {}
      }
      return;
    }
    try {
      final player = _player ??= AudioPlayer();
      await player.stop();
      await player.setAudioSource(_WavStreamAudioSource(bytes));
      await player.play();
    } catch (_) {
      if (fallback != null) {
        try {
          await SystemSound.play(fallback);
        } catch (_) {}
      }
    }
  }

  void _playNotes(List<double> frequenciesHz,
      {SystemSoundType fallback = SystemSoundType.click}) {
    if (!_soundEnabled) return;
    final wav = synthesizeJingleWav(frequenciesHz);
    final isFlutterTest =
        !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
    if (isFlutterTest) {
      SystemSound.play(fallback);
      return;
    }
    unawaited(_playWav(wav, fallback: fallback));
  }

  void playCorrect({int combo = 1}) {
    final List<double> freqs;
    if (combo <= 1) {
      freqs = const [523.25, 783.99];
    } else if (combo == 2) {
      freqs = const [587.33, 880.0];
    } else if (combo == 3) {
      freqs = const [659.25, 987.77];
    } else if (combo == 4) {
      freqs = const [783.99, 1174.66];
    } else {
      freqs = const [880.0, 1318.51];
    }
    _playNotes(freqs);
    if (_hapticsEnabled) {
      if (combo >= 3) {
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.lightImpact();
      }
    }
  }

  void playWrong() {
    _playNotes(const [220.0, 164.81], fallback: SystemSoundType.alert);
    if (_hapticsEnabled) {
      HapticFeedback.mediumImpact();
    }
  }

  void playVictory() {
    _playNotes(const [523.25, 659.25, 783.99, 1046.50]);
    if (_hapticsEnabled) {
      _triggerCelebratoryHaptics();
    }
  }

  void playComboMilestone() {
    _playNotes(const [659.25, 783.99, 1046.50]);
    if (_hapticsEnabled) {
      HapticFeedback.mediumImpact();
    }
  }

  void playChestOpen() {
    _playNotes(const [523.25, 659.25, 783.99, 1046.50, 1318.51]);
    if (_hapticsEnabled) {
      _triggerCelebratoryHaptics();
    }
  }

  void _triggerCelebratoryHaptics() {
    HapticFeedback.mediumImpact();
    HapticFeedback.mediumImpact();
    HapticFeedback.heavyImpact();
  }

  void dispose() {
    try {
      final player = _player;
      _player = null;
      if (player != null) {
        unawaited(player.dispose().catchError((_) {}));
      }
    } catch (_) {}
  }
}

final soundEffectsServiceProvider = Provider<SoundEffectsService>((ref) {
  final service = SoundEffectsService(ref);
  ref.onDispose(service.dispose);
  return service;
});
