import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thai_vocab_pro/data/database/app_database.dart';
import 'package:thai_vocab_pro/data/repositories/vocab_repository.dart';
import 'package:thai_vocab_pro/ui/screens/study_screen.dart';
import 'package:thai_vocab_pro/ui/view_models/home_view_model.dart';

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
    final statsAsync = ref.watch(chapterStatsProvider(widget.chapterId));

    return Scaffold(
      appBar: AppBar(title: Text(widget.chapterName)),
      body: wordsAsync.when(
        data: (words) => statsAsync.when(
          data: (stats) => _buildContent(context, words, stats),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text('Error: $error')),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildContent(BuildContext context, List<Word> words, ChapterStats stats) {
    return Column(
      children: [
        // Stats row
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.grey[100],
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              StatItem(label: 'Celkem', value: stats.totalWords.toString()),
              StatItem(label: 'Dnes', value: stats.dueToday.toString()),
              StatItem(label: 'Naučeno', value: stats.learned.toString()),
            ],
          ),
        ),

        // Action buttons
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: stats.dueToday > 0 ? () => _startReview(context, dueOnly: true) : null,
                  child: Text('Opakovať dnes (${stats.dueToday})'),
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

        // Words list
        Expanded(
          child: words.isEmpty
              ? const Center(child: Text('Žádná slova v této kapitole.'))
              : ListView.builder(
                  itemCount: words.length,
                  itemBuilder: (context, index) {
                    final word = words[index];
                    return ListTile(
                      onTap: () => _showWordBottomSheet(context, word),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              word.cz,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              word.th,
                              textAlign: TextAlign.right,
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ),
                        ],
                      ),
                      subtitle: Text('${word.sk} • ${word.czph}'),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _startReview(BuildContext context, {required bool dueOnly}) async {
    final words = dueOnly
        ? await ref.read(vocabRepositoryProvider).getDueCards(widget.chapterId)
        : await ref.read(vocabRepositoryProvider).getWordsForChapter(widget.chapterId);

    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(this.context);

    if (words.isEmpty) {
      messenger.clearSnackBars();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Žiadne karty na opakovanie dnes 🎉'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    Navigator.of(this.context).push(
      MaterialPageRoute<void>(
        builder: (_) => StudyScreen(
          words: words,
          chapterName: widget.chapterName,
        ),
      ),
    );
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

class ChapterStats {
  const ChapterStats({
    required this.totalWords,
    required this.dueToday,
    required this.learned,
  });

  final int totalWords;
  final int dueToday;
  final int learned;
}

class StatItem extends StatelessWidget {
  const StatItem({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}
