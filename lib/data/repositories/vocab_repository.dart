import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/services.dart' show rootBundle, AssetManifest;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/chapter_with_stats.dart';
import 'package:thajcina/data/models/chapter_stats.dart';
import 'package:thajcina/data/models/script_element.dart';
import 'package:thajcina/services/script_curriculum_service.dart';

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

bool isNewCard(CardProgressData? p) => p == null || p.lastRating == null;
bool isLearningCard(CardProgressData p) => !isNewCard(p) && p.interval < 7;
bool isLearnedCard(CardProgressData p) => !isNewCard(p) && p.interval >= 7;
bool isDueCard(CardProgressData p, DateTime now) =>
    !isNewCard(p) && !p.nextReviewDate.isAfter(now);

const String kCurrentContentVersion = "1.0.3";

class VocabRepository {
  VocabRepository(this._db);

  final AppDatabase _db;
  ScriptCurriculum? _scriptCurriculum;

  /// Loads and caches the script curriculum JSON.
  Future<ScriptCurriculum> getScriptCurriculum() async {
    if (_scriptCurriculum != null) return _scriptCurriculum!;
    try {
      final raw = await rootBundle.loadString('assets/script_curriculum.json');
      final data = await isolateJsonDecode(raw);
      _scriptCurriculum = ScriptCurriculum.fromJson(data);
      return _scriptCurriculum!;
    } catch (e) {
      debugPrint('Failed to load assets/script_curriculum.json: $e. Using in-memory fallback.');
      _scriptCurriculum = ScriptCurriculumService.getFallbackCurriculum();
      return _scriptCurriculum!;
    }
  }

