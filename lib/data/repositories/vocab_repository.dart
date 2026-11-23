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
import 'package:thajcina/utils/language_helper.dart';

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

const String kCurrentContentVersion = "2.0.3";

class SentenceReconciliationReport {
  final int reconciledCount;
  final int preservedUnmatchedCount;
  final List<String> ambiguousOrUnmatchedDetails;

  const SentenceReconciliationReport({
    required this.reconciledCount,
    required this.preservedUnmatchedCount,
    this.ambiguousOrUnmatchedDetails = const [],
  });

  @override
  String toString() =>
      'SentenceReconciliationReport(reconciled: $reconciledCount, preserved: $preservedUnmatchedCount, details: $ambiguousOrUnmatchedDetails)';
}

class CurriculumSyncReport {
  final int chaptersCount;
  final int wordsCount;
  final int sentencesCount;
  final int scriptCount;
  final int preservedCardProgressCount;
  final int preservedSentenceProgressCount;

  const CurriculumSyncReport({
    required this.chaptersCount,
    required this.wordsCount,
    required this.sentencesCount,
    required this.scriptCount,
    this.preservedCardProgressCount = 0,
    this.preservedSentenceProgressCount = 0,
  });

  @override
  String toString() =>
      'CurriculumSyncReport(chapters: $chaptersCount, words: $wordsCount, sentences: $sentencesCount, scripts: $scriptCount, cardProgress: $preservedCardProgressCount, sentenceProgress: $preservedSentenceProgressCount)';
}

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
      debugPrint(
          'Failed to load assets/script_curriculum.json: $e. Using in-memory fallback.');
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

    final chapterPaths = manifest
        .listAssets()
        .where((String key) =>
            key.startsWith('assets/chapters/') && key.endsWith('.json'))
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
          batch.insertAll(_db.scriptProgress, companions,
              mode: InsertMode.insertOrIgnore);
        });
      }
    });
  }

  Future<void> upsertChapterFromJson(String jsonString) async {
    final data = await isolateJsonDecode(jsonString);

    final chapterId =
        (data['chapter_id'] as num?)?.toInt() ?? (data['id'] as num?)?.toInt();
    final name = data['title_sk'] as String? ??
        data['title_cz'] as String? ??
        data['name'] as String? ??
        'Unknown Chapter';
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

      final wordCompanions = <WordsCompanion>[];
      var wIdx = 1;

      for (final rawWord in wordsJson) {
        final w = rawWord as Map<String, dynamic>;
        int? wordId;
        final rawId = w['id'];
        if (rawId is int) {
          wordId = rawId;
        } else if (rawId is String) {
          wordId = (chapterId * 1000 + wIdx);
        }
        wordId ??= (chapterId * 1000 + wIdx);

        wordCompanions.add(WordsCompanion.insert(
          id: Value(wordId),
          chapterId: chapterId,
          cz: w['cz'] as String? ?? '',
          sk: w['sk'] as String? ?? '',
          th: w['th'] as String? ?? '',
          czph: w['czph'] as String? ?? '',
          skph: w['skph'] as String? ?? w['czph'] as String? ?? '',
          syllablesJson:
              Value(w["syllables"] != null ? jsonEncode(w["syllables"]) : null),
          en: Value(w['en'] as String? ?? ''),
        ));
        wIdx++;
      }

      if (wordCompanions.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAllOnConflictUpdate(_db.words, wordCompanions);
        });
      }

      var sIdx = 0;
      for (final rawSentence in sentencesJson) {
        final s = rawSentence as Map<String, dynamic>;
        final rawId = s['id']?.toString() ?? 's_${chapterId}_$sIdx';
        final contentKey = rawId;
        final sourceId = rawId;

        final existing = await (_db.select(_db.sentences)
              ..where((tbl) => tbl.contentKey.equals(contentKey)))
            .getSingleOrNull();

        final companion = SentencesCompanion(
          id: existing != null ? Value(existing.id) : const Value.absent(),
          contentKey: Value(contentKey),
          chapterId: Value(chapterId),
          sourceId: Value(sourceId),
          sortIndex: Value(sIdx),
          th: Value(s['th'] as String? ?? ''),
          cz: Value(s['cz'] as String? ?? ''),
          sk: Value(s['sk'] as String? ?? ''),
          en: Value(s['en'] as String? ?? ''),
          czph: Value(s['czph'] as String? ?? ''),
          skph: Value(s['skph'] as String? ?? ''),
          segmentsJson:
              Value(s['segments'] != null ? jsonEncode(s['segments']) : null),
          tagsJson: Value(s['tags'] != null ? jsonEncode(s['tags']) : null),
          difficulty: Value((s['difficulty'] as num?)?.toInt() ?? 1),
          reviewable: Value((s['reviewable'] as bool?) ?? true),
        );

        if (existing != null) {
          await (_db.update(_db.sentences)
                ..where((tbl) => tbl.id.equals(existing.id)))
              .write(companion);
        } else {
          await _db.into(_db.sentences).insert(companion);
        }
        sIdx++;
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
      leftOuterJoin(
          _db.cardProgress, _db.cardProgress.wordId.equalsExp(_db.words.id)),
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
  Future<Map<int, CardProgressData>> getProgressForWords(
      List<int> wordIds) async {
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

  /// Gets all words in the entire database.
  Future<List<Word>> getAllWords() async {
    return await _db.select(_db.words).get();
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
    final lowerQuery = query.toLowerCase();
    final allMatches = await (_db.select(_db.words)
          ..orderBy([(w) => OrderingTerm.asc(w.id)]))
        .get();

    final sqlMatches = await (_db.select(_db.words)
          ..where((w) =>
              w.sk.like(searchPattern) |
              w.cz.like(searchPattern) |
              w.th.like(searchPattern) |
              w.skph.like(searchPattern) |
              w.czph.like(searchPattern) |
              w.en.like(searchPattern))
          ..orderBy([(w) => OrderingTerm.asc(w.id)]))
        .get();

    final matchedIds = {for (final w in sqlMatches) w.id};
    final enphExtras = allMatches.where((w) =>
        !matchedIds.contains(w.id) &&
        w.enph.toLowerCase().contains(lowerQuery));

    final combined = [...sqlMatches, ...enphExtras]
      ..sort((a, b) => a.id.compareTo(b.id));
    return combined;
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
    final progress = current[wordId] ??
        CardProgressData(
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
    await (_db.delete(_db.cardProgress)..where((p) => p.wordId.isIn(wordIds)))
        .go();
  }

  Future<void> updateCardProgressBatch(
      List<CardProgressData> progressList) async {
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
              lapseCount: Value(progress.lapseCount),
              lastReviewedAt: Value(progress.lastReviewedAt),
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
            lapseCount: Value(progress.lapseCount),
            lastReviewedAt: Value(progress.lastReviewedAt),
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
  Future<List<Word>> getNewWordsForChapters(List<int> chapterIds,
      {int limit = 5}) async {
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
  Future<List<Word>> getSeenWordsForChapters(List<int> chapterIds,
      {int limit = 50}) async {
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

  /// Gets due cards with high lapse counts (Memory Echo candidates).
  /// Excludes hidden cards and cards beyond accessible chapters.
  Future<List<Word>> getMemoryEchoWords({
    required List<int> accessibleChapterIds,
    int lapseThreshold = 4,
    int limit = 3,
    DateTime? now,
  }) async {
    if (accessibleChapterIds.isEmpty) return [];
    final clock = now ?? DateTime.now();

    final query = _db.select(_db.words).join([
      innerJoin(
          _db.cardProgress, _db.cardProgress.wordId.equalsExp(_db.words.id)),
    ])
      ..where(_db.words.chapterId.isIn(accessibleChapterIds))
      ..where(_db.cardProgress.isHidden.equals(false))
      ..where(_db.cardProgress.lapseCount.isBiggerOrEqualValue(lapseThreshold))
      ..where(_db.cardProgress.nextReviewDate.isSmallerOrEqualValue(clock))
      ..orderBy([
        OrderingTerm.desc(_db.cardProgress.lapseCount),
        OrderingTerm.asc(_db.cardProgress.nextReviewDate),
      ])
      ..limit(limit);

    final rows = await query.get();
    return rows.map((r) => r.readTable(_db.words)).toList();
  }

  /// Gets progress for a single Thai character.
  Future<ScriptProgressData?> getScriptProgress(String charId) async {
    return await (_db.select(_db.scriptProgress)
          ..where((s) => s.charId.equals(charId)))
        .getSingleOrNull();
  }

  /// Gets progress for all script elements.
  Future<Map<String, ScriptProgressData>> getAllScriptProgress() async {
    final rows = await _db.select(_db.scriptProgress).get();
    return {for (final row in rows) row.charId: row};
  }

  /// Records reading practice for a character, advancing SM-2 metrics.
  Future<void> recordScriptReadingPractice(
    String charId, {
    required bool isCorrect,
    DateTime? now,
  }) async {
    final clock = now ?? DateTime.now();
    final existing = await getScriptProgress(charId);

    final rating = isCorrect ? 4 : 0;
    final ease = existing?.readingEaseFactor ?? 2.5;
    final reps = existing?.readingRepetitions ?? 0;
    final interval = existing?.readingInterval ?? 0;

    int newReps;
    int newInterval;
    DateTime nextReview;

    if (rating == 0) {
      newReps = 0;
      newInterval = 0;
      nextReview = clock.add(const Duration(minutes: 5));
    } else {
      newReps = reps + 1;
      if (newReps == 1) {
        newInterval = 1;
      } else if (newReps == 2) {
        newInterval = 6;
      } else {
        newInterval = (interval * ease).round();
      }
      nextReview = clock.add(Duration(days: newInterval));
    }

    final newEase = max(1.3, ease + (isCorrect ? 0.1 : -0.2));

    await _db.into(_db.scriptProgress).insertOnConflictUpdate(
          ScriptProgressCompanion(
            charId: Value(charId),
            readingEaseFactor: Value(newEase),
            readingInterval: Value(newInterval),
            readingRepetitions: Value(newReps),
            readingNextReviewDate: Value(nextReview),
            writingEaseFactor: Value(existing?.writingEaseFactor ?? 2.5),
            writingInterval: Value(existing?.writingInterval ?? 0),
            writingRepetitions: Value(existing?.writingRepetitions ?? 0),
            writingNextReviewDate:
                Value(existing?.writingNextReviewDate ?? clock),
          ),
        );
  }

  /// Records writing practice for a character, advancing writing SM-2 metrics independently.
  Future<void> recordScriptWritingPractice(
    String charId, {
    required bool isCorrect,
    DateTime? now,
  }) async {
    final clock = now ?? DateTime.now();
    final existing = await getScriptProgress(charId);

    final rating = isCorrect ? 4 : 0;
    final ease = existing?.writingEaseFactor ?? 2.5;
    final reps = existing?.writingRepetitions ?? 0;
    final interval = existing?.writingInterval ?? 0;

    int newReps;
    int newInterval;
    DateTime nextReview;

    if (rating == 0) {
      newReps = 0;
      newInterval = 0;
      nextReview = clock.add(const Duration(minutes: 5));
    } else {
      newReps = reps + 1;
      if (newReps == 1) {
        newInterval = 1;
      } else if (newReps == 2) {
        newInterval = 6;
      } else {
        newInterval = (interval * ease).round();
      }
      nextReview = clock.add(Duration(days: newInterval));
    }

    final newEase = max(1.3, ease + (isCorrect ? 0.1 : -0.2));

    await _db.into(_db.scriptProgress).insertOnConflictUpdate(
          ScriptProgressCompanion(
            charId: Value(charId),
            readingEaseFactor: Value(existing?.readingEaseFactor ?? 2.5),
            readingInterval: Value(existing?.readingInterval ?? 0),
            readingRepetitions: Value(existing?.readingRepetitions ?? 0),
            readingNextReviewDate:
                Value(existing?.readingNextReviewDate ?? clock),
            writingEaseFactor: Value(newEase),
            writingInterval: Value(newInterval),
            writingRepetitions: Value(newReps),
            writingNextReviewDate: Value(nextReview),
          ),
        );
  }

  /// Gets all sentences for a specific chapter in deterministic order.
  Future<List<Sentence>> getSentencesForChapter(int chapterId) async {
    return await (_db.select(_db.sentences)
          ..where((s) => s.chapterId.equals(chapterId))
          ..orderBy([
            (s) => OrderingTerm.asc(s.sortIndex),
            (s) => OrderingTerm.asc(s.id)
          ]))
        .get();
  }

  /// Gets all reviewable sentences due for review.
  Future<List<Sentence>> getAllDueSentences() async {
    final now = DateTime.now();
    final sentences = await (_db.select(_db.sentences)
          ..where((s) => s.reviewable.equals(true)))
        .get();
    if (sentences.isEmpty) return [];

    final ids = sentences.map((s) => s.id).toList();
    final progress = await getProgressForSentences(ids);
    return sentences.where((s) {
      final p = progress[s.id];
      if (p == null || p.isHidden) return false;
      return !p.nextReviewDate.isAfter(now);
    }).toList();
  }

  /// Gets new reviewable sentences (never reviewed).
  Future<List<Sentence>> getAllNewSentences({int limit = 10}) async {
    final sentences = await (_db.select(_db.sentences)
          ..where((s) => s.reviewable.equals(true)))
        .get();
    if (sentences.isEmpty) return [];

    final ids = sentences.map((s) => s.id).toList();
    final progress = await getProgressForSentences(ids);
    final newSentences = sentences.where((s) {
      final p = progress[s.id];
      if (p?.isHidden == true) return false;
      return p == null || p.lastRating == null;
    }).toList();

    return newSentences.take(limit).toList();
  }

  /// Returns progress for given sentence IDs.
  Future<Map<int, SentenceProgressData>> getProgressForSentences(
      List<int> sentenceIds) async {
    if (sentenceIds.isEmpty) return {};
    final progress = await (_db.select(_db.sentenceProgress)
          ..where((p) => p.sentenceId.isIn(sentenceIds)))
        .get();
    final existing = {for (final p in progress) p.sentenceId: p};
    final missing =
        sentenceIds.where((id) => !existing.containsKey(id)).toList();
    for (final id in missing) {
      existing[id] = SentenceProgressData(
        sentenceId: id,
        easeFactor: 2.5,
        interval: 1,
        repetitions: 0,
        nextReviewDate: DateTime.now(),
        isHidden: false,
        lastRating: null,
        lapseCount: 0,
      );
    }
    return existing;
  }

  /// Upserts single sentence progress row.
  Future<void> updateSentenceProgress(SentenceProgressData progress) async {
    await _db.into(_db.sentenceProgress).insertOnConflictUpdate(
          SentenceProgressCompanion.insert(
            sentenceId: Value(progress.sentenceId),
            easeFactor: Value(progress.easeFactor),
            interval: Value(progress.interval),
            repetitions: Value(progress.repetitions),
            nextReviewDate: progress.nextReviewDate,
            lastRating: Value(progress.lastRating),
            lastReviewedAt: Value(progress.lastReviewedAt),
            lapseCount: Value(progress.lapseCount),
            isHidden: Value(progress.isHidden),
          ),
        );
  }

  /// Batch update for sentence progress.
  Future<void> updateSentenceProgressBatch(
      List<SentenceProgressData> progressList) async {
    if (progressList.isEmpty) return;
    await _db.batch((batch) {
      for (final p in progressList) {
        batch.insert(
          _db.sentenceProgress,
          SentenceProgressCompanion.insert(
            sentenceId: Value(p.sentenceId),
            easeFactor: Value(p.easeFactor),
            interval: Value(p.interval),
            repetitions: Value(p.repetitions),
            nextReviewDate: p.nextReviewDate,
            lastRating: Value(p.lastRating),
            lastReviewedAt: Value(p.lastReviewedAt),
            lapseCount: Value(p.lapseCount),
            isHidden: Value(p.isHidden),
          ),
          mode: InsertMode.insertOrReplace,
        );
      }
    });
  }

  /// Returns the total count of rows in the Sentences table.
  Future<int> getSentenceCount() async {
    final countExp = _db.sentences.id.count();
    final query = _db.selectOnly(_db.sentences)..addColumns([countExp]);
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  /// Reconciles legacy database state where sentences were mis-modeled as rows in [Words].
  /// Matches pseudo-words against the canonical [Sentences] table for each chapter.
  /// If a legacy row has [CardProgress], copies it into [SentenceProgress].
  /// Deletes the legacy [CardProgress] and [Words] row only after successful verification.
  /// Any row that cannot be confidently matched to a known sentence is preserved.
  Future<SentenceReconciliationReport> reconcileLegacySentences() async {
    var reconciledCount = 0;
    var preservedUnmatchedCount = 0;
    final details = <String>[];

    final chapters = await _db.select(_db.chapters).get();

    for (final chapter in chapters) {
      final sentences = await getSentencesForChapter(chapter.id);
      if (sentences.isEmpty) continue;

      // Group sentences by Thai text
      final sentencesByTh = <String, List<Sentence>>{};
      for (final s in sentences) {
        final key = s.th.trim();
        sentencesByTh.putIfAbsent(key, () => []).add(s);
      }

      final words = await getWordsForChapter(chapter.id);

      for (final w in words) {
        final thKey = w.th.trim();
        final candidates = sentencesByTh[thKey];
        if (candidates == null || candidates.isEmpty) {
          // Normal vocabulary word, preserve without change.
          continue;
        }

        Sentence? matchingSentence;
        if (candidates.length == 1) {
          matchingSentence = candidates.first;
        } else {
          // Disambiguate by translations
          final czMatch =
              candidates.where((s) => s.cz.trim() == w.cz.trim()).toList();
          final skMatch =
              candidates.where((s) => s.sk.trim() == w.sk.trim()).toList();

          if (czMatch.length == 1) {
            matchingSentence = czMatch.first;
          } else if (skMatch.length == 1) {
            matchingSentence = skMatch.first;
          } else {
            preservedUnmatchedCount++;
            details.add(
              'Chapter ${chapter.id}: Word ${w.id} ("${w.th}") is ambiguous among ${candidates.length} sentences with IDs [${candidates.map((c) => c.id).join(', ')}]. Preserved in words table.',
            );
            continue;
          }
        }

        // Matched a legacy sentence row in Words table
        final targetSentence = matchingSentence;

        await _db.transaction(() async {
          final existingSp = await (_db.select(_db.sentenceProgress)
                ..where((p) => p.sentenceId.equals(targetSentence.id)))
              .getSingleOrNull();

          final cardProg = await (_db.select(_db.cardProgress)
                ..where((p) => p.wordId.equals(w.id)))
              .getSingleOrNull();

          if (existingSp == null && cardProg != null) {
            await _db.into(_db.sentenceProgress).insert(
                  SentenceProgressCompanion.insert(
                    sentenceId: Value(targetSentence.id),
                    easeFactor: Value(cardProg.easeFactor),
                    interval: Value(cardProg.interval),
                    repetitions: Value(cardProg.repetitions),
                    nextReviewDate: cardProg.nextReviewDate,
                    lastRating: Value(cardProg.lastRating),
                    lastReviewedAt: Value(cardProg.lastReviewedAt),
                    lapseCount: Value(cardProg.lapseCount),
                    isHidden: Value(cardProg.isHidden),
                  ),
                );

            // Read back / verify inserted record before deleting old progress
            final verified = await (_db.select(_db.sentenceProgress)
                  ..where((p) => p.sentenceId.equals(targetSentence.id)))
                .getSingleOrNull();
            if (verified == null) {
              throw StateError(
                'Failed to verify SentenceProgress insertion for sentence ${targetSentence.id}',
              );
            }
          }

          if (cardProg != null) {
            await (_db.delete(_db.cardProgress)
                  ..where((p) => p.wordId.equals(w.id)))
                .go();
          }

          await (_db.delete(_db.words)..where((tbl) => tbl.id.equals(w.id)))
              .go();
          reconciledCount++;
        });
      }
    }

    return SentenceReconciliationReport(
      reconciledCount: reconciledCount,
      preservedUnmatchedCount: preservedUnmatchedCount,
      ambiguousOrUnmatchedDetails: details,
    );
  }

  /// Manually re-syncs all curriculum chapters and script elements from bundled assets.
  /// Preserves user SRS progress on words ([CardProgress]), sentences ([SentenceProgress]),
  /// and script elements ([ScriptProgress]).
  /// Returns a [CurriculumSyncReport] with the counts of synchronized entities and preserved progress.
  Future<CurriculumSyncReport> resyncFromAssets() async {
    _scriptCurriculum = null;
    await initializeFromAssets();

    final chaptersCountExp = _db.chapters.id.count();
    final chaptersRow = await (_db.selectOnly(_db.chapters)..addColumns([chaptersCountExp])).getSingle();
    final chaptersCount = chaptersRow.read(chaptersCountExp) ?? 0;

    final wordsCountExp = _db.words.id.count();
    final wordsRow = await (_db.selectOnly(_db.words)..addColumns([wordsCountExp])).getSingle();
    final wordsCount = wordsRow.read(wordsCountExp) ?? 0;

    final sentencesCount = await getSentenceCount();

    final scriptCountExp = _db.scriptProgress.charId.count();
    final scriptRow = await (_db.selectOnly(_db.scriptProgress)..addColumns([scriptCountExp])).getSingle();
    final scriptCount = scriptRow.read(scriptCountExp) ?? 0;

    final cardProgExp = _db.cardProgress.wordId.count();
    final cardProgRow = await (_db.selectOnly(_db.cardProgress)..addColumns([cardProgExp])).getSingle();
    final cardProgCount = cardProgRow.read(cardProgExp) ?? 0;

    final sentenceProgExp = _db.sentenceProgress.sentenceId.count();
    final sentenceProgRow = await (_db.selectOnly(_db.sentenceProgress)..addColumns([sentenceProgExp])).getSingle();
    final sentenceProgCount = sentenceProgRow.read(sentenceProgExp) ?? 0;

    return CurriculumSyncReport(
      chaptersCount: chaptersCount,
      wordsCount: wordsCount,
      sentencesCount: sentencesCount,
      scriptCount: scriptCount,
      preservedCardProgressCount: cardProgCount,
      preservedSentenceProgressCount: sentenceProgCount,
    );
  }
}
