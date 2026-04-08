import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thai_vocab_pro/data/database/app_database.dart';
import 'package:thai_vocab_pro/data/models/chapter_with_stats.dart';
import 'package:thai_vocab_pro/data/models/chapter_stats.dart';
import 'package:thai_vocab_pro/data/repositories/vocab_repository.dart';
import 'package:thai_vocab_pro/services/chapter_selection_service.dart';
import 'package:thai_vocab_pro/services/streak_service.dart';

/// Chapters with per-chapter due counts; updates when DB changes.
final homeChaptersProvider = StreamProvider<List<ChapterWithStats>>((ref) {
  return ref.watch(vocabRepositoryProvider).watchChapters();
});

/// Words for a specific chapter.
final chapterWordsProvider =
    FutureProvider.family<List<Word>, int>((ref, chapterId) async {
  ref.watch(homeChaptersProvider); // trigger on any DB change
  return ref.watch(vocabRepositoryProvider).getWordsForChapter(chapterId);
});

/// Progress map for a chapter's words.
final chapterProgressProvider =
    FutureProvider.family<Map<int, CardProgressData>, int>((ref, chapterId) async {
  ref.watch(homeChaptersProvider); // trigger on any DB change
  final repo = ref.watch(vocabRepositoryProvider);
  final words = await repo.getWordsForChapter(chapterId);
  return repo.getProgressForWords(words.map((w) => w.id).toList());
});

/// Statistics for a specific chapter.
final chapterStatsProvider =
    FutureProvider.family<ChapterStats, int>((ref, chapterId) async {
  ref.watch(homeChaptersProvider); // trigger on any DB change
  return ref.watch(vocabRepositoryProvider).getChapterStats(chapterId);
});

/// Combined stats for currently selected chapters.
/// Returns a ChapterStats with aggregated new/due/learned/hidden counts.
final selectedChaptersStatsProvider = FutureProvider<ChapterStats>((ref) async {
  // Re-compute when chapters data or selection changes
  final chaptersAsync = ref.watch(homeChaptersProvider);
  final selectedIds = ref.watch(selectedChapterIdsProvider);

  final chapters = chaptersAsync.valueOrNull ?? [];
  if (selectedIds.isEmpty || chapters.isEmpty) {
    // No selection: show global totals
    return ChapterStats(
      total: chapters.fold(0, (sum, c) => sum + c.totalCount),
      newWords: chapters.fold(0, (sum, c) => sum + c.newCount),
      learning: 0, // Not tracked on home screen overview, but required by model
      learned: chapters.fold(0, (sum, c) => sum + c.learnedCount),
      due: chapters.fold(0, (sum, c) => sum + c.dueCount),
      hidden: 0,
    );
  }

  final selected = chapters.where((c) => selectedIds.contains(c.chapter.id));
  return ChapterStats(
    total: selected.fold(0, (sum, c) => sum + c.totalCount),
    newWords: selected.fold(0, (sum, c) => sum + c.newCount),
    learning: 0, // Not tracked on home screen overview, but required by model
    learned: selected.fold(0, (sum, c) => sum + c.learnedCount),
    due: selected.fold(0, (sum, c) => sum + c.dueCount),
    hidden: 0,
  );
});

/// Streak provider — reads from SharedPreferences.
final streakProvider = FutureProvider<int>((ref) async {
  // Invalidate when chapters change (proxy for "user just studied")
  ref.watch(homeChaptersProvider);
  return StreakService().getStreak();
});