  /// Loads bundled JSON into the DB only when there are no chapters yet.
  ///
  /// Expected shape:
  /// `{ "chapters": [ { "name": "...", "orderIndex": 0, "words": [
  ///   { "cz": "", "sk": "", "th": "", "czph": "", "skph": "" } ] } ] }`
  Future<void> initializeFromAssets() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);

    final chapterPaths = manifest.listAssets()
        .where((String key) => key.startsWith('assets/chapters/') && key.endsWith('.json'))
        .toList();

    for (final path in chapterPaths) {
      final raw = await rootBundle.loadString(path);
      await upsertChapterFromJson(raw);
    }

    final scriptCurriculum = await getScriptCurriculum();
    
    await _db.transaction(() async {
      final companions = <ScriptProgressCompanion>[];
      final now = DateTime.now();
      for (final cons in scriptCurriculum.consonants) {
        companions.add(ScriptProgressCompanion.insert(
          charId: cons.char,
          readingNextReviewDate: now,
          writingNextReviewDate: now,
        ));
      }
      for (final vow in scriptCurriculum.vowels) {
        companions.add(ScriptProgressCompanion.insert(
          charId: vow.char,
          readingNextReviewDate: now,
          writingNextReviewDate: now,
        ));
      }
      if (companions.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAllOnConflictUpdate(_db.scriptProgress, companions);
        });
      }
    });
  }

  Future<void> upsertChapterFromJson(String jsonString) async {
    final data = await isolateJsonDecode(jsonString);

    final chapterId = (data['chapter_id'] as num?)?.toInt() ?? (data['id'] as num?)?.toInt();
    final name = data['title_sk'] as String? ?? data['title_cz'] as String? ?? data['name'] as String? ?? 'Unknown Chapter';
    final orderIndex = (data['orderIndex'] as num?)?.toInt() ?? chapterId ?? 0;

    if (chapterId == null) {
      throw Exception('Chapter JSON is missing "id" or "chapter_id"');
    }

    await _db.transaction(() async {
      await _db.into(_db.chapters).insertOnConflictUpdate(
        ChaptersCompanion.insert(
          id: Value(chapterId),
          name: name,
          orderIndex: orderIndex,
        ),
      );

      final wordsJson = data['words'] as List<dynamic>? ?? [];
      final sentencesJson = data['sentences'] as List<dynamic>? ?? [];
      final allItems = [...wordsJson, ...sentencesJson];

      final wordCompanions = <WordsCompanion>[];
      var idx = 1;

      for (final rawWord in allItems) {
        final w = rawWord as Map<String, dynamic>;
        int? wordId;
        final rawId = w['id'];
        if (rawId is int) {
          wordId = rawId;
        } else if (rawId is String) {
          // E.g., w_1_0 or s_1_0
          // For words we can just use the digits, but sentences might conflict.
          // Let's ensure uniqueness by generating our own ID based on idx.
          wordId = (chapterId * 1000 + idx);
        }
        wordId ??= (chapterId * 1000 + idx);

        wordCompanions.add(WordsCompanion.insert(
          id: Value(wordId),
          chapterId: chapterId,
          cz: w['cz'] as String? ?? '',
          sk: w['sk'] as String? ?? '',
          th: w['th'] as String? ?? '',
          czph: w['czph'] as String? ?? '',
          skph: w['skph'] as String? ?? w['czph'] as String? ?? '',
          syllablesJson: Value(w["syllables"] != null ? jsonEncode(w["syllables"]) : null),
          en: Value(w['en'] as String? ?? ''),
        ));
        idx++;
      }

      if (wordCompanions.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAllOnConflictUpdate(_db.words, wordCompanions);
        });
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
    final now = DateTime.now();
    final chapters = await (_db.select(_db.chapters)
          ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
        .get();

    final query = _db.select(_db.words).join([
      leftOuterJoin(_db.cardProgress, _db.cardProgress.wordId.equalsExp(_db.words.id)),
    ]);

    final rows = await query.get();

    final chapterMap = <int, List<TypedResult>>{};
    for (final row in rows) {
      final word = row.readTable(_db.words);
      chapterMap.putIfAbsent(word.chapterId, () => []).add(row);
    }

    final out = <ChapterWithStats>[];
    for (final c in chapters) {
      final chapterRows = chapterMap[c.id] ?? [];

      var total = 0;
      var newWords = 0;
      var learning = 0;
      var learned = 0;
      var due = 0;

      for (final row in chapterRows) {
        final p = row.readTableOrNull(_db.cardProgress);
        final isHidden = p?.isHidden == true;

        if (!isHidden) {
          total++;
          if (isNewCard(p)) {
            newWords++;
          } else {
            if (isLearningCard(p!)) {
              learning++;
            } else if (isLearnedCard(p)) {
              learned++;
            }
            if (isDueCard(p, now)) {
              due++;
            }
          }
        }
      }

      out.add(ChapterWithStats(
        chapter: c,
        dueCount: due,
        newCount: newWords,
        learningCount: learning,
        learnedCount: learned,
        totalCount: total,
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
        lapseCount: 0,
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

  Future<List<Word>> searchWords(String query) async {
    if (query.isEmpty) return [];

    final searchPattern = '%$query%';
    return await (_db.select(_db.words)
          ..where((w) =>
              w.sk.like(searchPattern) |
              w.cz.like(searchPattern) |
              w.th.like(searchPattern) |
              w.skph.like(searchPattern) |
              w.czph.like(searchPattern) |
              w.en.like(searchPattern))
          ..orderBy([(w) => OrderingTerm.asc(w.id)]))
        .get();
  }

  /// Gets all new words across all chapters, excluding hidden cards.
  Future<List<Word>> getAllNewWords({int limit = 20}) async {
    final words = await _db.select(_db.words).get();
    if (words.isEmpty) return [];

    final ids = words.map((w) => w.id).toList();
    final progress = await getProgressForWords(ids);
    final newWords = words.where((w) {
      final p = progress[w.id];
      if (p?.isHidden == true) return false;
      return isNewCard(p);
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
      if (p == null || p.isHidden) return false;
      return isDueCard(p, now);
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
      if (p == null || p.isHidden) return false;
      return isLearnedCard(p);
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
      } else if (isNewCard(p)) {
        newWords++;
      } else {
        if (isLearningCard(p!)) {
          learning++;
        } else if (isLearnedCard(p)) {
          learned++;
        }
        if (isDueCard(p, now)) {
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
      lapseCount: 0,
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
      await updateCardProgressBatch(toUpdate);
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
      if (p == null || p.isHidden) return false;
      return isDueCard(p, now);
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
      if (p?.isHidden == true) return false;
      return isNewCard(p);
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
