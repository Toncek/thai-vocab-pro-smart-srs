import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SummaryScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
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
                      height: 160,
                      width: 160,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            height: 160,
                            width: 160,
                            child: CircularProgressIndicator(
                              value: totalCards > 0
                                  ? learnedCards / totalCards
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
                            padding: const EdgeInsets.all(32),
                            decoration: BoxDecoration(
                              color:
                                  context.themePrimary.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.emoji_events_rounded,
                              color: context.themePrimary,
                              size: 80,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    Text(
                      'Výborne!',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: context.themeTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Zvládli ste to. Tu je zhrnutie vášho štúdia.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: context.themeTextSecondary,
                      ),
                    ),

                    const SizedBox(height: 48),

                    // Stats
                    _buildStatRow(
                      context,
                      'Celkom kariet',
                      totalCards,
                      context.themeTextPrimary,
                      Icons.style,
                    ),
                    if (newWords > 0) ...[
                      const SizedBox(height: 16),
                      _buildStatRow(
                        context,
                        'Nové slová',
                        newWords,
                        context.statusColors.newCards,
                        Icons.fiber_new_rounded,
                      ),
                    ],
                    const SizedBox(height: 16),
                    _buildStatRow(
                      context,
                      'Zopakované',
                      reviewedCards,
                      context.statusColors.reviewDue,
                      Icons.replay_rounded,
                    ),
                    const SizedBox(height: 16),
                    _buildStatRow(
                      context,
                      'Naučené (Ľahké)',
                      learnedCards,
                      context.statusColors.learned,
                      Icons.check_circle_rounded,
                    ),

                    const SizedBox(height: 32),

                    // Streak
                    if (currentStreak > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 16),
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
                                color: Color(0xFFF97316), size: 28),
                            const SizedBox(width: 12),
                            Flexible(
                              child: Text(
                                'Aktuálny streak: $currentStreak ${currentStreak == 1 ? 'deň' : 'dní'}',
                                style: const TextStyle(
                                  color: Color(0xFFF97316),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    const Spacer(),

                    // Return Home Button
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          // Navigate back. Since we will use pushReplacement or push from
                          // a screen that we want to exit entirely, we want to go back to
                          // the previous route, which is usually HomeScreen.
                          Navigator.of(context).pop(true);
                        },
                        icon: const Icon(Icons.home_rounded, size: 24),
                        label: const Text(
                          'Návrat domov',
                          style: TextStyle(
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
                    const SizedBox(height: 16),
                  ],
                ),
              ),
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
