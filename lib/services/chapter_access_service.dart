import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/models/access_tier.dart';
import 'package:thajcina/services/billing_service.dart';

final chapterAccessServiceProvider = Provider<ChapterAccessService>((ref) {
  final billingState = ref.watch(billingProvider);
  return ChapterAccessService(billingState.tier);
});

class ChapterAccessService {
  final AccessTier currentUserTier;

  ChapterAccessService(this.currentUserTier);

  AccessTier getTierForChapter(int chapterId) {
    return AccessTier.free;
  }

  bool canAccess(int chapterId, AccessTier userTier) {
    return true;
  }
}
