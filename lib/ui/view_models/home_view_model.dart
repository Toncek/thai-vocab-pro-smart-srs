import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thai_vocab_pro/data/database/app_database.dart';
import 'package:thai_vocab_pro/data/models/chapter_with_stats.dart';
import 'package:thai_vocab_pro/data/repositories/vocab_repository.dart';
import 'package:thai_vocab_pro/ui/screens/chapter_detail_screen.dart';

/// Chapters with per-chapter due counts; updates when DB changes.
final homeChaptersProvider =
    StreamProvider<List<ChapterWithStats>>((ref) {
  return ref.watch(vocabRepositoryProvider).watchChapters();
});

/// Words for a specific chapter.
final chapterWordsProvider = FutureProvider.family<List<Word>, int>((ref, chapterId) {
  return ref.watch(vocabRepositoryProvider).getWordsForChapter(chapterId);
});

/// Statistics for a specific chapter.
final chapterStatsProvider = FutureProvider.family<ChapterStats, int>((ref, chapterId) async {
  final repo = ref.watch(vocabRepositoryProvider);
  final words = await repo.getWordsForChapter(chapterId);
  final dueWords = await repo.getDueCards(chapterId);

  // Learned = words with interval > 7 days
  final progress = await repo.getProgressForWords(words.map((w) => w.id).toList());
  final learned = progress.values.where((p) => p.interval > 7).length;

  return ChapterStats(
    totalWords: words.length,
    dueToday: dueWords.length,
    learned: learned,
  );
});
