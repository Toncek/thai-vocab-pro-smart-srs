import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/models/access_tier.dart';

abstract class AnalyticsService {
  void logPaywallOpen({
    required String source,
    required AccessTier requiredTier,
    required AccessTier userTier,
  });

  void logPaywallClose({
    required AccessTier userTier,
  });

  void logTapCoreBuy();

  void logTapPremiumBuy();

  void logTapUpgradeBuy();

  void logPurchaseSuccess({
    required String productId,
  });

  void logPurchaseError({
    required String errorCode,
  });

  void logRestoreTapped();

  void logRestoreSuccess({
    required String restoredTier,
  });

  void logChapterLockedTap({
    required int chapterId,
    required AccessTier requiredTier,
  });
}

class StubAnalyticsService implements AnalyticsService {
  @override
  void logPaywallOpen({
    required String source,
    required AccessTier requiredTier,
    required AccessTier userTier,
  }) {
    if (kDebugMode) {
      debugPrint('Analytics: paywall_open (source: $source, required_tier: ${requiredTier.name}, user_tier: ${userTier.name})');
    }
  }

  @override
  void logPaywallClose({
    required AccessTier userTier,
  }) {
    if (kDebugMode) {
      debugPrint('Analytics: paywall_close (user_tier: ${userTier.name})');
    }
  }

  @override
  void logTapCoreBuy() {
    if (kDebugMode) {
      debugPrint('Analytics: tap_core_buy');
    }
  }

  @override
  void logTapPremiumBuy() {
    if (kDebugMode) {
      debugPrint('Analytics: tap_premium_buy');
    }
  }

  @override
  void logTapUpgradeBuy() {
    if (kDebugMode) {
      debugPrint('Analytics: tap_upgrade_buy');
    }
  }

  @override
  void logPurchaseSuccess({
    required String productId,
  }) {
    if (kDebugMode) {
      debugPrint('Analytics: purchase_success (product_id: $productId)');
    }
  }

  @override
  void logPurchaseError({
    required String errorCode,
  }) {
    if (kDebugMode) {
      debugPrint('Analytics: purchase_error (error_code: $errorCode)');
    }
  }

  @override
  void logRestoreTapped() {
    if (kDebugMode) {
      debugPrint('Analytics: restore_tapped');
    }
  }

  @override
  void logRestoreSuccess({
    required String restoredTier,
  }) {
    if (kDebugMode) {
      debugPrint('Analytics: restore_success (restored_tier: $restoredTier)');
    }
  }

  @override
  void logChapterLockedTap({
    required int chapterId,
    required AccessTier requiredTier,
  }) {
    if (kDebugMode) {
      debugPrint('Analytics: chapter_locked_tap (chapter_id: $chapterId, required_tier: ${requiredTier.name})');
    }
  }
}

final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  return StubAnalyticsService();
});
