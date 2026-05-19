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
    if (chapterId <= 8) {
      return AccessTier.free;
    } else if (chapterId <= 30) {
      return AccessTier.core;
    } else {
      return AccessTier.premium;
    }
  }

  bool canAccess(int chapterId, AccessTier userTier) {
    if (kDebugMode) {
      return true;
    }
    
    final requiredTier = getTierForChapter(chapterId);

    switch (userTier) {
      case AccessTier.free:
        return requiredTier == AccessTier.free;
      case AccessTier.core:
        return requiredTier == AccessTier.free || requiredTier == AccessTier.core;
      case AccessTier.premium:
        return true;
    }
  }
}
