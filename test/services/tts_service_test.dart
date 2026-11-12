import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/services/tts_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('TtsService Tests', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test('ttsServiceProvider provides a valid instance', () {
      final tts = container.read(ttsServiceProvider);
      expect(tts, isNotNull);
    });

    test('speak with empty or whitespace string does not throw and returns early',
        () async {
      final tts = container.read(ttsServiceProvider);
      await expectLater(tts.speak(''), completes);
      await expectLater(tts.speak('   '), completes);
    });

    test('stop does not throw', () async {
      final tts = container.read(ttsServiceProvider);
      await expectLater(tts.stop(), completes);
    });
  });
}
