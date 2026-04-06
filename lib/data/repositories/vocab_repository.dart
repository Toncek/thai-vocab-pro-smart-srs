import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thai_vocab_pro/data/database/app_database.dart';
import 'package:thai_vocab_pro/data/models/chapter_with_stats.dart';

/// Injects [AppDatabase] for data access.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Single source of truth for vocabulary and SRS state.
final vocabRepositoryProvider = Provider<VocabRepository>((ref) {
  return VocabRepository(ref.watch(appDatabaseProvider));
});

class VocabRepository {
  VocabRepository(this._db);

  final AppDatabase _db;

  /// Loads bundled JSON into the DB only when there are no chapters yet.
  ///
  /// Expected shape:
  /// `{ "chapters": [ { "name": "...", "orderIndex": 0, "words": [
  ///   { "cz": "", "sk": "", "th": "", "czph": "", "skph": "" } ] } ] }`
  Future<void> initializeFromAsset(String jsonPath) async {
    final existing = await _db.select(_db.chapters).get();
    if (existing.isNotEmpty) return;

    final raw = await rootBundle.loadString(jsonPath);
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final chaptersJson = data['chapters'] as List<dynamic>? ?? [];

    await _db.transaction(() async {
      for (final rawChapter in chaptersJson) {
        final m = rawChapter as Map<String, dynamic>;
        final name = m['title'] as String? ?? 'Unknown Chapter';
        final orderIndex = (m['orderIndex'] as num?)?.toInt() ?? 0;
        final chapterId = await _db.into(_db.chapters).insert(
              ChaptersCompanion.insert(name: name, orderIndex: orderIndex),
            );

        final wordsJson = m['words'] as List<dynamic>? ?? [];
        for (final rawWord in wordsJson) {
          final w = rawWord as Map<String, dynamic>;
          await _db.into(_db.words).insert(
                WordsCompanion.insert(
                  chapterId: chapterId,
                  cz: w['cz'] as String? ?? '',
                  sk: w['sk'] as String? ?? '',
                  th: w['th'] as String? ?? '',
                  czph: w['czph'] as String? ?? '',
                  skph: w['skph'] as String? ?? '',
                ),
              );
        }
      }
    });
  }

  /// Emits whenever chapters, words, or card progress changes.
  /// [dueCount] uses [DateTime.now] at each emission (new cards count as due).
  Stream<List<ChapterWithStats>> watchChapters() {
    final controller = StreamController<List<ChapterWithStats>>();
    final subs = <StreamSubscription<dynamic>>[];

    Future<void> emit() async {
      if (controller.isClosed) return;
      try {
        controller.add(await _loadChapterStats());
      } catch (e, st) {
        if (!controller.isClosed) controller.addError(e, st);
      }
    }

    subs.addAll([
      _db.select(_db.chapters).watch().listen((_) => emit()),
      _db.select(_db.words).watch().listen((_) => emit()),
      _db.select(_db.cardProgress).watch().listen((_) => emit()),
    ]);
    emit();
    controller.onCancel = () {
      for (final s in subs) {
        s.cancel();
      }
    };
    return controller.stream;
  }

  Future<List<ChapterWithStats>> _loadChapterStats() async {
    final now = DateTime.now();
    final chapters = await (_db.select(_db.chapters)
          ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
        .get();
    final out = <ChapterWithStats>[];
    for (final c in chapters) {
      out.add(ChapterWithStats(
        chapter: c,
        dueCount: await _dueCountForChapter(c.id, now),
      ));
    }
    return out;
  }

  Future<int> _dueCountForChapter(int chapterId, DateTime now) async {
    final words = await (_db.select(_db.words)
          ..where((w) => w.chapterId.equals(chapterId)))
        .get();
    if (words.isEmpty) return 0;
    final ids = words.map((w) => w.id).toList();
    final progress = await (_db.select(_db.cardProgress)
          ..where((p) => p.wordId.isIn(ids)))
        .get();
    final byWord = {for (final p in progress) p.wordId: p};
    var n = 0;
    for (final w in words) {
      final p = byWord[w.id];
      if (p == null || !p.nextReviewDate.isAfter(now)) n++;
    }
    return n;
  }

  /// Words in [chapterId] that are new or due (next review at or before now).
  Future<List<Word>> getDueCards(int chapterId) async {
    final now = DateTime.now();
    final words = await (_db.select(_db.words)
          ..where((w) => w.chapterId.equals(chapterId)))
        .get();
    if (words.isEmpty) return [];
    final ids = words.map((w) => w.id).toList();
    final progress = await (_db.select(_db.cardProgress)
          ..where((p) => p.wordId.isIn(ids)))
        .get();
    final byWord = {for (final p in progress) p.wordId: p};
    final due = words.where((w) {
      final p = byWord[w.id];
      return p == null || !p.nextReviewDate.isAfter(now);
    }).toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    return due;
  }

  /// Returns progress for the given word IDs, keyed by wordId.
  Future<Map<int, CardProgressData>> getProgressForWords(List<int> wordIds) async {
    if (wordIds.isEmpty) return {};
    final progress = await (_db.select(_db.cardProgress)
          ..where((p) => p.wordId.isIn(wordIds)))
        .get();
    return {for (final p in progress) p.wordId: p};
  }

  /// Gets all words for a specific chapter.
  Future<List<Word>> getWordsForChapter(int chapterId) async {
    return await (_db.select(_db.words)
          ..where((w) => w.chapterId.equals(chapterId))
          ..orderBy([(w) => OrderingTerm.asc(w.id)]))
        .get();
  }

  /// Persists SRS fields and marks the row as not yet synced.
  Future<void> updateCardProgress(CardProgressData progress) async {
    await _db.into(_db.cardProgress).insertOnConflictUpdate(
          CardProgressCompanion.insert(
            wordId: Value(progress.wordId),
            easeFactor: progress.easeFactor,
            interval: progress.interval,
            repetitions: progress.repetitions,
            nextReviewDate: progress.nextReviewDate,
            isSynced: const Value(false),
          ),
        );
  }
}
