import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thai_vocab_pro/data/database/app_database.dart';
import 'package:thai_vocab_pro/data/models/chapter_stats.dart';
import 'package:thai_vocab_pro/data/repositories/vocab_repository.dart';
import 'package:thai_vocab_pro/ui/screens/study_screen.dart';
import 'package:thai_vocab_pro/ui/view_models/home_view_model.dart';

const Color _kBlue = Color(0xFF2196F3);
const Color _kGreen = Color(0xFF43A047);
const Color _kOrange = Color(0xFFFB8C00);
const Color _kRed = Color(0xFFE53935);
const Color _kGray = Color(0xFFE0E0E0);

class ChapterDetailScreen extends ConsumerStatefulWidget {
  const ChapterDetailScreen({
    required this.chapterId,
    required this.chapterName,
    super.key,
  });

  final int chapterId;
  final String chapterName;

  @override
  ConsumerState<ChapterDetailScreen> createState() => _ChapterDetailScreenState();
}

class _ChapterDetailScreenState extends ConsumerState<ChapterDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final wordsAsync = ref.watch(chapterWordsProvider(widget.chapterId));
    final progressAsync = ref.watch(chapterProgressProvider(widget.chapterId));
    final statsAsync = ref.watch(chapterStatsProvider(widget.chapterId));

    return Scaffold(
      appBar: AppBar(title: Text(widget.chapterName)),
      body: wordsAsync.when(
        data: (words) => progressAsync.when(
          data: (progressMap) => statsAsync.when(
            data: (stats) => _buildContent(context, words, progressMap, stats),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(child: Text('Error: $error')),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text('Error: $error')),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    List<Word> words,
    Map<int, CardProgressData> progressMap,
    ChapterStats stats,
  ) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _StatsChip(
                color: _kBlue,
                icon: Icons.circle,
                label: 'Nové',
                count: stats.newWords,
              ),
              _StatsChip(
                color: _kGreen,
                icon: Icons.check_circle,
                label: 'Naučené',
                count: stats.learned,
              ),
              GestureDetector(
                onTap: stats.due > 0 ? () => _startReview(context, dueOnly: true) : null,
                child: _StatsChip(
                  color: _kOrange,
                  icon: Icons.replay,
                  label: 'Na opakovanie',
                  count: stats.due,
                ),
              ),
              GestureDetector(
                onDoubleTap: stats.hidden > 0 ? () => _confirmResetHidden(context) : null,
                child: _StatsChip(
                  color: Colors.grey.shade600,
                  icon: Icons.visibility_off,
                  label: 'Skryté',
                  count: stats.hidden,
                ),
              ),
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: stats.due > 0 ? () => _startReview(context, dueOnly: true) : null,
                  child: Text('Opakovať dnes (${stats.due})'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OutlinedButton(
                  onPressed: words.isNotEmpty ? () => _startReview(context, dueOnly: false) : null,
                  child: const Text('Precvičiť všetko'),
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: words.isEmpty
              ? const Center(child: Text('Žiadna slova v tejto kapitole.'))
              : ListView.builder(
                  itemCount: words.length,
                  itemBuilder: (context, index) {
                    final word = words[index];
                    final progress = progressMap[word.id];
                    final isHidden = progress?.isHidden == true;
                    final statusColor = _statusColorForProgress(progress);
                    final textStyle = TextStyle(
                      color: isHidden ? Colors.grey : Colors.black,
                      decoration: isHidden ? TextDecoration.lineThrough : TextDecoration.none,
                    );

                    return Container(
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(color: statusColor, width: 4),
                        ),
                        color: isHidden ? Colors.grey.shade100 : null,
                      ),
                      child: ListTile(
                        onTap: () => _showWordBottomSheet(context, word),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                word.cz,
                                style: textStyle.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Text(
                          word.sk,
                          style: textStyle,
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              word.th,
                              style: GoogleFonts.notoSansThai(
                                fontSize: 18,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              word.czph,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF00897B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Color _statusColorForProgress(CardProgressData? progress) {
    if (progress?.isHidden == true) return Colors.grey;
    switch (progress?.lastRating) {
      case 0:
        return _kRed;
      case 2:
        return _kOrange;
      case 3:
        return const Color(0xFF00897B);
      case 4:
        return _kGreen;
      default:
        return _kGray;
    }
  }

  Future<void> _startReview(BuildContext context, {required bool dueOnly}) async {
    final words = dueOnly
        ? await ref.read(vocabRepositoryProvider).getAllDueWords()
        : await ref.read(vocabRepositoryProvider).getStudyWordsForChapter(widget.chapterId);

    if (!mounted) return;

    if (words.isEmpty) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).clearSnackBars();
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Žiadne karty na opakovanie dnes 🎉'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (!mounted) return;
    // ignore: use_build_context_synchronously
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StudyScreen(
          words: words,
          chapterName: widget.chapterName,
        ),
      ),
    );
  }

  void _confirmResetHidden(BuildContext context) {
    showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Obnoviť skryté karty?'),
          content: const Text('Tieto kartičky sa znovu zobrazia v štúdiu.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Zrušiť'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Obnoviť'),
            ),
          ],
        );
      },
    ).then((confirmed) {
      if (confirmed == true) {
        ref.read(vocabRepositoryProvider).resetHiddenWordsInChapter(widget.chapterId);
      }
    });
  }

  void _showWordBottomSheet(BuildContext context, Word word) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        final showSk = word.sk != word.cz;
        return SizedBox(
          height: 180,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        word.cz,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF212121),
                        ),
                      ),
                      if (showSk) ...[
                        const SizedBox(height: 8),
                        Text(
                          word.sk,
                          style: const TextStyle(
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                            color: Color(0xFF757575),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        word.czph,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF00897B),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        word.th,
                        style: GoogleFonts.notoSansThai(
                          fontSize: 18,
                          color: const Color(0xFF9E9E9E),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatsChip extends StatelessWidget {
  const _StatsChip({
    required this.color,
    required this.icon,
    required this.label,
    required this.count,
  });

  final Color color;
  final IconData icon;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Text(
            '$label: $count',
            style: TextStyle(
              color: color.withValues(alpha: 0.8),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
