import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart' show OrderingTerm, Value, InsertMode;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:thai_vocab_pro/data/database/app_database.dart';
import 'package:thai_vocab_pro/data/models/chapter_with_stats.dart';
import 'package:thai_vocab_pro/data/models/chapter_stats.dart';

Future<Map<String, dynamic>> isolateJsonDecode(String json) {
  return compute((String raw) => jsonDecode(raw) as Map<String, dynamic>, json);
}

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
    final data = await isolateJsonDecode(raw);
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
        final wordCompanions = <WordsCompanion>[];
        for (final rawWord in wordsJson) {
          final w = rawWord as Map<String, dynamic>;
          wordCompanions.add(WordsCompanion.insert(
            chapterId: chapterId,
            cz: w['cz'] as String? ?? '',
            sk: w['sk'] as String? ?? '',
            th: w['th'] as String? ?? '',
            czph: w['czph'] as String? ?? '',
            skph: w['skph'] as String? ?? '',
          ));
        }
        
        if (wordCompanions.isNotEmpty) {
          await _db.batch((batch) {
            batch.insertAll(_db.words, wordCompanions);
          });
        }
      }
    });
  }

  /// Emits whenever chapters, words, or card progress changes.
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
    final chapters = await (_db.select(_db.chapters)
          ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
        .get();
    final out = <ChapterWithStats>[];
    for (final c in chapters) {
      final stats = await getChapterStats(c.id);
      out.add(ChapterWithStats(
        chapter: c,
        dueCount: stats.due,
        newCount: stats.newWords,
        learnedCount: stats.learned,
        totalCount: stats.total,
      ));
    }
    return out;
  }

  /// Returns progress for the given word IDs, keyed by wordId.
  Future<Map<int, CardProgressData>> getProgressForWords(List<int> wordIds) async {
    if (wordIds.isEmpty) return {};
    final progress = await (_db.select(_db.cardProgress)
          ..where((p) => p.wordId.isIn(wordIds)))
        .get();
    final existing = {for (final p in progress) p.wordId: p};
    final missing = wordIds.where((id) => !existing.containsKey(id)).toList();
    for (final id in missing) {
      existing[id] = CardProgressData(
        wordId: id,
        easeFactor: 2.5,
        interval: 1,
        repetitions: 0,
        nextReviewDate: DateTime.now(),
        isHidden: false,
        lastRating: null,
        isSynced: false,
      );
    }
    return existing;
  }

  /// Gets all words for a specific chapter.
  Future<List<Word>> getWordsForChapter(int chapterId) async {
    return await (_db.select(_db.words)
          ..where((w) => w.chapterId.equals(chapterId))
          ..orderBy([(w) => OrderingTerm.asc(w.id)]))
        .get();
  }

  Future<List<Word>> getStudyWordsForChapter(int chapterId) async {
    final words = await getWordsForChapter(chapterId);
    if (words.isEmpty) return [];

    final ids = words.map((w) => w.id).toList();
    final progress = await getProgressForWords(ids);
    return words.where((w) {
      final p = progress[w.id];
      return p?.isHidden != true;
    }).toList();
  }

  /// Gets all new words across all chapters, excluding hidden cards.
  Future<List<Word>> getAllNewWords({int limit = 20}) async {
    final words = await _db.select(_db.words).get();
    if (words.isEmpty) return [];

    final ids = words.map((w) => w.id).toList();
    final progress = await getProgressForWords(ids);
    final newWords = words.where((w) {
      final p = progress[w.id];
      return p?.isHidden != true && (p == null || p.lastRating == null);
    }).toList();

    newWords.shuffle(Random());
    return newWords.take(limit).toList();
  }

  /// Gets all due words across all chapters, excluding hidden cards.
  Future<List<Word>> getAllDueWords() async {
    final now = DateTime.now();
    final words = await _db.select(_db.words).get();
    if (words.isEmpty) return [];

    final ids = words.map((w) => w.id).toList();
    final progress = await getProgressForWords(ids);
    return words.where((w) {
      final p = progress[w.id];
      // A word is due if it has been seen (not new) and nextReviewDate is reached.
      // New words are identified by p == null or p.lastRating == null.
      // Words with interval < 7 are learning, > 7 learned. They all count as due if nextReviewDate <= now.
      return p != null && !p.isHidden && p.lastRating != null && !p.nextReviewDate.isAfter(now);
    }).toList();
  }

  /// Gets all learned words across all chapters, excluding hidden cards.
  Future<List<Word>> getAllLearnedWords({int limit = 20}) async {
    final words = await _db.select(_db.words).get();
    if (words.isEmpty) return [];

    final ids = words.map((w) => w.id).toList();
    final progress = await getProgressForWords(ids);
    final learnedWords = words.where((w) {
      final p = progress[w.id];
      return p != null && !p.isHidden && p.interval >= 7;
    }).toList();

    learnedWords.shuffle(Random());
    return learnedWords.take(limit).toList();
  }

  /// Gets all seen words across all chapters, excluding hidden cards.
  Future<List<Word>> getAllSeenWords({int limit = 50}) async {
    final words = await _db.select(_db.words).get();
    if (words.isEmpty) return [];

    final ids = words.map((w) => w.id).toList();
    final progress = await getProgressForWords(ids);
    final seenWords = words.where((w) {
      final p = progress[w.id];
      return p != null && !p.isHidden && p.lastRating != null;
    }).toList();

    seenWords.shuffle(Random());
    return seenWords.take(limit).toList();
  }

  /// Gets the ChapterStats summary for a chapter.
  Future<ChapterStats> getChapterStats(int chapterId) async {
    final now = DateTime.now();
    final words = await getWordsForChapter(chapterId);
    final ids = words.map((w) => w.id).toList();
    final progress = await getProgressForWords(ids);

    var total = 0;
    var newWords = 0;
    var learning = 0;
    var learned = 0;
    var due = 0;
    var hidden = 0;

    for (final w in words) {
      final p = progress[w.id];
      final isHidden = p?.isHidden == true;
      if (!isHidden) total++;

      if (isHidden) {
        hidden++;
      } else if (p == null || p.lastRating == null) {
        newWords++;
      } else if (p.interval < 7) {
        learning++;
        if (!p.nextReviewDate.isAfter(now)) {
          due++;
        }
      } else {
        learned++;
        if (!p.nextReviewDate.isAfter(now)) {
          due++;
        }
      }
    }

    return ChapterStats(
      total: total,
      newWords: newWords,
      learning: learning,
      learned: learned,
      due: due,
      hidden: hidden,
    );
  }

  /// Marks a specific word hidden or visible.
  Future<void> setWordHidden(int wordId, bool hidden) async {
    final current = await getProgressForWords([wordId]);
    final progress = current[wordId] ?? CardProgressData(
      wordId: wordId,
      easeFactor: 2.5,
      interval: 1,
      repetitions: 0,
      nextReviewDate: DateTime.now(),
      isHidden: false,
      lastRating: null,
      isSynced: false,
    );

    await updateCardProgress(progress.copyWith(isHidden: hidden));
  }

  Future<void> resetHiddenWordsInChapter(int chapterId) async {
    final words = await getWordsForChapter(chapterId);
    final ids = words.map((w) => w.id).toList();
    if (ids.isEmpty) return;

    final progress = await getProgressForWords(ids);
    final toUpdate = progress.values
        .where((p) => p.isHidden)
        .map((p) => p.copyWith(isHidden: false))
        .toList();

    if (toUpdate.isNotEmpty) {
      await updateMultipleCardProgress(toUpdate);
    }
  }

  Future<void> deleteProgressForWordIds(List<int> wordIds) async {
    if (wordIds.isEmpty) return;
    await (_db.delete(_db.cardProgress)..where((p) => p.wordId.isIn(wordIds))).go();
  }

  Future<void> updateCardProgressBatch(List<CardProgressData> progressList) async {
    if (progressList.isEmpty) return;
    await _db.batch((batch) {
      batch.insertAllOnConflictUpdate(
        _db.cardProgress,
        progressList.map((progress) => CardProgressCompanion.insert(
              wordId: Value(progress.wordId),
              easeFactor: progress.easeFactor,
              interval: progress.interval,
              repetitions: progress.repetitions,
              nextReviewDate: progress.nextReviewDate,
              isHidden: Value(progress.isHidden),
              lastRating: Value(progress.lastRating),
              isSynced: const Value(false),
            )),
      );
    });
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
            isHidden: Value(progress.isHidden),
            lastRating: Value(progress.lastRating),
            isSynced: const Value(false),
          ),
        );
  }

  /// Persists multiple SRS fields in a single batch.
  Future<void> updateMultipleCardProgress(Iterable<CardProgressData> progressList) async {
    if (progressList.isEmpty) return;
    await _db.batch((batch) {
      for (final progress in progressList) {
        batch.insert(
          _db.cardProgress,
          CardProgressCompanion.insert(
            wordId: Value(progress.wordId),
            easeFactor: progress.easeFactor,
            interval: progress.interval,
            repetitions: progress.repetitions,
            nextReviewDate: progress.nextReviewDate,
            isHidden: Value(progress.isHidden),
            lastRating: Value(progress.lastRating),
            isSynced: const Value(false),
          ),
          mode: InsertMode.insertOrReplace,
        );
      }
    });
  }

  /// Gets all words across multiple chapters.
  Future<List<Word>> getWordsForChapters(List<int> chapterIds) async {
    if (chapterIds.isEmpty) return [];
    return await (_db.select(_db.words)
          ..where((w) => w.chapterId.isIn(chapterIds))
          ..orderBy([(w) => OrderingTerm.asc(w.id)]))
        .get();
  }

  /// Gets due review words from specific chapters (lastRating != null, nextReviewDate <= now, not hidden).
  Future<List<Word>> getDueWordsForChapters(List<int> chapterIds) async {
    if (chapterIds.isEmpty) return [];
    final now = DateTime.now();
    final words = await getWordsForChapters(chapterIds);
    if (words.isEmpty) return [];

    final ids = words.map((w) => w.id).toList();
    final progress = await getProgressForWords(ids);
    return words.where((w) {
      final p = progress[w.id];
      // A word is due if it has been seen (not new) and nextReviewDate is reached.
      // New words are identified by p == null or p.lastRating == null.
      return p != null && !p.isHidden && p.lastRating != null && !p.nextReviewDate.isAfter(now);
    }).toList();
  }

  /// Gets new words from specific chapters (lastRating == null, not hidden).
  Future<List<Word>> getNewWordsForChapters(List<int> chapterIds, {int limit = 5}) async {
    if (chapterIds.isEmpty) return [];
    final words = await getWordsForChapters(chapterIds);
    if (words.isEmpty) return [];

    final ids = words.map((w) => w.id).toList();
    final progress = await getProgressForWords(ids);
    final newWords = words.where((w) {
      final p = progress[w.id];
      return p?.isHidden != true && (p == null || p.lastRating == null);
    }).toList();

    newWords.shuffle(Random());
    return newWords.take(limit).toList();
  }

  /// Gets all seen words from specific chapters (lastRating != null, not hidden).
  Future<List<Word>> getSeenWordsForChapters(List<int> chapterIds, {int limit = 50}) async {
    if (chapterIds.isEmpty) return [];
    final words = await getWordsForChapters(chapterIds);
    if (words.isEmpty) return [];

    final ids = words.map((w) => w.id).toList();
    final progress = await getProgressForWords(ids);
    final seenWords = words.where((w) {
      final p = progress[w.id];
      return p != null && !p.isHidden && p.lastRating != null;
    }).toList();

    seenWords.shuffle(Random());
    return seenWords.take(limit).toList();
  }
}
