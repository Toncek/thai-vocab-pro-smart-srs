import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/services/engagement_service.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/sound_effects_service.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/utils/language_helper.dart';

class VictorySummaryWidget extends ConsumerStatefulWidget {
  final int xp;
  final int streak;
  final int maxStreak;
  final int? accuracyPercent;
  final VoidCallback onContinue;
  final VoidCallback? onNextLesson;
  final List<Word> practicedWords;

  const VictorySummaryWidget({
    super.key,
    required this.xp,
    required this.streak,
    this.maxStreak = 0,
    this.accuracyPercent,
    required this.onContinue,
    this.onNextLesson,
    this.practicedWords = const [],
  });

  @override
  ConsumerState<VictorySummaryWidget> createState() =>
      _VictorySummaryWidgetState();
}

class _VictorySummaryWidgetState extends ConsumerState<VictorySummaryWidget> {
  LuckyChestReward? _chestReward;
  bool _claimingChest = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      ref.read(soundEffectsServiceProvider).playVictory();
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
    final bestCombo = max(widget.streak, widget.maxStreak);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.emoji_events, size: 36, color: Colors.amber.shade400),
              Container(width: 28, height: 4, color: Colors.amber.shade200),
              Icon(Icons.emoji_events, size: 48, color: Colors.amber.shade500),
              Container(width: 28, height: 4, color: Colors.amber.shade200),
              Icon(Icons.emoji_events, size: 36, color: Colors.amber.shade400),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            AppTexts.victoryGoodJob(lang),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.amber,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppTexts.victorySubtext(lang),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: context.themeTextSecondary),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _statTile(
                  context,
                  label: AppTexts.earnedXpLabel(lang),
                  value: '+${widget.xp}',
                  color: Colors.amber.shade700,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _statTile(
                  context,
                  label: AppTexts.bestComboLabel(lang),
                  value: '$bestCombo×',
                  color: context.statusColors.reviewDue,
                ),
              ),
              if (widget.accuracyPercent != null) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: _statTile(
                    context,
                    label: AppTexts.accuracyLabel(lang),
                    value: '${widget.accuracyPercent}%',
                    color: context.statusColors.learned,
                  ),
                ),
              ],
            ],
          ),
          engagementAsync.when(
            data: (snap) => Padding(
              padding: const EdgeInsets.only(top: 12),
              child: _buildLevelProgress(context, lang, snap),
            ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 12),
          _buildChestCard(context, lang),
          if (widget.practicedWords.isNotEmpty) ...[
            const SizedBox(height: 14),
            ...widget.practicedWords
                .map((word) => _buildWordCard(context, lang, word)),
          ],
          const SizedBox(height: 14),
          if (widget.onNextLesson != null) ...[
            ElevatedButton.icon(
              key: const Key('victory_next_lesson_btn'),
              onPressed: widget.onNextLesson,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(
                AppTexts.nextLessonButton(lang),
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: widget.onContinue,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                foregroundColor: context.themeTextPrimary,
                side: BorderSide(
                  color: context.themeTextSecondary.withValues(alpha: 0.35),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                AppTexts.continueButton(lang),
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ] else
            ElevatedButton(
              onPressed: widget.onContinue,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 54),
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                AppTexts.continueButton(lang),
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
    );
  }

  Widget _statTile(
    BuildContext context, {
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: context.themeSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: context.themeTextSecondary),
          ),
        ],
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
    final accent = opened ? context.statusColors.learned : Colors.amber.shade700;

    return InkWell(
      key: const Key('victory_lucky_chest'),
      onTap: opened ? null : _openLuckyChest,
      borderRadius: BorderRadius.circular(16),
      child: Container(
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

  Widget _buildWordCard(BuildContext context, String lang, Word word) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.themeSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: context.themeTextSecondary.withValues(alpha: 0.2),
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  word.th,
                  style: GoogleFonts.sarabun(
                    fontSize: 18,
                    height: 1.6,
                    fontWeight: FontWeight.bold,
                    color: context.themeTextPrimary,
                  ),
                ),
                Text(
                  AppTexts.wordPhonetic(lang, word),
                  style: TextStyle(
                    fontSize: 14,
                    color: context.themeTextSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppTexts.primaryText(lang, word.sk, word.cz, word.en),
                  style: TextStyle(
                    fontSize: 16,
                    color: context.themeTextPrimary,
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.volume_up, color: Colors.blue),
                onPressed: () => ref.read(ttsServiceProvider).speak(word.th),
              ),
              IconButton(
                icon: const Icon(Icons.pets, color: Colors.green),
                onPressed: () =>
                    ref.read(ttsServiceProvider).speak(word.th, rate: 0.6),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
