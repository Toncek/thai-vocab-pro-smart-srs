import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thai_vocab_pro/data/database/app_database.dart';
import 'package:thai_vocab_pro/data/repositories/vocab_repository.dart';
import 'package:thai_vocab_pro/services/srs_service.dart';
import 'package:thai_vocab_pro/services/streak_service.dart';
import 'package:thai_vocab_pro/ui/theme/app_theme.dart';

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
          backgroundColor: AppTheme.background,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: BackButton(
              onPressed: () => _showSaveExitDialog(context),
              color: AppTheme.textPrimary,
            ),
            title: Text(
              widget.chapterName,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            centerTitle: true,
            actions: [
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: AppTheme.textPrimary),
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
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 32),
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
                          ? _buildRatingButtons()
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
                backgroundColor: AppTheme.textSecondary.withValues(alpha: 0.2),
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppTheme.primary),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Text(
            '${currentIndex + 1} / ${widget.words.length}',
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingButtons() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
      child: Column(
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
              _buildRatingButton('OK', 3, AppTheme.primary),
              const SizedBox(width: 12),
              _buildRatingButton('Ľahké', 4, const Color(0xFF10B981)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRatingButton(String text, int rating, Color color) {
    return Expanded(
      child: ElevatedButton(
        onPressed: () => _onRatingPressed(rating),
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withValues(alpha: 0.1),
          foregroundColor: color,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 24),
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
<<<<<<< optimize-batch-updates-17152061489119858791
      await repo.updateCardProgressBatch(_pendingProgress.values.toList());
=======
      await repo.updateMultipleCardProgress(_pendingProgress.values);
>>>>>>> main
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
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_outline,
                    color: AppTheme.primary, size: 48),
              ),
              const SizedBox(height: 24),
              const Text(
                'Zhrnutie',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 24),
              _summaryRow('Celkom kariet', currentIndex, AppTheme.textPrimary),
              const SizedBox(height: 8),
              _summaryRow('Opakovaných', _reviewCount, AppTheme.reviewDue),
              const SizedBox(height: 8),
              _summaryRow('Naučených (Ľahké)', _learnedCount, AppTheme.learned),
              const SizedBox(height: 16),
              if (streak > 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF97316).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.local_fire_department,
                          color: Color(0xFFF97316), size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Aktuálny streak: $streak ${streak == 1 ? 'deň' : 'dní'}',
                        style: const TextStyle(
                          color: Color(0xFFF97316),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Close dialog
                    Navigator.of(context).pop(true); // Go back
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: const Text('Dokončiť',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryRow(String label, int count, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style:
                const TextStyle(fontSize: 16, color: AppTheme.textSecondary)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12)),
          child: Text(
            '$count',
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.bold, color: color),
          ),
        ),
      ],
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
          content: const Text(
              'Chcete trvale uložiť progres z tohto sedenia, alebo ho zahodiť?'),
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
                    backgroundColor: AppTheme.primary,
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

class FlashcardWidget extends StatefulWidget {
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
  State<FlashcardWidget> createState() => _FlashcardWidgetState();
}

class _FlashcardWidgetState extends State<FlashcardWidget>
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
    } else if (!widget.isFlipped && oldWidget.isFlipped) {
      _controller.reverse();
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
                color: Colors.white,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.textPrimary.withValues(alpha: 0.05),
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              widget.word.cz,
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            if (widget.word.sk != widget.word.cz) ...[
              const SizedBox(height: 16),
              Text(
                widget.word.sk,
                style: const TextStyle(
                  fontSize: 20,
                  fontStyle: FontStyle.italic,
                  color: AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 48),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.touch_app,
                      size: 16, color: AppTheme.textSecondary),
                  SizedBox(width: 8),
                  Text('Ťukni pre otočenie',
                      style: TextStyle(
                          color: AppTheme.textSecondary, fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBack() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              widget.word.czph,
              style: const TextStyle(
                fontSize: 48,
                height: 1.2,
                fontWeight: FontWeight.bold,
                color: AppTheme.primary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Text(
              widget.word.th,
              style: GoogleFonts.sarabun(
                fontSize: 28,
                color: AppTheme.textSecondary,
                height: 1.8,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
