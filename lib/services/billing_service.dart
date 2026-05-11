import 'dart:async';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/models/access_tier.dart';
import 'package:thajcina/services/analytics_service.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/utils/language_helper.dart';

part 'billing_service.g.dart';

class BillingState {
  final AccessTier tier;
  final bool isLoading;
  final List<ProductDetails> products;
  final String? errorMessage;

  BillingState({
    required this.tier,
    this.isLoading = false,
    this.products = const [],
    this.errorMessage,
  });

  BillingState copyWith({
    AccessTier? tier,
    bool? isLoading,
    List<ProductDetails>? products,
    String? errorMessage,
  }) {
    return BillingState(
      tier: tier ?? this.tier,
      isLoading: isLoading ?? this.isLoading,
      products: products ?? this.products,
      errorMessage: errorMessage,
    );
  }
}

@Riverpod(keepAlive: true)
class Billing extends _$Billing {
  static const _tierPrefKey = 'user_access_tier';
  static const _coreUnlockId = 'core_unlock';
  static const _premiumUnlockId = 'premium_unlock';

  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  @override
  BillingState build() {
    // Initial state is free until loaded from prefs
    ref.onDispose(() => _subscription?.cancel());
    return BillingState(tier: AccessTier.free);
  }

  Future<void> init() async {
    // 1. Load from SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final savedTierIndex = prefs.getInt(_tierPrefKey) ?? 0;
    final savedTier = AccessTier.values[savedTierIndex];
    state = state.copyWith(tier: savedTier);

    // Check availability before initializing store-dependent logic
    try {
      final bool available = await _inAppPurchase.isAvailable();
      if (!available) return;
    } catch (_) {
      return;
    }

    // 2. Initialize IAP stream
    final Stream<List<PurchaseDetails>> purchaseUpdated = _inAppPurchase.purchaseStream;
    _subscription = purchaseUpdated.listen(
      _onPurchaseUpdate,
      onDone: () => _subscription?.cancel(),
      onError: (error) {
        final lang = ref.read(languageProvider);
        state = state.copyWith(errorMessage: AppTexts.errorStoreCommunication(lang));
      },
    );

    // 3. Query products
    await queryProducts();

    // 4. Restore purchases to sync with store
    await restorePurchases();
  }

  Future<void> queryProducts() async {
    try {
      final bool available = await _inAppPurchase.isAvailable();
      if (!available) {
        return;
      }

      const Set<String> kIds = <String>{_coreUnlockId, _premiumUnlockId};
      final ProductDetailsResponse response = await _inAppPurchase.queryProductDetails(kIds);

      state = state.copyWith(products: response.productDetails);
    } catch (e) {
      // Silent fail for product query in init
    }
  }

  Future<void> _onPurchaseUpdate(List<PurchaseDetails> purchaseDetailsList) async {
    for (var purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.status == PurchaseStatus.pending) {
        state = state.copyWith(isLoading: true, errorMessage: null);
      } else {
        if (purchaseDetails.status == PurchaseStatus.error) {
          final lang = ref.read(languageProvider);
          ref.read(analyticsServiceProvider).logPurchaseError(
                errorCode: purchaseDetails.error?.code ?? 'unknown',
              );
          state = state.copyWith(
            isLoading: false,
            errorMessage: AppTexts.errorPurchaseFailed(lang),
          );
        } else if (purchaseDetails.status == PurchaseStatus.purchased ||
            purchaseDetails.status == PurchaseStatus.restored) {
          bool isValid = true;
          // In a real app we'd verify the receipt server-side.
          // For now, we perform local validation.
          // Defensive check for verificationData presence
          // ignore: unnecessary_null_comparison
          if (purchaseDetails.verificationData == null ||
              (purchaseDetails.verificationData.localVerificationData.isEmpty &&
                  purchaseDetails.verificationData.serverVerificationData.isEmpty)) {
            isValid = false;
          }

          if (isValid) {
            if (purchaseDetails.status == PurchaseStatus.purchased) {
              ref.read(analyticsServiceProvider).logPurchaseSuccess(
                    productId: purchaseDetails.productID,
                  );
            }

            final previousTier = state.tier;
            await _verifyAndUpgrade(purchaseDetails);

            if (purchaseDetails.status == PurchaseStatus.restored) {
              // Only log restore_success if it actually changed the tier or if we confirmed it's complete.
              // Since _verifyAndUpgrade updates the state, we can check if it changed.
              if (state.tier != previousTier ||
                  purchaseDetails.status == PurchaseStatus.restored) {
                ref.read(analyticsServiceProvider).logRestoreSuccess(
                      restoredTier: state.tier == AccessTier.free
                          ? 'none'
                          : state.tier.name,
                    );
              }
            }
          } else {
             final lang = ref.read(languageProvider);
             state = state.copyWith(
                isLoading: false,
                errorMessage: AppTexts.errorPurchaseFailed(lang),
             );
          }
        }

        if (purchaseDetails.pendingCompletePurchase) {
          await _inAppPurchase.completePurchase(purchaseDetails);
        }

        state = state.copyWith(isLoading: false);
      }
    }
  }

  Future<void> _verifyAndUpgrade(PurchaseDetails purchaseDetails) async {
    AccessTier newTier = state.tier;

    // Server-side validation should happen before this step.
    // If we're relying only on local verification, we must verify that the
    // purchase verification data is present to prevent trivial bypasses
    if (purchaseDetails.verificationData.localVerificationData.isEmpty &&
        purchaseDetails.verificationData.serverVerificationData.isEmpty) {
      // Local bypass attempt, missing verification data
      return;
    }

    if (purchaseDetails.productID == _premiumUnlockId) {
      newTier = AccessTier.premium;
    } else if (purchaseDetails.productID == _coreUnlockId) {
      // Only upgrade to core if we are currently free
      if (state.tier == AccessTier.free) {
        newTier = AccessTier.core;
      }
    }

    if (newTier != state.tier) {
      state = state.copyWith(tier: newTier);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_tierPrefKey, newTier.index);
    }
  }

  Future<void> buyCore() async {
    await _buy(_coreUnlockId);
  }

  Future<void> buyPremium() async {
    await _buy(_premiumUnlockId);
  }

  Future<void> _buy(String productId) async {
    if (state.isLoading) return;

    try {
      final product = state.products.firstWhere(
        (p) => p.id == productId,
        orElse: () => throw Exception('Product not found'),
      );
      final PurchaseParam purchaseParam = PurchaseParam(productDetails: product);
      await _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
    } catch (e) {
      final lang = ref.read(languageProvider);
      state = state.copyWith(errorMessage: AppTexts.errorProductNotFound(lang));
    }
  }

  Future<void> restorePurchases() async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _inAppPurchase.restorePurchases();
    } catch (e) {
      final lang = ref.read(languageProvider);
      state = state.copyWith(errorMessage: AppTexts.errorRestoreFailed(lang));
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}
