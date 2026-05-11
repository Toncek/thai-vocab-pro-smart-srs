import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/smart_queue_service.dart';
import 'package:thajcina/services/srs_service.dart';
import 'package:thajcina/services/streak_service.dart';
import 'package:thajcina/ui/screens/study_screen.dart' show FlashcardWidget;
import 'package:thajcina/ui/theme/app_theme.dart';
import 'summary_screen.dart';

/// An infinite, mixed-chapter study session powered by [SmartQueueService].
///
/// Cards are never permanently removed — they recycle with progressive spacing.
/// The session continues until the user exits.
class SmartStudyScreen extends ConsumerStatefulWidget {
  const SmartStudyScreen({required this.selectedChapterIds, super.key});

  final List<int> selectedChapterIds;

  @override
  ConsumerState<SmartStudyScreen> createState() => _SmartStudyScreenState();
}

class _SmartStudyScreenState extends ConsumerState<SmartStudyScreen> {
  SmartQueueService? _queueService;
  final StreakService _streakService = StreakService();
  bool _isLoading = true;
  bool _isFlipped = false;
  String? _errorMessage;

  // Banner animation
  bool _showBanner = false;
  int _lastBannerAt = 0;

  @override
  void initState() {
    super.initState();
    _initializeQueue();
  }

