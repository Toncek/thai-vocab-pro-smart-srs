import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thai_vocab_pro/data/database/app_database.dart';
import 'package:thai_vocab_pro/data/repositories/vocab_repository.dart';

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
    final progress = (currentIndex + 1) / widget.words.length;

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => _showSaveExitDialog(context)),
        title: Text(widget.chapterName),
        actions: [
          IconButton(
            icon: const Icon(Icons.visibility_off),
            tooltip: 'Skryť túto kartu',
            onPressed: _hideCurrentCard,
          ),
          IconButton(
            icon: const Icon(Icons.delete_forever),
            tooltip: 'Vymazať progres tejto karty',
            onPressed: _deleteCurrentProgress,
          ),
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            tooltip: 'Uložiť a skončiť',
            onPressed: () => _showSaveExitDialog(context),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Text(
              '${currentIndex + 1} / ${widget.words.length}',
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[300],
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00897B)),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FlashcardWidget(
                word: currentWord,
                isFlipped: isFlipped,
                onTap: () => setState(() => isFlipped = !isFlipped),
              ),
            ),
          ),
          if (isFlipped) _buildRatingButtons(),
        ],
      ),
    );
  }

  Widget _buildRatingButtons() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.count(
        crossAxisCount: 2,
        childAspectRatio: 3.5,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        children: [
          _buildRatingButton('Znova', 0, const Color(0xFFE53935)),
          _buildRatingButton('Ťažko', 2, const Color(0xFFFB8C00)),
          _buildRatingButton('Dobre', 3, const Color(0xFF00897B)),
          _buildRatingButton('Ľahko', 4, const Color(0xFF43A047)),
        ],
      ),
    );
  }

  Widget _buildRatingButton(String text, int rating, Color color) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => _onRatingPressed(rating),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        child: Text(
          text,
          softWrap: false,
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

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Karta bola skrytá a presunutá zo zoznamu.'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }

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

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Progres tejto karty bol odstránený.'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }

    setState(() {
      isFlipped = false;
      currentIndex++;
    });
  }

  Future<void> _commitSessionChanges() async {
    if (_sessionCommitted) return;
    final repo = ref.read(vocabRepositoryProvider);

    for (final progress in _pendingProgress.values) {
      await repo.updateCardProgress(progress);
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
      builder: (context) => AlertDialog(
        title: const Text('Hotovo! 🎉'),
        content: Text('Prešiel si ${widget.words.length} kariet.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close dialog
              Navigator.of(context).pop(); // Go back to chapter detail
            },
            child: const Text('Zavrieť'),
          ),
        ],
      ),
    );
  }

  Future<void> _showSaveExitDialog(BuildContext context) async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Uložiť a skončiť?'),
          content: const Text('Progress sa uloží. Môžeš pokračovať neskôr.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Zrušiť'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Uložiť a skončiť'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;
    final navigator = Navigator.of(this.context);
    if (shouldExit == true) {
      await _commitSessionChanges();
      navigator.pop();
    }
  }
}

class FlashcardWidget extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          constraints: const BoxConstraints(minHeight: 280),
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          child: isFlipped ? _buildBack() : _buildFront(),
        ),
      ),
    );
  }

  Widget _buildFront() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          word.cz,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFF212121),
          ),
          textAlign: TextAlign.center,
        ),
        if (word.sk != word.cz) ...[
          const SizedBox(height: 12),
          Text(
            word.sk,
            style: const TextStyle(
              fontSize: 16,
              fontStyle: FontStyle.italic,
              color: Color(0xFF757575),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }

  Widget _buildBack() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Priority 1: Phonetic (czph)
        Text(
          word.czph,
          style: const TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: Color(0xFF00897B),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        // Priority 2: Thai script
        Text(
          word.th,
          style: GoogleFonts.notoSansThai(
            fontSize: 22,
            color: const Color(0xFF9E9E9E),
          ),
          textAlign: TextAlign.center,
        ),
        // Priority 3: Slovak phonetic (only if different)
        if (word.skph != word.czph) ...[
          const SizedBox(height: 12),
          Text(
            word.skph,
            style: const TextStyle(
              fontSize: 18,
              fontStyle: FontStyle.italic,
              color: Color(0xFFBDBDBD),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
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
        interval = 1;
      } else if (repetitions == 1) {
        interval = 6;
      } else {
        interval = (interval * easeFactor).round();
      }
      repetitions++;
    } else {
      // Incorrect response
      repetitions = 0;
      interval = 1;
    }

    // Adjust ease factor
    easeFactor = easeFactor + (0.1 - (5 - rating) * (0.08 + (5 - rating) * 0.02));
    easeFactor = easeFactor.clamp(1.3, 2.5);

    final nextReviewDate = DateTime.now().add(Duration(days: interval));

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