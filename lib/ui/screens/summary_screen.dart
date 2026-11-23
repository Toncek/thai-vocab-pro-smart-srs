import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/services/engagement_service.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/sound_effects_service.dart';
import 'package:thajcina/utils/language_helper.dart';
import '../theme/app_theme.dart';

class SummaryScreen extends ConsumerStatefulWidget {
  final int totalCards;
  final int newWords;
  final int reviewedCards;
  final int learnedCards;
  final int currentStreak;

  const SummaryScreen({
    super.key,
    required this.totalCards,
    this.newWords = 0,
    required this.reviewedCards,
    required this.learnedCards,
    required this.currentStreak,
  });

  @override
  ConsumerState<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends ConsumerState<SummaryScreen> {
  LuckyChestReward? _chestReward;
  bool _claimingChest = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      ref.read(engagementProvider.notifier).recordSrsSession(
            cardsReviewed: widget.reviewedCards,
            learnedCards: widget.learnedCards,
          );
    });
  }

  Future<void> _openLuckyChest() async {
    if (_chestReward != null || _claimingChest) return;
    setState(() => _claimingChest = true);
    try {
      final reward =
          await ref.read(engagementProvider.notifier).claimLuckyChest();
      ref.read(soundEffectsServiceProvider).playChestOpen();
      if (!mounted) return;
      setState(() {
        _chestReward = reward;
        _claimingChest = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _claimingChest = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final engagementAsync = ref.watch(engagementProvider);
    final earnedXp = widget.reviewedCards * 5 + widget.learnedCards * 8;

    return Scaffold(
      backgroundColor: context.themeBackground,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(),
                    // Trophy/Check Icon with Progress Ring
                    SizedBox(
                      height: 140,
                      width: 140,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            height: 140,
                            width: 140,
                            child: CircularProgressIndicator(
                              value: widget.totalCards > 0
                                  ? widget.learnedCards / widget.totalCards
                                  : 1.0,
                              strokeWidth: 8,
                              backgroundColor:
                                  context.themePrimary.withValues(alpha: 0.2),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  context.statusColors.learned),
                              strokeCap: StrokeCap.round,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(26),
                            decoration: BoxDecoration(
                              color:
                                  context.themePrimary.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.emoji_events_rounded,
                              color: context.themePrimary,
                              size: 68,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    Text(
                      AppTexts.wellDoneTitle(lang),
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: context.themeTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppTexts.studySummarySubtitle(lang),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: context.themeTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Earned XP pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.amber.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.bolt_rounded,
                              color: Colors.amber.shade700, size: 20),
                          const SizedBox(width: 6),
                          Text(
                            '${AppTexts.earnedXpLabel(lang)}: +$earnedXp XP',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.amber.shade800,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Stats
                    _buildStatRow(
                      context,
                      AppTexts.totalCardsLabel(lang),
                      widget.totalCards,
                      context.themeTextPrimary,
                      Icons.style,
                    ),
                    if (widget.newWords > 0) ...[
                      const SizedBox(height: 14),
                      _buildStatRow(
                        context,
                        AppTexts.newWords(lang),
                        widget.newWords,
                        context.statusColors.newCards,
                        Icons.fiber_new_rounded,
                      ),
                    ],
                    const SizedBox(height: 14),
                    _buildStatRow(
                      context,
                      AppTexts.reviewedCards(lang),
                      widget.reviewedCards,
                      context.statusColors.reviewDue,
                      Icons.replay_rounded,
                    ),
                    const SizedBox(height: 14),
                    _buildStatRow(
                      context,
                      AppTexts.learnedCardsDetail(lang),
                      widget.learnedCards,
                      context.statusColors.learned,
                      Icons.check_circle_rounded,
                    ),

                    const SizedBox(height: 20),

                    // Streak
                    if (widget.currentStreak > 0) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF97316).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color:
                                const Color(0xFFF97316).withValues(alpha: 0.3),
                            width: 2,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.local_fire_department,
                                color: Color(0xFFF97316), size: 24),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                AppTexts.currentStreakLabel(
                                    lang, widget.currentStreak),
                                style: const TextStyle(
                                  color: Color(0xFFF97316),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Level Progress
                    engagementAsync.when(
                      data: (snap) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _buildLevelProgress(context, lang, snap),
                      ),
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                    ),

                    // Lucky Mystery Chest
                    _buildChestCard(context, lang),

                    const Spacer(),
                    const SizedBox(height: 16),

                    // Return Home Button
                    SizedBox(
                      width: double.infinity,
                      height: 58,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          // Navigate back. Since we will use pushReplacement or push from
                          // a screen that we want to exit entirely, we want to go back to
                          // the previous route, which is usually HomeScreen.
                          Navigator.of(context).pop(true);
                        },
                        icon: const Icon(Icons.home_rounded, size: 24),
                        label: Text(
                          AppTexts.returnHome(lang),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: context.themePrimary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          elevation: 4,
                          shadowColor:
                              context.themePrimary.withValues(alpha: 0.4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelProgress(
      BuildContext context, String lang, EngagementSnapshot snap) {
    final xpRemaining =
        (snap.xpForNextLevel - snap.xpIntoLevel).clamp(0, snap.xpForNextLevel);
    final progress = snap.xpForNextLevel <= 0
        ? 1.0
        : (snap.xpIntoLevel / snap.xpForNextLevel).clamp(0.0, 1.0);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.themeSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.themePrimary.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${AppTexts.levelLabel(lang, snap.level)} · ${AppTexts.levelRankTitle(lang, snap.level)}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: context.themeTextPrimary,
                  ),
                ),
              ),
              Text(
                '${snap.xpIntoLevel}/${snap.xpForNextLevel} XP',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: context.themePrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: context.themePrimary.withValues(alpha: 0.15),
              valueColor: AlwaysStoppedAnimation<Color>(context.themePrimary),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppTexts.xpToNextLevel(lang, xpRemaining, snap.level + 1),
            style: TextStyle(fontSize: 11, color: context.themeTextSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildChestCard(BuildContext context, String lang) {
    final reward = _chestReward;
    final opened = reward != null;
    final subtitle = opened
        ? (reward.grantedFreezeShield
            ? AppTexts.luckyChestOpenedShield(lang, reward.bonusXp)
            : AppTexts.luckyChestOpenedXp(lang, reward.bonusXp))
        : AppTexts.luckyChestTapToOpen(lang);
    final accent =
        opened ? context.statusColors.learned : Colors.amber.shade700;

    return InkWell(
      key: const Key('summary_lucky_chest'),
      onTap: opened ? null : _openLuckyChest,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accent.withValues(alpha: 0.45), width: 1.5),
        ),
        child: Row(
          children: [
            Icon(
              opened
                  ? (reward.grantedFreezeShield
                      ? Icons.shield_rounded
                      : Icons.auto_awesome_rounded)
                  : Icons.card_giftcard_rounded,
              color: accent,
              size: 30,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppTexts.luckyChestTitle(lang),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: context.themeTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: accent,
                    ),
                  ),
                ],
              ),
            ),
            if (!opened && _claimingChest)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(
    BuildContext context,
    String label,
    int count,
    Color color,
    IconData icon,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 18,
              color: context.themeTextSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Text(
          '$count',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
