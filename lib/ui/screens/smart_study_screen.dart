import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/services/script_curriculum_service.dart';
import 'package:thajcina/services/smart_queue_service.dart';
import 'package:thajcina/services/srs_exercise_preferences.dart';
import 'package:thajcina/ui/view_models/smart_study_view_model.dart';
import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/streak_service.dart';
import 'package:thajcina/ui/widgets/flashcard_widget.dart';
import 'package:thajcina/ui/widgets/srs_exercise_runner.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'summary_screen.dart';

/// An infinite, mixed-chapter study session powered by [SmartQueueService].
///
/// Cards are never permanently removed — they recycle with progressive spacing.
/// The session continues until the user exits.
class SmartStudyScreen extends ConsumerStatefulWidget {
  const SmartStudyScreen({
    required this.selectedChapterIds,
    this.enabledExercises,
    super.key,
  });

  final List<int> selectedChapterIds;
  final Set<SrsExerciseType>? enabledExercises;

  @override
  ConsumerState<SmartStudyScreen> createState() => _SmartStudyScreenState();
}

class _SmartStudyScreenState extends ConsumerState<SmartStudyScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref
        .read(smartStudyViewModelProvider.notifier)
        .initializeQueue(widget.selectedChapterIds));
  }

  @override
  Widget build(BuildContext context) {
    final stateAsync = ref.watch(smartStudyViewModelProvider);
    final viewModel = ref.read(smartStudyViewModelProvider.notifier);
    final lang = ref.watch(languageProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _showSaveExitDialog(context);
      },
      child: Scaffold(
        backgroundColor: context.themeBackground,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.close, color: context.themeTextPrimary),
            onPressed: () => _showSaveExitDialog(context),
          ),
          title: Text(
            AppTexts.smartStudyTitle(lang),
            style: TextStyle(
              color: context.themeTextPrimary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          actions: [
            stateAsync.when(
              data: (state) {
                final currentItem = state.queueService?.currentCard;
                if (currentItem != null) {
                  return IconButton(
                    icon: Icon(Icons.visibility_off,
                        color: context.themeTextSecondary),
                    tooltip: AppTexts.hideTooltip(lang),
                    onPressed: () async {
                      await state.queueService?.skipAndHideCurrent(hide: true);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(AppTexts.cardHiddenToast(lang)),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                      setState(() {});
                    },
                  );
                }
                return const SizedBox.shrink();
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ],
        ),
        body: stateAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, st) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(
                      AppTexts.studyLoadError(lang),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: context.themeTextPrimary),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(AppTexts.backButton(lang)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => viewModel
                                .initializeQueue(widget.selectedChapterIds),
                            child: Text(AppTexts.retryButton(lang)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
          data: (state) {
            final queueService = state.queueService;
            if (queueService == null || (queueService.currentCard == null)) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  _showExitSummary();
                }
              });
              return const Center(child: CircularProgressIndicator());
            }

            final currentItem = queueService.currentCard!;
            final currentWord = currentItem.word;
            final isLandscape =
                MediaQuery.of(context).orientation == Orientation.landscape;
            final enabledExercises =
                widget.enabledExercises ?? const {SrsExerciseType.anki};
            final stepIndex = queueService.stats.cardsStudied;
            final exerciseType = pickSrsExerciseForWord(
              currentWord,
              enabledExercises,
              state.contextWords,
              stepIndex,
            );

            return Stack(
              children: [
                Column(
                  children: [
                    _buildProgressBar(queueService),
                    if (exerciseType != SrsExerciseType.anki)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16.0, vertical: 8.0),
                          child: SrsMinigameCard(
                            key: ValueKey(
                                'smart_srs_${stepIndex}_${currentWord.id}_${exerciseType.name}'),
                            word: currentWord,
                            exerciseType: exerciseType,
                            contextWords: state.contextWords,
                            stepIndex: stepIndex,
                            onCompleted: (rating) =>
                                viewModel.reviewCard(rating),
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Column(
                            children: [
                              Expanded(
                                child: Stack(
                                  children: [
                                    FlashcardWidget(
                                      word: currentWord,
                                      isFlipped: state.isFlipped,
                                      onTap: () => viewModel.flipCard(),
                                      stage: ScriptCurriculumService
                                          .stageForChapter(
                                              currentWord.chapterId),
                                    ),
                                    if (currentItem.type ==
                                            QueueItemType.newCard &&
                                        currentItem.timesSeenInSession == 0)
                                      Positioned(
                                        top: 16,
                                        left: 16,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 6),
                                          decoration: BoxDecoration(
                                            color:
                                                context.statusColors.newCards,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            AppTexts.newCards(lang),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 32),
                              AnimatedOpacity(
                                opacity: state.isFlipped ? 1.0 : 0.0,
                                duration: const Duration(milliseconds: 200),
                                child: IgnorePointer(
                                  ignoring: !state.isFlipped,
                                  child: isLandscape
                                      ? Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: [
                                            Expanded(
                                                child: _buildRatingButton(
                                                    AppTexts.ratingAgain(lang),
                                                    context
                                                        .statusColors.reviewDue,
                                                    0,
                                                    isLandscape,
                                                    viewModel)),
                                            const SizedBox(width: 8),
                                            Expanded(
                                                child: _buildRatingButton(
                                                    AppTexts.ratingHard(lang),
                                                    context
                                                        .statusColors.newCards,
                                                    2,
                                                    isLandscape,
                                                    viewModel)),
                                            const SizedBox(width: 8),
                                            Expanded(
                                                child: _buildRatingButton(
                                                    'OK',
                                                    context
                                                        .statusColors.learned,
                                                    3,
                                                    isLandscape,
                                                    viewModel)),
                                            const SizedBox(width: 8),
                                            Expanded(
                                                child: _buildRatingButton(
                                                    AppTexts.ratingEasy(lang),
                                                    context
                                                        .statusColors.learned,
                                                    4,
                                                    isLandscape,
                                                    viewModel)),
                                          ],
                                        )
                                      : Column(
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                    child: _buildRatingButton(
                                                        AppTexts.ratingAgain(
                                                            lang),
                                                        context.statusColors
                                                            .reviewDue,
                                                        0,
                                                        isLandscape,
                                                        viewModel)),
                                                const SizedBox(width: 16),
                                                Expanded(
                                                    child: _buildRatingButton(
                                                        AppTexts.ratingHard(
                                                            lang),
                                                        context.statusColors
                                                            .newCards,
                                                        2,
                                                        isLandscape,
                                                        viewModel)),
                                              ],
                                            ),
                                            const SizedBox(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                    child: _buildRatingButton(
                                                        'OK',
                                                        context.statusColors
                                                            .learned,
                                                        3,
                                                        isLandscape,
                                                        viewModel)),
                                                const SizedBox(width: 16),
                                                Expanded(
                                                    child: _buildRatingButton(
                                                        AppTexts.ratingEasy(
                                                            lang),
                                                        context.statusColors
                                                            .learned,
                                                        4,
                                                        isLandscape,
                                                        viewModel)),
                                              ],
                                            ),
                                          ],
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                if (state.isBannerVisible)
                  Positioned(
                    top: 20,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                        decoration: BoxDecoration(
                          color: context.statusColors.learned,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: context.statusColors.learned
                                  .withValues(alpha: 0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            )
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.local_fire_department,
                                color: Colors.white),
                            const SizedBox(width: 8),
                            Text(
                              AppTexts.doingGreatBanner(lang),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildProgressBar(SmartQueueService service) {
    final stats = service.stats;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _StatBadge(
            icon: Icons.new_releases,
            count: stats.newWordsStudied,
            color: context.statusColors.newCards,
          ),
          _StatBadge(
            icon: Icons.repeat,
            count: stats.reviewedCount,
            color: context.statusColors.reviewDue,
          ),
          _StatBadge(
            icon: Icons.check_circle,
            count: stats.cardsStudied,
            color: context.statusColors.learned,
          ),
        ],
      ),
    );
  }

  Widget _buildRatingButton(String text, Color color, int rating,
      bool isLandscape, SmartStudyViewModel viewModel) {
    return SizedBox(
      height: isLandscape ? null : 64,
      child: ElevatedButton(
        onPressed: () => viewModel.reviewCard(rating),
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withValues(alpha: 0.1),
          foregroundColor: color,
          elevation: 0,
          padding: EdgeInsets.symmetric(vertical: isLandscape ? 12 : 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(isLandscape ? 16 : 20),
            side: BorderSide(color: color.withValues(alpha: 0.3), width: 1.5),
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            softWrap: false,
          ),
        ),
      ),
    );
  }

  Future<void> _showExitSummary() async {
    final state = ref.read(smartStudyViewModelProvider).value;
    if (state == null || state.queueService == null) return;

    final stats = state.queueService!.stats;
    final streak = await ref.read(streakServiceProvider).getStreak();

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => SummaryScreen(
          totalCards: stats.cardsStudied,
          newWords: stats.newWordsStudied,
          reviewedCards: stats.reviewedCount,
          learnedCards:
              0, // SmartQueue doesn't track this perfectly for summary
          currentStreak: streak,
          // onContinue
        ),
      ),
    );
  }

  Future<void> _showSaveExitDialog(BuildContext context) async {
    final lang = ref.read(languageProvider);
    final exitResult = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppTexts.pauseReviewTitle(lang)),
        content: Text(AppTexts.pauseReviewBody(lang)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop('cancel'),
            child: Text(AppTexts.cancel(lang)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop('discard'),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(AppTexts.discardChanges(lang)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop('save'),
            style: ElevatedButton.styleFrom(
              backgroundColor: context.themePrimary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(AppTexts.saveAndExit(lang)),
          ),
        ],
      ),
    );

    if (exitResult == 'save') {
      await ref.read(smartStudyViewModelProvider.notifier).commitSession();
      if (!mounted) return;
      Navigator.of(this.context).pop(true);
    } else if (exitResult == 'discard') {
      await ref.read(smartStudyViewModelProvider.notifier).discardSession();
      if (!mounted) return;
      Navigator.of(this.context).pop(true);
    }
  }
}

class _StatBadge extends StatelessWidget {
  const _StatBadge({
    required this.icon,
    required this.count,
    required this.color,
  });

  final IconData icon;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            count.toString(),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
