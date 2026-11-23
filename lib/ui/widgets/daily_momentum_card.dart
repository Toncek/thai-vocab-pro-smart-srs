import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/services/engagement_service.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/utils/language_helper.dart';

/// Displays learner level, daily card goal, freeze shields, and daily quests.
class DailyMomentumCard extends ConsumerWidget {
  const DailyMomentumCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    return ref.watch(engagementProvider).when(
          data: (snap) => _buildCard(context, lang, snap),
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
        );
  }

  Widget _buildCard(
      BuildContext context, String lang, EngagementSnapshot snap) {
    final xpRemaining =
        (snap.xpForNextLevel - snap.xpIntoLevel).clamp(0, snap.xpForNextLevel);
    final levelProgress = snap.xpForNextLevel <= 0
        ? 1.0
        : (snap.xpIntoLevel / snap.xpForNextLevel).clamp(0.0, 1.0);
    final dailyGoalProgress = snap.dailyCardGoal <= 0
        ? 1.0
        : (snap.cardsToday / snap.dailyCardGoal).clamp(0.0, 1.0);
    final dailyDone = snap.cardsToday >= snap.dailyCardGoal;
    final goalColor =
        dailyDone ? context.statusColors.learned : context.statusColors.reviewDue;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.themeSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.themePrimary.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _pill(
                label:
                    '${AppTexts.levelLabel(lang, snap.level)} · ${AppTexts.levelRankTitle(lang, snap.level)}',
                color: context.themePrimary,
              ),
              if (snap.streakFreezes > 0)
                _pill(
                  icon: Icons.shield_rounded,
                  color: context.statusColors.newCards,
                  label: AppTexts.streakFreezeCount(lang, snap.streakFreezes),
                ),
              if (snap.streakSavedToday)
                _pill(
                  icon: Icons.verified_user_rounded,
                  color: context.statusColors.learned,
                  label: AppTexts.streakSavedByShield(lang),
                ),
            ],
          ),
          const SizedBox(height: 10),
          _progressBar(levelProgress,
              context.themePrimary.withValues(alpha: 0.15), context.themePrimary, 7),
          const SizedBox(height: 4),
          Text(
            AppTexts.xpToNextLevel(lang, xpRemaining, snap.level + 1),
            style: TextStyle(fontSize: 11, color: context.themeTextSecondary),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                dailyDone
                    ? Icons.check_circle_rounded
                    : Icons.local_fire_department_rounded,
                size: 16,
                color: goalColor,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  dailyDone
                      ? AppTexts.dailyGoalDone(lang)
                      : AppTexts.dailyGoalProgress(
                          lang, snap.cardsToday, snap.dailyCardGoal),
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: context.themeTextPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _progressBar(dailyGoalProgress,
              context.themeTextSecondary.withValues(alpha: 0.15), goalColor, 6),
          const SizedBox(height: 10),
          Text(
            AppTexts.dailyQuestsTitle(lang),
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: context.themeTextPrimary),
          ),
          const SizedBox(height: 4),
          ...snap.quests.map((q) => _questRow(context, lang, q)),
        ],
      ),
    );
  }

  Widget _progressBar(double value, Color bg, Color fg, double height) =>
      ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: LinearProgressIndicator(
          value: value, minHeight: height, backgroundColor: bg,
          valueColor: AlwaysStoppedAnimation<Color>(fg),
        ),
      );

  Widget _pill({IconData? icon, required Color color, required String label}) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 13, color: color),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(label,
                  style: TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w600, color: color)),
            ),
          ],
        ),
      );

  Widget _questRow(BuildContext context, String lang, DailyQuestProgress q) {
    final done = q.isCompleted;
    final title = switch (q.id) {
      EngagementService.questDailyCardsId => AppTexts.questDailyCards(lang),
      EngagementService.questDailyLessonId => AppTexts.questDailyLesson(lang),
      EngagementService.questDailyComboId => AppTexts.questDailyCombo(lang),
      _ => q.id,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            done ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
            size: 16,
            color: done ? context.statusColors.learned : context.themeTextSecondary,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              '$title (${q.current}/${q.target})',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 12,
                  color: done ? context.themeTextPrimary : context.themeTextSecondary),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '+${q.rewardXp} XP',
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: done ? context.statusColors.learned : context.themePrimary),
          ),
        ],
      ),
    );
  }
}
