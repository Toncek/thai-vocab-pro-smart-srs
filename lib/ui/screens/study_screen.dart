import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thai_vocab_pro/data/database/app_database.dart';
import 'package:thai_vocab_pro/data/repositories/vocab_repository.dart';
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

  final Map<int, CardProgressData> _pendingProgress = {};
  final Set<int> _pendingHidden = {};
  final Set<int> _pendingDeleted = {};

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

    return Scaffold(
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
        child: Column(
          children: [
            _buildProgressIndicator(progress),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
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
              child: isFlipped ? _buildRatingButtons() : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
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
                valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildRatingButton('Znova', 0, const Color(0xFFEF4444)),
          _buildRatingButton('Ťažko', 2, const Color(0xFFF97316)),
          _buildRatingButton('Dobre', 3, AppTheme.primary),
          _buildRatingButton('Ľahko', 4, const Color(0xFF10B981)),
        ],
      ),
    );
  }

  Widget _buildRatingButton(String text, int rating, Color color) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ElevatedButton(
          onPressed: () => _onRatingPressed(rating),
          style: ElevatedButton.styleFrom(
            backgroundColor: color.withValues(alpha: 0.1),
            foregroundColor: color,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: color.withValues(alpha: 0.3), width: 1.5),
            ),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 15,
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
    final repo = ref.read(vocabRepositoryProvider);
    final word = widget.words[currentIndex];

    final progressMap = await repo.getProgressForWords([word.id]);
    final currentProgress = progressMap[word.id] ?? CardProgressData(
      wordId: word.id,
      easeFactor: 2.5,
      interval: 1,
      repetitions: 0,
      nextReviewDate: DateTime.now(),
      isHidden: false,
      lastRating: null,
      isSynced: false,
    );

    final updatedProgress = SrsService.processRating(currentProgress, rating);
    _pendingProgress[word.id] = updatedProgress;
    _pendingDeleted.remove(word.id);

    setState(() {
      isFlipped = false;
      currentIndex++;
    });
  }

  Future<void> _hideCurrentCard() async {
    final repo = ref.read(vocabRepositoryProvider);
    final word = widget.words[currentIndex];
    final progressMap = await repo.getProgressForWords([word.id]);
    final currentProgress = progressMap[word.id] ?? CardProgressData(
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
      await repo.updateMultipleCardProgress(_pendingProgress.values);
    }

    if (_pendingDeleted.isNotEmpty) {
      await repo.deleteProgressForWordIds(_pendingDeleted.toList());
    }

    _pendingProgress.clear();
    _pendingHidden.clear();
    _pendingDeleted.clear();
    _sessionCommitted = true;
  }

  void _showCompletionDialog() {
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
                  color: AppTheme.learned.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded, color: AppTheme.learned, size: 48),
              ),
              const SizedBox(height: 24),
              const Text(
                'Výborne! 🎉',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 12),
              Text(
                'Prešli ste ${widget.words.length} kariet.',
                style: const TextStyle(fontSize: 16, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Close dialog
                    Navigator.of(context).pop(); // Go back
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: const Text('Dokončiť', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showSaveExitDialog(BuildContext context) async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Uložiť a skončiť?'),
          content: const Text('Progress sa uloží a môžete kedykoľvek pokračovať.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Zrušiť'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Trvale uložiť'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;
    if (shouldExit == true) {
      await _commitSessionChanges();
      if (!mounted) return;
      Navigator.of(this.context).pop();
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

class _FlashcardWidgetState extends State<FlashcardWidget> with SingleTickerProviderStateMixin {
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
              ..rotateX(angle), // flip vertically on X axis (like a notepad) or rotateY for side-to-side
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
                fontSize: 32,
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
                  fontSize: 18,
                  fontStyle: FontStyle.italic,
                  color: AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center, // Added text alignment centrally here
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
                  Icon(Icons.touch_app, size: 16, color: AppTheme.textSecondary),
                  SizedBox(width: 8),
                  Text('Ťukni pre otočenie', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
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
                fontSize: 42,
                height: 1.2,
                fontWeight: FontWeight.bold,
                color: AppTheme.primary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Text(
              widget.word.th,
              style: GoogleFonts.notoSansThai(
                fontSize: 28,
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            if (widget.word.skph != widget.word.czph) ...[
              const SizedBox(height: 24),
              Text(
                widget.word.skph,
                style: const TextStyle(
                  fontSize: 18,
                  fontStyle: FontStyle.italic,
                  color: AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SrsService {
  static CardProgressData processRating(CardProgressData progress, int rating) {
    // Simplified SM-2 algorithm
    var easeFactor = progress.easeFactor;
    var interval = progress.interval;
    var repetitions = progress.repetitions;

    if (rating >= 3) {
      // Correct response
      if (repetitions == 0) {
        interval = 0; // Keep it in 'Na opakovanie' for today
      } else if (repetitions == 1) {
        interval = 1; // Move to tomorrow
      } else if (repetitions == 2) {
        interval = 6;
      } else {
        interval = (interval * easeFactor).round();
      }
      repetitions++;
    } else {
      // Incorrect response
      repetitions = 0;
      interval = 0; // Keep in 'Na opakovanie' for today
    }

    // Adjust ease factor
    easeFactor = easeFactor + (0.1 - (5 - rating) * (0.08 + (5 - rating) * 0.02));
    easeFactor = easeFactor.clamp(1.3, 2.5);

    // If interval is 0, make it due immediately (or slightly in the past to ensure it's picked up)
    final nextReviewDate = interval == 0 
        ? DateTime.now().subtract(const Duration(minutes: 1)) 
        : DateTime.now().add(Duration(days: interval));

    return CardProgressData(
      wordId: progress.wordId,
      easeFactor: easeFactor,
      interval: interval,
      repetitions: repetitions,
      nextReviewDate: nextReviewDate,
      isHidden: progress.isHidden,
      lastRating: rating,
      isSynced: false,
    );
  }
}