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
      expect(service.getTierForChapter(9), AccessTier.free);
      expect(service.getTierForChapter(30), AccessTier.free);
      expect(service.getTierForChapter(31), AccessTier.free);
      expect(service.getTierForChapter(80), AccessTier.free);
    });

    test('canAccess free tier', () {
      const tier = AccessTier.free;
      expect(service.canAccess(1, tier), isTrue);
      expect(service.canAccess(8, tier), isTrue);
      expect(service.canAccess(9, tier), isTrue);
      expect(service.canAccess(30, tier), isTrue);
      expect(service.canAccess(31, tier), isTrue);
      expect(service.canAccess(80, tier), isTrue);
    });
  });
}
