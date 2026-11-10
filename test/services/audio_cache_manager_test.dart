import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:thajcina/services/audio_cache_manager.dart';

void main() {
  group('AudioCacheManager', () {
    late AudioCacheManager cacheManager;
    late Directory testDir;
    late int networkFetchCount;
    late int fallbackGenerateCount;

    setUp(() async {
      networkFetchCount = 0;
      fallbackGenerateCount = 0;

      // Create a temporary directory for tests
      testDir = await Directory.systemTemp.createTemp('audio_cache_test');

      cacheManager = AudioCacheManager(
        networkFetcher: (word, rate) async {
          networkFetchCount++;
          if (word == 'network_fail') {
            throw Exception('Network failed');
          }
          if (word == 'network_empty') {
            return null;
          }
          return Uint8List.fromList([1, 2, 3]); // Mock valid network response
        },
        fallbackGenerator: (word, rate) async {
          fallbackGenerateCount++;
          return Uint8List.fromList([4, 5, 6]); // Mock fallback response
        },
        directoryProvider: () async => testDir,
      );
    });

    tearDown(() async {
      if (await testDir.exists()) {
        await testDir.delete(recursive: true);
      }
    });

    test('fetches from network and caches in memory and on disk', () async {
      final bytes = await cacheManager.getAudio('hello', rate: 1.0);
      
      expect(bytes, Uint8List.fromList([1, 2, 3]));
      expect(networkFetchCount, 1);
      expect(fallbackGenerateCount, 0);

      // Subsequent fetch should hit memory cache
      final bytes2 = await cacheManager.getAudio('hello', rate: 1.0);
      expect(bytes2, Uint8List.fromList([1, 2, 3]));
      expect(networkFetchCount, 1); // No new network call
    });

    test('fetches from disk if not in memory cache', () async {
      await cacheManager.getAudio('disk_test');
      expect(networkFetchCount, 1);

      cacheManager.clearMemoryCache();

      final bytes = await cacheManager.getAudio('disk_test');
      expect(bytes, Uint8List.fromList([1, 2, 3]));
      expect(networkFetchCount, 1); // Should read from disk, not network
    });

    test('falls back to generator when network returns null', () async {
      final bytes = await cacheManager.getAudio('network_empty');
      
      expect(bytes, Uint8List.fromList([4, 5, 6]));
      expect(networkFetchCount, 1);
      expect(fallbackGenerateCount, 1);
    });

    test('falls back to generator when network throws exception', () async {
      final bytes = await cacheManager.getAudio('network_fail');
      
      expect(bytes, Uint8List.fromList([4, 5, 6]));
      expect(networkFetchCount, 1);
      expect(fallbackGenerateCount, 1);
    });

    test('prefetch fetches multiple files without blocking', () async {
      cacheManager.prefetch(['word1', 'word2', 'word3']);
      
      // Allow microtasks to complete
      await Future.delayed(const Duration(milliseconds: 100));

      expect(networkFetchCount, 3);
      
      // Verify files exist in cache directory
      final cacheDir = Directory(p.join(testDir.path, 'audio_cache'));
      expect(await cacheDir.exists(), isTrue);
      
      final files = await cacheDir.list().toList();
      expect(files.length, 3);
    });

    test('clearDiskCache deletes the cache directory', () async {
      await cacheManager.getAudio('clear_test');
      
      final cacheDir = Directory(p.join(testDir.path, 'audio_cache'));
      expect(await cacheDir.exists(), isTrue);

      await cacheManager.clearDiskCache();
      
      expect(await cacheDir.exists(), isFalse);
    });
  });
}
