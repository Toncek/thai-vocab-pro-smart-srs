import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:thajcina/services/audio_playback_controller.dart';

@GenerateMocks([AudioPlayer])
import 'audio_playback_controller_test.mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AudioPlaybackController controller;
  late MockAudioPlayer mockAudioPlayer;

  setUp(() {
    mockAudioPlayer = MockAudioPlayer();
    controller = AudioPlaybackController(player: mockAudioPlayer);
  });

  test('play calls audioPlayer methods with correct tempo', () async {
    when(mockAudioPlayer.setAsset(any))
        .thenAnswer((_) async => const Duration(seconds: 1));
    when(mockAudioPlayer.setSpeed(any)).thenAnswer((_) async {});
    when(mockAudioPlayer.seek(any)).thenAnswer((_) async {});
    when(mockAudioPlayer.play()).thenAnswer((_) async {});
    when(mockAudioPlayer.stop()).thenAnswer((_) async {});

    await controller.play('test.mp3', tempo: 0.75);

    verify(mockAudioPlayer.setAsset('test.mp3')).called(1);
    verify(mockAudioPlayer.setSpeed(0.75)).called(1);
    verify(mockAudioPlayer.seek(Duration.zero)).called(1);
    verify(mockAudioPlayer.play()).called(1);
    verify(mockAudioPlayer.stop()).called(1);
  });

  test('play loops correctly', () async {
    when(mockAudioPlayer.setAsset(any))
        .thenAnswer((_) async => const Duration(seconds: 1));
    when(mockAudioPlayer.setSpeed(any)).thenAnswer((_) async {});
    when(mockAudioPlayer.seek(any)).thenAnswer((_) async {});
    when(mockAudioPlayer.play()).thenAnswer((_) async {});
    when(mockAudioPlayer.stop()).thenAnswer((_) async {});

    await controller.play('test.mp3',
        loopCount: 3, pauseInterval: const Duration(milliseconds: 10));

    verify(mockAudioPlayer.setAsset('test.mp3')).called(1);
    verify(mockAudioPlayer.seek(Duration.zero)).called(3);
    verify(mockAudioPlayer.play()).called(3);
  });

  test('stop interrupts playback loop', () async {
    when(mockAudioPlayer.setAsset(any))
        .thenAnswer((_) async => const Duration(seconds: 1));
    when(mockAudioPlayer.setSpeed(any)).thenAnswer((_) async {});
    when(mockAudioPlayer.seek(any)).thenAnswer((_) async {});
    when(mockAudioPlayer.play()).thenAnswer((_) async {});
    when(mockAudioPlayer.stop()).thenAnswer((_) async {});

    final playFuture = controller.play('test.mp3',
        loopCount: 5, pauseInterval: const Duration(milliseconds: 50));

    await Future.delayed(const Duration(milliseconds: 20));
    await controller.stop();

    await playFuture;

    // The first loop starts immediately, but the subsequent ones are blocked by stop
    verify(mockAudioPlayer.play()).called(1);
  });
}
