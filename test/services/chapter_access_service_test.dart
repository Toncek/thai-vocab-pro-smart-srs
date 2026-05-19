import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/models/access_tier.dart';
import 'package:thajcina/services/chapter_access_service.dart';
import 'package:flutter/foundation.dart';

void main() {
  late ChapterAccessService service;

  setUp(() {
    service = ChapterAccessService(AccessTier.free);
  });

  group('ChapterAccessService', () {
    test('getTierForChapter returns correct tier', () {
      expect(service.getTierForChapter(1), AccessTier.free);
      expect(service.getTierForChapter(8), AccessTier.free);
      expect(service.getTierForChapter(9), AccessTier.core);
      expect(service.getTierForChapter(30), AccessTier.core);
      expect(service.getTierForChapter(31), AccessTier.premium);
      expect(service.getTierForChapter(80), AccessTier.premium);
    });

    test('canAccess free tier', () {
      const tier = AccessTier.free;
      expect(service.canAccess(1, tier), isTrue);
      expect(service.canAccess(8, tier), isTrue);
      expect(service.canAccess(9, tier), kDebugMode ? isTrue : isFalse);
      expect(service.canAccess(30, tier), kDebugMode ? isTrue : isFalse);
      expect(service.canAccess(31, tier), kDebugMode ? isTrue : isFalse);
      expect(service.canAccess(80, tier), kDebugMode ? isTrue : isFalse);
    });

    test('canAccess core tier', () {
      const tier = AccessTier.core;
      expect(service.canAccess(1, tier), isTrue);
      expect(service.canAccess(8, tier), isTrue);
      expect(service.canAccess(9, tier), isTrue);
      expect(service.canAccess(30, tier), isTrue);
      expect(service.canAccess(31, tier), kDebugMode ? isTrue : isFalse);
      expect(service.canAccess(80, tier), kDebugMode ? isTrue : isFalse);
    });

    test('canAccess premium tier', () {
      const tier = AccessTier.premium;
      expect(service.canAccess(1, tier), isTrue);
      expect(service.canAccess(8, tier), isTrue);
      expect(service.canAccess(9, tier), isTrue);
      expect(service.canAccess(30, tier), isTrue);
      expect(service.canAccess(31, tier), isTrue);
      expect(service.canAccess(80, tier), isTrue);
    });

    test('currentUserTier is free for now', () {
      expect(service.currentUserTier, AccessTier.free);
    });
  });
}
