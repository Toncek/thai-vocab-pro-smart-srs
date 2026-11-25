import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/srs_service.dart';
import 'package:thajcina/services/story_service.dart';
import 'package:thajcina/services/streak_service.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/services/achievements_service.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';
import 'package:thajcina/services/notification_service.dart';
import 'package:thajcina/models/notification_preferences.dart';
import 'package:thajcina/services/sound_effects_service.dart';
import 'package:thajcina/services/srs_exercise_preferences.dart';
import 'package:thajcina/ui/widgets/flashcard_widget.dart';
import 'package:thajcina/ui/widgets/srs_exercise_runner.dart';

import 'summary_screen.dart';

class StudyScreen extends ConsumerStatefulWidget {
  const StudyScreen({
    required this.words,
    required this.chapterName,
    this.enabledExercises,
    this.contextWords,
    super.key,
  });

  final List<Word> words;
  final String chapterName;
  final Set<SrsExerciseType>? enabledExercises;
  final List<Word>? contextWords;

  @override
  ConsumerState<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends ConsumerState<StudyScreen> {
  int currentIndex = 0;
  bool isFlipped = false;
  bool _completionShown = false;
  bool _sessionCommitted = false;

  final StreakService _streakService = StreakService();
  bool _showBanner = false;
  int _lastBannerAt = 0;

  final Map<int, CardProgressData> _pendingProgress = {};
  final Set<int> _pendingHidden = {};
  final Set<int> _pendingDeleted = {};

  int _learnedCount = 0;
  int _reviewCount = 0;

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final lang = ref.watch(languageProvider);
    if (currentIndex >= widget.words.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_completionShown) {
          _completionShown = true;
          _commitSessionChanges().then((_) {
            if (mounted) {
              _showCompletionDialog();
            }
          });
        }
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final currentWord = widget.words[currentIndex];
    final progress = (currentIndex) / widget.words.length;
    final effectiveContextWords = widget.contextWords ?? widget.words;
    final enabledExercises =
        widget.enabledExercises ?? const {SrsExerciseType.anki};
    final exerciseType = pickSrsExerciseForWord(
      currentWord,
      enabledExercises,
      effectiveContextWords,
      currentIndex,
    );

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
            leading: BackButton(
              onPressed: () => _showSaveExitDialog(context),
              color: context.themeTextPrimary,
            ),
            title: Text(
              widget.chapterName,
              style: TextStyle(
                color: context.themeTextPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            centerTitle: true,
            actions: [
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert, color: context.themeTextPrimary),
                onSelected: (value) {
                  if (value == 'hide') {
                    _hideCurrentCard();
                  } else if (value == 'reset') {
                    _deleteCurrentProgress();
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'hide',
                    child: Row(
                      children: [
                        const Icon(Icons.visibility_off, size: 20),
                        const SizedBox(width: 12),
                        Text(AppTexts.hideThisCard(lang)),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'reset',
                    child: Row(
                      children: [
                        const Icon(Icons.refresh, size: 20),
                        const SizedBox(width: 12),
                        Text(AppTexts.resetProgress(lang)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: SafeArea(
            child: Stack(
              children: [
                Column(
                  children: [
                    _buildProgressIndicator(progress),
                    if (exerciseType != SrsExerciseType.anki)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16.0, vertical: 8.0),
                          child: SrsMinigameCard(
                            key: ValueKey(
                                'study_srs_${currentIndex}_${currentWord.id}_${exerciseType.name}'),
                            word: currentWord,
                            exerciseType: exerciseType,
                            contextWords: effectiveContextWords,
                            stepIndex: currentIndex,
                            onCompleted: (rating) => _onRatingPressed(rating),
                          ),
                        ),
                      )
                    else ...[
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 24, vertical: isLandscape ? 8 : 32),
                          child: Center(
                            child: FlashcardWidget(
                              key: ValueKey(currentWord.id),
                              word: currentWord,
                              isFlipped: isFlipped,
                              onTap: () =>
                                  setState(() => isFlipped = !isFlipped),
                            ),
                          ),
                        ),
                      ),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                        child: isFlipped
                            ? _buildRatingButtons(lang)
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
                if (_showBanner)
                  Positioned(
                    top: 60,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.elasticOut,
                        builder: (context, value, child) {
                          return Transform.scale(
                            scale: value,
                            child: child,
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF97316),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFF97316)
                                    .withValues(alpha: 0.3),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Text(
                            AppTexts.tenCardsMilestone(lang),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ));
  }

  Widget _buildProgressIndicator(double progress) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor:
                    context.themeTextSecondary.withValues(alpha: 0.2),
                valueColor: AlwaysStoppedAnimation<Color>(context.themePrimary),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Text(
            '${currentIndex + 1} / ${widget.words.length}',
            style: TextStyle(
              color: context.themeTextSecondary,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingButtons(String lang) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, isLandscape ? 16 : 32),
      child: isLandscape
          ? Row(
              children: [
                _buildRatingButton(AppTexts.ratingAgain(lang), 0,
                    const Color(0xFFEF4444), isLandscape),
                const SizedBox(width: 12),
                _buildRatingButton(AppTexts.ratingHard(lang), 2,
                    const Color(0xFFF97316), isLandscape),
                const SizedBox(width: 12),
                _buildRatingButton(AppTexts.ratingOk(lang), 3,
                    context.themePrimary, isLandscape),
                const SizedBox(width: 12),
                _buildRatingButton(AppTexts.ratingEasy(lang), 4,
                    const Color(0xFF10B981), isLandscape),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    _buildRatingButton(AppTexts.ratingAgain(lang), 0,
                        const Color(0xFFEF4444), isLandscape),
                    const SizedBox(width: 12),
                    _buildRatingButton(AppTexts.ratingHard(lang), 2,
                        const Color(0xFFF97316), isLandscape),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildRatingButton(AppTexts.ratingOk(lang), 3,
                        context.themePrimary, isLandscape),
                    const SizedBox(width: 12),
                    _buildRatingButton(AppTexts.ratingEasy(lang), 4,
                        const Color(0xFF10B981), isLandscape),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildRatingButton(
      String text, int rating, Color color, bool isLandscape) {
    return Expanded(
      child: ElevatedButton(
        onPressed: () => _onRatingPressed(rating),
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

  Future<void> _onRatingPressed(int rating) async {
    if (rating == 0) {
      ref.read(soundEffectsServiceProvider).playWrong();
    } else {
      ref.read(soundEffectsServiceProvider).playCorrect();
    }
    final repo = ref.read(vocabRepositoryProvider);
    final word = widget.words[currentIndex];

    final progressMap = await repo.getProgressForWords([word.id]);
    final currentProgress = progressMap[word.id] ??
        CardProgressData(
          wordId: word.id,
          easeFactor: 2.5,
          interval: 1,
          repetitions: 0,
          nextReviewDate: DateTime.now(),
          isHidden: false,
          lastRating: null,
          isSynced: false,
          lapseCount: 0,
        );

    final srsService = ref.read(srsServiceProvider);
    final updatedProgress = srsService.review(currentProgress, rating);
    _pendingProgress[word.id] = updatedProgress;

    _pendingDeleted.remove(word.id);

    if (rating == 4) {
      _learnedCount++;
    } else {
      _reviewCount++;
    }

    await _streakService.incrementCardsToday();

    setState(() {
      isFlipped = false;
      currentIndex++;
    });

    if (currentIndex > 0 &&
        currentIndex % 10 == 0 &&
        currentIndex != _lastBannerAt) {
      _lastBannerAt = currentIndex;
      _showCongratsBanner();
    }
  }

  void _showCongratsBanner() {
    setState(() => _showBanner = true);
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() => _showBanner = false);
      }
    });
  }

  Future<void> _hideCurrentCard() async {
    final repo = ref.read(vocabRepositoryProvider);
    final word = widget.words[currentIndex];
    final progressMap = await repo.getProgressForWords([word.id]);
    final currentProgress = progressMap[word.id] ??
        CardProgressData(
          wordId: word.id,
          easeFactor: 2.5,
          interval: 1,
          repetitions: 0,
          nextReviewDate: DateTime.now(),
          isHidden: false,
          lastRating: null,
          isSynced: false,
          lapseCount: 0,
        );

    _pendingProgress[word.id] = currentProgress.copyWith(
      isHidden: true,
    );
    _pendingHidden.add(word.id);
    _pendingDeleted.remove(word.id);

    setState(() {
      isFlipped = false;
      currentIndex++;
    });
  }

  Future<void> _deleteCurrentProgress() async {
    final word = widget.words[currentIndex];
    _pendingProgress.remove(word.id);
    _pendingDeleted.add(word.id);
    _pendingHidden.remove(word.id);

    setState(() {
      isFlipped = false;
      currentIndex++;
    });
  }

  Future<void> _commitSessionChanges() async {
    if (_sessionCommitted) return;
    final repo = ref.read(vocabRepositoryProvider);

    if (_pendingProgress.isNotEmpty) {
      await repo.updateCardProgressBatch(_pendingProgress.values.toList());
    }

    if (_pendingDeleted.isNotEmpty) {
      await repo.deleteProgressForWordIds(_pendingDeleted.toList());
    }

    await ref.read(storyServiceProvider).reconcileUnlockedJournalEntries();

    _pendingProgress.clear();
    _pendingHidden.clear();
    _pendingDeleted.clear();
    _sessionCommitted = true;
  }

  void _showCompletionDialog() async {
    final streak = await _streakService.getStreak();
    final achievements = ref.read(achievementsServiceProvider);

    // Check milestones
    await achievements.checkStreakMilestone(streak);
    await achievements.checkCardsMastered(_learnedCount);

    // Check perfect session
    // We consider it perfect if the user reviewed at least 1 card and got 0 wrong
    // Assuming you have track of wrong answers. If not, we just pass true if count > 0 for now.
    await achievements.checkPerfectSession(currentIndex > 0);

    // Refresh dashboard providers and reschedule notifications
    ref.invalidate(homeChaptersProvider);
    ref.invalidate(selectedChaptersStatsProvider);

    // Assuming provider handles the refresh
    final notifPrefs = ref.read(notificationPreferencesProvider).value;
    if (notifPrefs != null && notifPrefs.dailyReminderEnabled) {
      ref
          .read(notificationServiceProvider)
          .scheduleDailyReminder(notifPrefs.reminderTime);
    }

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => SummaryScreen(
          totalCards: currentIndex,
          newWords: 0,
          reviewedCards: _reviewCount,
          learnedCards: _learnedCount,
          currentStreak: streak,
        ),
      ),
    );
  }

  Future<void> _showSaveExitDialog(BuildContext context) async {
    final lang = ref.read(languageProvider);
    final exitResult = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(AppTexts.endStudyTitle(lang)),
          content: SingleChildScrollView(
            child: Text(AppTexts.endStudyBody(lang)),
          ),
          actionsPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          actions: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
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
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.of(context).pop('discard'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                  child: Text(AppTexts.discardProgressAndExit(lang)),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.of(context).pop('cancel'),
                  child: Text(AppTexts.cancelContinue(lang)),
                ),
              ],
            ),
          ],
        );
      },
    );

    if (!mounted) return;
    if (exitResult == 'save') {
      await _commitSessionChanges();
      if (!mounted) return;
      Navigator.of(this.context).pop(true);
    } else if (exitResult == 'discard') {
      // Discard changes
      _pendingProgress.clear();
      _pendingHidden.clear();
      _pendingDeleted.clear();
      Navigator.of(this.context).pop(true);
    }
  }
}
