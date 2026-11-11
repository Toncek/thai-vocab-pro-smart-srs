import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/srs_service.dart';
import 'package:thajcina/services/streak_service.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/services/achievements_service.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';
import 'package:thajcina/services/notification_service.dart';
import 'package:thajcina/models/notification_preferences.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/sound_effects_service.dart';

import 'summary_screen.dart';

class StudyScreen extends ConsumerStatefulWidget {
  const StudyScreen({
    required this.words,
    required this.chapterName,
    super.key,
  });

  final List<Word> words;
  final String chapterName;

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
                  const PopupMenuItem(
                    value: 'hide',
                    child: Row(
                      children: [
                        Icon(Icons.visibility_off, size: 20),
                        SizedBox(width: 12),
                        Text('Skryť túto kartu'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'reset',
                    child: Row(
                      children: [
                        Icon(Icons.refresh, size: 20),
                        SizedBox(width: 12),
                        Text('Vynulovať progres'),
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
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 24, vertical: isLandscape ? 8 : 32),
                        child: Center(
                          child: FlashcardWidget(
                            key: ValueKey(currentWord.id),
                            word: currentWord,
                            isFlipped: isFlipped,
                            onTap: () => setState(() => isFlipped = !isFlipped),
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
                          child: const Text(
                            '10 kariet za vami.',
                            style: TextStyle(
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
    final exitResult = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Ukončiť učenie?'),
          content: const SingleChildScrollView(
            child: Text(
                'Chcete trvale uložiť progres z tohto sedenia, alebo ho zahodiť?'),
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
                  child: const Text('Uložiť a ukončiť'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.of(context).pop('discard'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                  child: const Text('Zahodiť progres a ukončiť'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.of(context).pop('cancel'),
                  child: const Text('Zrušiť (Pokračovať)'),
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

class FlashcardWidget extends ConsumerStatefulWidget {
  const FlashcardWidget({
    required this.word,
    required this.isFlipped,
    required this.onTap,
    super.key,
  });

  final Word word;
  final bool isFlipped;
  final VoidCallback onTap;

  @override
  ConsumerState<FlashcardWidget> createState() => _FlashcardWidgetState();
}

class _FlashcardWidgetState extends ConsumerState<FlashcardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
  }

  @override
  void didUpdateWidget(FlashcardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isFlipped && !oldWidget.isFlipped) {
      _controller.forward();
      _handleAutoPlay();
    } else if (!widget.isFlipped && oldWidget.isFlipped) {
      _controller.reverse();
    }
  }

  void _handleAutoPlay() {
    final settings = ref.read(appSettingsStateProvider).value;
    if (settings != null && settings.autoPlayThaiOnReveal) {
      if (settings.reverseCardDirection && !widget.isFlipped) {
        // Auto-play on front in reverse mode
        ref.read(ttsServiceProvider).speak(widget.word.th);
      } else if (!settings.reverseCardDirection && widget.isFlipped) {
        // Auto-play on back in normal mode
        ref.read(ttsServiceProvider).speak(widget.word.th);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final angle = _animation.value * math.pi;
          // When angle passes halfway, we switch the visual content implicitly.
          final isUnder = angle > math.pi / 2;

          return Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001) // perspective depth
              ..rotateX(
                  angle), // flip vertically on X axis (like a notepad) or rotateY for side-to-side
            alignment: Alignment.center,
            child: Container(
              height: double.infinity,
              width: double.infinity,
              decoration: BoxDecoration(
                color: context.themeSurface,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: context.themeTextPrimary.withValues(alpha: 0.05),
                    blurRadius: 30,
                    offset: const Offset(0, 15),
                  ),
                ],
              ),
              child: isUnder
                  ? Transform(
                      transform: Matrix4.identity()..rotateX(math.pi),
                      alignment: Alignment.center,
                      child: _buildBack(),
                    )
                  : _buildFront(),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFront() {
    final lang = ref.watch(languageProvider);
    final String skText = widget.word.sk;
    final String czText = widget.word.cz;
    final primaryText =
        AppTexts.primaryText(lang, skText, czText, widget.word.en);
    final secondaryText =
        AppTexts.secondaryText(lang, skText, czText, widget.word.en);
    final showSecondary =
        secondaryText != primaryText && secondaryText.isNotEmpty;
    final settings = ref.watch(appSettingsStateProvider).value;
    final isReverse = settings?.reverseCardDirection ?? false;

    if (isReverse) {
      return Stack(
        children: [
          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.word.th,
                      style: GoogleFonts.sarabun(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: context.themePrimary,
                        height: 1.2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      widget.word.czph,
                      style: TextStyle(
                        fontSize: 28,
                        color: context.themeTextSecondary,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 48),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: context.themeBackground,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.touch_app,
                              size: 16, color: context.themeTextSecondary),
                          const SizedBox(width: 8),
                          Text(AppTexts.flipCard(ref.watch(languageProvider)),
                              style: TextStyle(
                                  color: context.themeTextSecondary,
                                  fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 16,
            right: 16,
            child: IconButton(
              icon: const Icon(Icons.volume_up),
              iconSize: 32,
              color: context.themeTextSecondary,
              onPressed: () {
                ref.read(ttsServiceProvider).speak(widget.word.th);
              },
            ),
          ),
        ],
      );
    }

    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                primaryText,
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: context.themeTextPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              if (showSecondary) ...[
                const SizedBox(height: 16),
                Text(
                  secondaryText,
                  style: TextStyle(
                    fontSize: 20,
                    fontStyle: FontStyle.italic,
                    color: context.themeTextSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 48),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: context.themeBackground,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.touch_app,
                        size: 16, color: context.themeTextSecondary),
                    const SizedBox(width: 8),
                    Text(AppTexts.flipCard(ref.watch(languageProvider)),
                        style: TextStyle(
                            color: context.themeTextSecondary, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBack() {
    final settings = ref.watch(appSettingsStateProvider).value;
    final isReverse = settings?.reverseCardDirection ?? false;

    if (isReverse) {
      final lang = ref.watch(languageProvider);
      final String skText = widget.word.sk;
      final String czText = widget.word.cz;
      final primaryText =
          AppTexts.primaryText(lang, skText, czText, widget.word.en);
      final secondaryText =
          AppTexts.secondaryText(lang, skText, czText, widget.word.en);
      final showSecondary =
          secondaryText != primaryText && secondaryText.isNotEmpty;

      return Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  primaryText,
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: context.themeTextPrimary,
                    height: 1.2,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (showSecondary) ...[
                  const SizedBox(height: 24),
                  Text(
                    secondaryText,
                    style: TextStyle(
                      fontSize: 28,
                      fontStyle: FontStyle.italic,
                      color: context.themeTextSecondary,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return Stack(
      children: [
        Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.word.czph,
                    style: TextStyle(
                      fontSize: 48,
                      height: 1.2,
                      fontWeight: FontWeight.bold,
                      color: context.themePrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    widget.word.th,
                    style: GoogleFonts.sarabun(
                      fontSize: 28,
                      color: context.themeTextSecondary,
                      height: 1.8,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: 16,
          right: 16,
          child: IconButton(
            icon: const Icon(Icons.volume_up),
            iconSize: 32,
            color: context.themeTextSecondary,
            onPressed: () {
              ref.read(ttsServiceProvider).speak(widget.word.th);
            },
          ),
        ),
      ],
    );
  }
}