  Future<void> _initializeQueue() async {
    try {
      final repo = ref.read(vocabRepositoryProvider);
      final srsService = ref.read(srsServiceProvider);
      final service = SmartQueueService(
        repo: repo,
        srsService: srsService,
        chapterIds: widget.selectedChapterIds,
      );
      await service.initialize();
      if (mounted) {
        setState(() {
          _queueService = service;
          _isLoading = false;
        });
      }
    } catch (e, st) {
      debugPrint('Initialization error: $e\n$st');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage =
              'Vyskytla sa neočakávaná chyba. Skúste to prosím znova.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    if (_isLoading) {
      return _buildLoadingView(context);
    }

    if (_errorMessage != null) {
      return _buildErrorView(context);
    }

    final service = _queueService!;
    final currentItem = service.currentCard;

    if (currentItem == null) {
      return _buildEmptyQueueView(context);
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _showExitDialog();
      },
      child: Scaffold(
        backgroundColor: context.themeBackground,
        appBar: _buildAppBar(),
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  _buildProgressBar(),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 32,
                      ),
                      child: Center(child: _buildFlashcardArea(currentItem)),
                    ),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    child: _isFlipped
                        ? _buildRatingButtons()
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
              if (_showBanner) _buildCongratsBanner(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingView(BuildContext context) {
    return Scaffold(
      backgroundColor: context.themeBackground,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: context.themePrimary),
            const SizedBox(height: 16),
            Text(
              'Pripravujem karty…',
              style: TextStyle(color: context.themeTextSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView(BuildContext context) {
    return Scaffold(
      backgroundColor: context.themeBackground,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _errorMessage!,
            style: const TextStyle(color: Colors.red),
          ),
        ),
      ),
    );
  }

    return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          _showExitDialog();
        },
        child: Scaffold(
          backgroundColor: context.themeBackground,
          appBar: _buildAppBar(),
          body: SafeArea(
            child: Stack(
              children: [
                Column(
                  children: [
                    _buildProgressBar(),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 24, vertical: isLandscape ? 8 : 32),
                        child: Center(
                          child: Stack(
                            children: [
                              FlashcardWidget(
                                key: ValueKey(
                                    '${currentItem.word.id}_${currentItem.timesSeenInSession}'),
                                word: currentItem.word,
                                isFlipped: _isFlipped,
                                onTap: () =>
                                    setState(() => _isFlipped = !_isFlipped),
                              ),
                              // "New" badge for brand new words
                              if (currentItem.type == QueueItemType.newCard &&
                                  currentItem.timesSeenInSession == 0)
                                Positioned(
                                  top: 16,
                                  left: 16,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: context.statusColors.newCards,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.auto_awesome,
                                            size: 14, color: Colors.white),
                                        SizedBox(width: 4),
                                        Text('Nové',
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700)),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      child: _isFlipped
                          ? _buildRatingButtons(isLandscape: isLandscape)
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
                // Animated banner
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
  Widget _buildEmptyQueueView(BuildContext context) {
    return Scaffold(
      backgroundColor: context.themeBackground,
      appBar: _buildAppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Žiadne karty na učenie.\nZvoľte iné kapitoly.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, color: context.themeTextSecondary),
          ),
        ),
      ),
    );
  }

  Widget _buildFlashcardArea(QueueItem currentItem) {
    return Stack(
      children: [
        FlashcardWidget(
          key: ValueKey(
            '${currentItem.word.id}_${currentItem.timesSeenInSession}',
          ),
          word: currentItem.word,
          isFlipped: _isFlipped,
          onTap: () => setState(() => _isFlipped = !_isFlipped),
        ),
        if (currentItem.type == QueueItemType.newCard &&
            currentItem.timesSeenInSession == 0)
          Positioned(
            top: 16,
            left: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: context.statusColors.newCards,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome, size: 14, color: Colors.white),
                  SizedBox(width: 4),
                  Text(
                    'Nové',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCongratsBanner() {
    return Positioned(
      top: 60,
      left: 0,
      right: 0,
      child: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 400),
          curve: Curves.elasticOut,
          builder: (context, value, child) {
            return Transform.scale(scale: value, child: child);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF97316),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFF97316).withValues(alpha: 0.3),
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
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: BackButton(
        onPressed: () => _showExitDialog(),
        color: context.themeTextPrimary,
      ),
      title: Column(
        children: [
          Text(
            'Miešané učenie',
            style: TextStyle(
              color: context.themeTextPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            '${widget.selectedChapterIds.length} kategórií',
            style: TextStyle(
              color: context.themeTextSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
      centerTitle: true,
      actions: [
        if (_queueService?.currentCard != null)
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: context.themeTextPrimary),
            onSelected: (value) {
              if (value == 'hide') {
                _hideCurrentCard();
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
            ],
          ),
      ],
    );
  }

  Future<void> _hideCurrentCard() async {
    final service = _queueService!;
    final repo = ref.read(vocabRepositoryProvider);
    final currentItem = service.currentCard;

    if (currentItem != null) {
      final updatedProgress = currentItem.progress.copyWith(isHidden: true);
      await repo.updateCardProgress(updatedProgress);
      // Skip without rating to hide it
      await service.skipAndHideCurrent();
      if (mounted) {
        setState(() {
          _isFlipped = false;
        });
      }
    }
  }

  Future<void> _showExitDialog() async {
    final exitResult = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text('Ukončiť učenie?'),
          content: const SingleChildScrollView(
            child: Text(
              'Chcete trvale uložiť progres z tohto sedenia, alebo ho zahodiť?',
            ),
          ),
          actionsPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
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
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Uložiť a ukončiť'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.of(context).pop('discard'),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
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
      _showExitSummary();
    } else if (exitResult == 'discard') {
      if (_queueService != null) {
        await _queueService!.discardSession();
      }
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    }
  }

  Widget _buildProgressBar() {
    final stats = _queueService!.stats;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: stats.cardsStudied == 0
                    ? 0
                    : (stats.cardsStudied % 20) / 20, // cycles every 20 cards
                minHeight: 8,
                backgroundColor: context.themeTextSecondary.withValues(
                  alpha: 0.2,
                ),
                valueColor: AlwaysStoppedAnimation<Color>(context.themePrimary),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Text(
            '${stats.cardsStudied} kariet',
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

  Widget _buildRatingButtons({bool isLandscape = false}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, isLandscape ? 8 : 32),
      child: isLandscape
          ? Row(
              children: [
                _buildRatingButton('Znovu', 0, const Color(0xFFEF4444), isLandscape: true),
                const SizedBox(width: 8),
                _buildRatingButton('Náročné', 2, const Color(0xFFF97316), isLandscape: true),
                const SizedBox(width: 8),
                _buildRatingButton('OK', 3, context.themePrimary, isLandscape: true),
                const SizedBox(width: 8),
                _buildRatingButton('Ľahké', 4, const Color(0xFF10B981), isLandscape: true),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    _buildRatingButton('Znovu', 0, const Color(0xFFEF4444)),
                    const SizedBox(width: 12),
                    _buildRatingButton('Náročné', 2, const Color(0xFFF97316)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildRatingButton('OK', 3, context.themePrimary),
                    const SizedBox(width: 12),
                    _buildRatingButton('Ľahké', 4, const Color(0xFF10B981)),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildRatingButton(String text, int rating, Color color, {bool isLandscape = false}) {
    return Expanded(
      child: ElevatedButton(
        onPressed: () => _onRatingPressed(rating),
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withValues(alpha: 0.1),
          foregroundColor: color,
          elevation: 0,
          padding: EdgeInsets.symmetric(vertical: isLandscape ? 12 : 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: color.withValues(alpha: 0.3), width: 1.5),
          ),
        ),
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
    );
  }

  Future<void> _onRatingPressed(int rating) async {
    final service = _queueService!;
    await service.advance(rating);

    // Track streak
    await _streakService.incrementCardsToday();

    if (mounted) {
      setState(() {
        _isFlipped = false;
      });
    }

    // Check banner trigger (every 10 cards)
    final studied = service.stats.cardsStudied;
    if (studied > 0 && studied % 10 == 0 && studied != _lastBannerAt) {
      _lastBannerAt = studied;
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

  Future<void> _showExitSummary() async {
    final stats = _queueService!.stats;
    final streak = await _streakService.getStreak();

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => SummaryScreen(
          totalCards: stats.cardsStudied,
          newWords: stats.newWordsStudied,
          reviewedCards: stats.reviewedCount,
          learnedCards: stats.learnedCount,
          currentStreak: streak,
        ),
      ),
    );
  }
}
