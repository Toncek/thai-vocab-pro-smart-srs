import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/models/access_tier.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/utils/language_helper.dart';

class PaywallScreen extends ConsumerWidget {
  final AccessTier? requiredTier;

  const PaywallScreen({
    super.key,
    this.requiredTier,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageNotifierProvider);

    return Scaffold(
      backgroundColor: context.themeBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: context.themeTextPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                AppTexts.paywallTitle(lang),
                style: context.textTheme.displayLarge?.copyWith(fontSize: 28),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                AppTexts.paywallSubheader(lang),
                style: context.textTheme.bodyLarge?.copyWith(
                  color: context.themeTextSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              _PricingCard(
                title: AppTexts.coreTitle(lang),
                chapters: AppTexts.coreChapters(lang),
                bullets: [
                  AppTexts.coreBullet1(lang),
                  AppTexts.coreBullet2(lang),
                  AppTexts.coreBullet3(lang),
                ],
                ctaText: AppTexts.coreCTA(lang),
                onTap: () {
                  // Placeholder for Issue #3
                  debugPrint('Core CTA tapped');
                },
                isHighlighted: requiredTier == AccessTier.core,
              ),
              const SizedBox(height: 24),
              _PricingCard(
                title: AppTexts.premiumTitle(lang),
                chapters: AppTexts.premiumChapters(lang),
                bullets: [
                  AppTexts.premiumBullet1(lang),
                  AppTexts.premiumBullet2(lang),
                  AppTexts.premiumBullet3(lang),
                  AppTexts.premiumBullet4(lang),
                ],
                ctaText: AppTexts.premiumCTA(lang),
                onTap: () {
                  // Placeholder for Issue #3
                  debugPrint('Premium CTA tapped');
                },
                isHighlighted: requiredTier == AccessTier.premium,
                isRecommended: true,
                recommendedLabel: AppTexts.recommendedBadge(lang),
              ),
              const SizedBox(height: 32),
              TextButton(
                onPressed: () {
                  // Placeholder for Issue #3
                  debugPrint('Restore purchase tapped');
                },
                child: Text(
                  AppTexts.restorePurchase(lang),
                  style: TextStyle(
                    color: context.themeTextSecondary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppTexts.paywallFooter(lang),
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.themeTextSecondary,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PricingCard extends StatelessWidget {
  final String title;
  final String chapters;
  final List<String> bullets;
  final String ctaText;
  final VoidCallback onTap;
  final bool isHighlighted;
  final bool isRecommended;
  final String? recommendedLabel;

  const _PricingCard({
    required this.title,
    required this.chapters,
    required this.bullets,
    required this.ctaText,
    required this.onTap,
    this.isHighlighted = false,
    this.isRecommended = false,
    this.recommendedLabel,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = context.themePrimary;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isHighlighted ? primaryColor : context.themeTextSecondary.withValues(alpha: 0.1),
              width: isHighlighted ? 2 : 1,
            ),
            color: context.themeSurface,
            boxShadow: isHighlighted
                ? [
                    BoxShadow(
                      color: primaryColor.withValues(alpha: 0.1),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    )
                  ]
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: context.textTheme.headlineMedium?.copyWith(
                        color: isHighlighted ? primaryColor : context.themeTextPrimary,
                        fontSize: 24,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        chapters,
                        style: context.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...bullets.map((bullet) => Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            size: 20,
                            color: primaryColor,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              bullet,
                              style: context.textTheme.bodyLarge,
                            ),
                          ),
                        ],
                      ),
                    )),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: onTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isHighlighted ? primaryColor : context.themeSurface,
                    foregroundColor: isHighlighted ? Colors.white : primaryColor,
                    side: isHighlighted ? null : BorderSide(color: primaryColor),
                    elevation: 0,
                    minimumSize: const Size.fromHeight(56),
                  ),
                  child: Text(ctaText),
                ),
              ],
            ),
          ),
        ),
        if (isRecommended && recommendedLabel != null)
          Positioned(
            top: -12,
            right: 24,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: context.statusColors.reviewDue,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                recommendedLabel!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
