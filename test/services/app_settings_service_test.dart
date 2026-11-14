import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/sound_effects_service.dart';

void main() {
  group('AppSettingsNotifier Tests', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test('initial state should have autoPlayThaiOnReveal as true', () async {
      final settings = await container.read(appSettingsStateProvider.future);
      expect(settings.autoPlayThaiOnReveal, true);
      expect(settings.soundEffectsEnabled, true);
      expect(settings.hapticsEnabled, true);
      expect(settings.writingGamesEnabled, true);
    });

    test('writingGamesEnabled defaults to true', () async {
      final settings = await container.read(appSettingsStateProvider.future);
      expect(settings.writingGamesEnabled, true);
    });

    test('setWritingGamesEnabled should update state and SharedPreferences',
        () async {
      await container
          .read(appSettingsStateProvider.notifier)
          .setWritingGamesEnabled(false);
      final settings = await container.read(appSettingsStateProvider.future);
      expect(settings.writingGamesEnabled, false);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('writing_games_enabled'), false);
    });

    test('setSoundEffectsEnabled should update state and SharedPreferences',
        () async {
      await container
          .read(appSettingsStateProvider.notifier)
          .setSoundEffectsEnabled(false);
      final settings = await container.read(appSettingsStateProvider.future);
      expect(settings.soundEffectsEnabled, false);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('sound_effects_enabled'), false);
    });

    test('setHapticsEnabled should update state and SharedPreferences',
        () async {
      await container
          .read(appSettingsStateProvider.notifier)
          .setHapticsEnabled(false);
      final settings = await container.read(appSettingsStateProvider.future);
      expect(settings.hapticsEnabled, false);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('haptics_enabled'), false);
    });

    test('SoundEffectsService synthesizeJingleWav returns valid WAV bytes', () {
      final service = container.read(soundEffectsServiceProvider);
      final wavBytes = service.synthesizeJingleWav([440.0]); // A4

      // WAV Header length should be 44 bytes
      expect(wavBytes.length, greaterThan(44));

      // Check for RIFF header
      expect(String.fromCharCodes(wavBytes.sublist(0, 4)), 'RIFF');

      // Check for WAVE format
      expect(String.fromCharCodes(wavBytes.sublist(8, 12)), 'WAVE');
    });

    test('setAutoPlayThaiOnReveal should update state and SharedPreferences',
        () async {
      await container
          .read(appSettingsStateProvider.notifier)
          .setAutoPlayThaiOnReveal(false);

      final settings = await container.read(appSettingsStateProvider.future);
      expect(settings.autoPlayThaiOnReveal, false);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('auto_play_thai_on_reveal'), false);
    });

    test('should load value from SharedPreferences on initialization',
        () async {
      SharedPreferences.setMockInitialValues({
        'auto_play_thai_on_reveal': true,
      });

      // Need a new container to load from mock prefs
      final newContainer = ProviderContainer();

      final settings = await newContainer.read(appSettingsStateProvider.future);
      expect(settings.autoPlayThaiOnReveal, true);

      newContainer.dispose();
    });
  });
}
