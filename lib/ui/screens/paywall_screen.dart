import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/models/access_tier.dart';
import 'package:thajcina/services/analytics_service.dart';
import 'package:thajcina/services/billing_service.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/services/language_provider.dart';

class PaywallScreen extends ConsumerStatefulWidget {
  final String source;
  final AccessTier requiredTier;

  const PaywallScreen({
    super.key,
    this.source = 'unknown',
    this.requiredTier = AccessTier.core,
  });

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  bool _didPurchase = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final billingState = ref.read(billingProvider);
      ref.read(analyticsServiceProvider).logPaywallOpen(
            source: widget.source,
            requiredTier: widget.requiredTier,
            userTier: billingState.tier,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageNotifierProvider);
    final billingState = ref.watch(billingProvider);
    final billingNotifier = ref.read(billingProvider.notifier);

    // Close screen on successful purchase
    ref.listen(billingProvider, (previous, next) {
      if (previous != null && previous.tier != next.tier) {
        _didPurchase = true;
        Navigator.of(context).pop();
      }
      if (next.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.errorMessage!)),
        );
        billingNotifier.clearError();
      }
    });

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop && !_didPurchase) {
          final billingState = ref.read(billingProvider);
          ref.read(analyticsServiceProvider).logPaywallClose(
                userTier: billingState.tier,
              );
        }
      },
      child: Scaffold(
        backgroundColor: context.themeBackground,
        appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: context.themeTextPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          mode == PaywallMode.upgradeFromCore
              ? AppTexts.paywallUpgradeTitle(lang)
              : AppTexts.paywallTitle(lang),
          style: TextStyle(color: context.themeTextPrimary),
        ),
      ),
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.lock_outline,
                        size: 80,
                        color: context.themePrimary,
                      ),
                  const SizedBox(height: 24),
                  Text(
                    mode == PaywallMode.upgradeFromCore
                        ? AppTexts.paywallUpgradeTitle(lang)
                        : AppTexts.paywallUnlockAll(lang),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: context.themeTextPrimary,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    mode == PaywallMode.upgradeFromCore
                        ? AppTexts.paywallUpgradeDescription(lang)
                        : AppTexts.paywallDescription(lang),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: context.themeTextSecondary,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                      if (mode == PaywallMode.full && billingState.tier == AccessTier.free)
                        _buildPricingCard(
                          context,
                          lang: lang,
                          title: AppTexts.coreTierName(lang),
                          description: AppTexts.coreTierDesc(lang),
                          benefits: [
                            AppTexts.coreBenefit1(lang),
                            AppTexts.coreBenefit2(lang),
                          ],
                          buttonText: AppTexts.buyButton(lang),
                          onTap: () {
                            ref.read(analyticsServiceProvider).logTapCoreBuy();
                            billingNotifier.buyCore();
                          },
                          isPremium: false,
                        ),
                      if (mode == PaywallMode.upgradeFromCore)
                        _buildPricingCard(
                          context,
                          lang: lang,
                          title: AppTexts.coreTierName(lang),
                          description: AppTexts.coreTierDesc(lang),
                          benefits: [
                            AppTexts.coreBenefit1(lang),
                            AppTexts.coreBenefit2(lang),
                          ],
                          buttonText: AppTexts.buyButton(lang), // Not reachable
                          onTap: () {},
                          isPremium: false,
                          isOwned: true,
                        ),
                      if (billingState.tier == AccessTier.free || mode == PaywallMode.upgradeFromCore)
                        const SizedBox(height: 16),
                      _buildPricingCard(
                        context,
                        lang: lang,
                        title: AppTexts.premiumTierName(lang),
                        description: AppTexts.premiumTierDesc(lang),
                        benefits: [
                          AppTexts.premiumBenefit1(lang),
                          AppTexts.premiumBenefit2(lang),
                          AppTexts.premiumBenefit3(lang),
                        ],
                        buttonText: AppTexts.buyButton(lang),
                        onTap: () {
                          if (billingState.tier == AccessTier.core) {
                            ref
                                .read(analyticsServiceProvider)
                                .logTapUpgradeBuy();
                          } else {
                            ref
                                .read(analyticsServiceProvider)
                                .logTapPremiumBuy();
                          }
                          billingNotifier.buyPremium();
                        },
                        isPremium: true,
                      ),
                      const SizedBox(height: 24),
                      TextButton(
                        onPressed: () {
                          ref.read(analyticsServiceProvider).logRestoreTapped();
                          billingNotifier.restorePurchases();
                        },
                        child: Text(
                          AppTexts.restorePurchases(lang),
                          style: TextStyle(
                            color: context.themePrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (billingState.isLoading)
            Container(
              color: Colors.black.withValues(alpha: 0.3),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    ),
    );
  }

  Widget _buildPricingCard(
    BuildContext context, {
    required String lang,
    required String title,
    required String description,
    required List<String> benefits,
    required String buttonText,
    required VoidCallback onTap,
    required bool isPremium,
    bool isOwned = false,
  }) {
    final cardColor = isPremium
        ? context.themePrimary.withValues(alpha: 0.1)
        : (isOwned ? context.themeSurface.withValues(alpha: 0.5) : context.themeSurface);
    final borderColor = isPremium
        ? context.themePrimary
        : (isOwned ? Colors.transparent : context.themeTextSecondary.withValues(alpha: 0.2));

    return Opacity(
      opacity: isOwned ? 0.6 : 1.0,
      child: Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: isPremium ? 2 : 1),
        boxShadow: [
          if (isPremium)
            BoxShadow(
              color: context.themePrimary.withValues(alpha: 0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          else
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isPremium ? context.themePrimary : context.themeTextPrimary,
                    ),
              ),
              if (isPremium)
                Icon(Icons.star, color: context.themePrimary)
            ],
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: context.themeTextSecondary,
                ),
          ),
          const SizedBox(height: 16),
          ...benefits.map((benefit) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 20,
                      color: isPremium ? context.themePrimary : context.statusColors.learned,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        benefit,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: context.themeTextPrimary,
                            ),
                      ),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 24),
          if (!isOwned)
            SizedBox(
              width: double.infinity,
              child: isPremium
                  ? ElevatedButton(
                      onPressed: onTap,
                      child: Text(buttonText),
                    )
                  : OutlinedButton(
                      onPressed: onTap,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: context.themePrimary,
                        side: BorderSide(color: context.themePrimary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                        minimumSize: const Size.fromHeight(56),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: Text(buttonText),
                    ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: context.statusColors.learned.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, color: context.statusColors.learned, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    AppTexts.alreadyOwned(lang),
                    style: TextStyle(
                      color: context.statusColors.learned,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ));
  }
}
