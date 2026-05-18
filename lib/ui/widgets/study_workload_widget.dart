import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/models/study_workload.dart';
import 'package:thajcina/ui/theme/app_theme.dart';

class StudyWorkloadWidget extends ConsumerWidget {
  const StudyWorkloadWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workloadAsync = ref.watch(studyWorkloadProvider);

    return workloadAsync.when(
      data: (workload) {
        return Container(
          margin: const EdgeInsets.only(bottom: 24),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.themeSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: context.themePrimary.withValues(alpha: 0.2),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('📚', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 8),
                  Text(
                    'Dnešný prehľad',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: context.themeTextPrimary,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildRow(
                context,
                label: 'Na opakovanie:',
                value: '${workload.dueCount} slov',
                valueColor: context.statusColors.reviewDue,
              ),
              const SizedBox(height: 8),
              _buildRow(
                context,
                label: 'Nové slová:',
                value: '${workload.newCount} slov',
                valueColor: context.statusColors.newCards,
              ),
              const SizedBox(height: 8),
              _buildRow(
                context,
                label: 'Dnes naučené:',
                value: '${workload.studiedToday} slov',
                icon: workload.dailyGoalMet ? Icons.check_circle : null,
                iconColor: context.statusColors.learned,
                valueColor: context.themeTextPrimary,
              ),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Streak: 🔥 ${workload.streakDays} dní',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: context.themeTextPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => const SizedBox.shrink(),
    );
  }

  Widget _buildRow(
    BuildContext context, {
    required String label,
    required String value,
    Color? valueColor,
    IconData? icon,
    Color? iconColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(color: context.themeTextSecondary),
        ),
        Row(
          children: [
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
            ),
            if (icon != null) ...[
              const SizedBox(width: 4),
              Icon(icon, size: 16, color: iconColor),
            ]
          ],
        ),
      ],
    );
  }
}
