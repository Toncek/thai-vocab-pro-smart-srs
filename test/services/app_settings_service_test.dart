import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/services/app_settings_service.dart';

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
