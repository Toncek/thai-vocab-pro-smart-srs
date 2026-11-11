import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

final audioCacheManagerProvider = Provider<AudioCacheManager>((ref) {
  return AudioCacheManager();
});

class AudioCacheManager {
  final Map<String, Uint8List> _memoryCache = {};

  // Hooks for testing
  Future<Uint8List?> Function(String word, double rate) networkFetcher;
  Future<Uint8List> Function(String word, double rate) fallbackGenerator;
  Future<Directory> Function() directoryProvider;

  AudioCacheManager({
    Future<Uint8List?> Function(String, double)? networkFetcher,
    Future<Uint8List> Function(String, double)? fallbackGenerator,
    Future<Directory> Function()? directoryProvider,
  })  : networkFetcher = networkFetcher ?? _defaultNetworkFetcher,
        fallbackGenerator = fallbackGenerator ?? _defaultFallbackGenerator,
        directoryProvider = directoryProvider ?? getTemporaryDirectory;

  static Future<Uint8List?> _defaultNetworkFetcher(
      String word, double rate) async {
    // In a real app, this would fetch from a network endpoint
    return null;
  }

  static Future<Uint8List> _defaultFallbackGenerator(
      String word, double rate) async {
    // Generate some fallback TTS audio or empty bytes
    return Uint8List(0);
  }

  String _getCacheKey(String word, double rate) {
    // Sanitize word for filename
    final sanitized = word.replaceAll(RegExp(r'[^a-zA-Z0-9ก-ฮะ-์]'), '_');
    return '${sanitized}_${rate.toStringAsFixed(1)}.mp3';
  }

  Future<File> _getDiskCacheFile(String cacheKey) async {
    final dir = await directoryProvider();
    final cacheDir = Directory(p.join(dir.path, 'audio_cache'));
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }
    return File(p.join(cacheDir.path, cacheKey));
  }

  Future<Uint8List> getAudio(String word, {double rate = 1.0}) async {
    final cacheKey = _getCacheKey(word, rate);

    // 1. Check memory cache
    if (_memoryCache.containsKey(cacheKey)) {
      return _memoryCache[cacheKey]!;
    }

    // 2. Check disk cache
    try {
      final file = await _getDiskCacheFile(cacheKey);
      if (await file.exists()) {
        final bytes = await file.readAsBytes();
        _memoryCache[cacheKey] = bytes;
        return bytes;
      }
    } catch (e) {
      debugPrint('Error reading disk cache: $e');
    }

    // 3. Fetch from network
    Uint8List? bytes;
    try {
      bytes = await networkFetcher(word, rate);
    } catch (e) {
      debugPrint('Error fetching audio: $e');
    }

    // 4. Fallback
    if (bytes == null || bytes.isEmpty) {
      bytes = await fallbackGenerator(word, rate);
    }

    // Save to caches
    _memoryCache[cacheKey] = bytes;
    try {
      final file = await _getDiskCacheFile(cacheKey);
      await file.writeAsBytes(bytes);
    } catch (e) {
      debugPrint('Error writing to disk cache: $e');
    }

    return bytes;
  }

  void prefetch(List<String> words, {double rate = 1.0}) {
    for (final word in words) {
      Future.microtask(() async {
        try {
          await getAudio(word, rate: rate);
        } catch (e) {
          debugPrint('Error prefetching audio for $word: $e');
        }
      });
    }
  }

  void clearMemoryCache() {
    _memoryCache.clear();
  }

  Future<void> clearDiskCache() async {
    try {
      final dir = await directoryProvider();
      final cacheDir = Directory(p.join(dir.path, 'audio_cache'));
      if (await cacheDir.exists()) {
        await cacheDir.delete(recursive: true);
      }
    } catch (e) {
      debugPrint('Error clearing disk cache: $e');
    }
  }
}
