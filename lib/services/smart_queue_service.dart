import 'dart:math';

import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/srs_service.dart';

/// The type of a queue item determines its origin and display behavior.
enum QueueItemType { newCard, review, relearn, reinjected, memoryEcho }

/// A single item in the smart study queue.
class QueueItem {
  QueueItem({
    required this.word,
    required this.progress,
    required this.type,
    this.requeueAfter = 0,
    this.timesSeenInSession = 0,
  });

  final Word word;
  CardProgressData progress;
  QueueItemType type;
  int requeueAfter;
  int timesSeenInSession;
}

/// Session-level statistics.
class SessionStats {
  int cardsStudied = 0;
  int newWordsStudied = 0;
  int reviewedCount = 0;
  int learnedCount = 0; // rating 4 only
}

/// Manages an in-memory queue of cards for a smart, infinite study session.
///
/// Cards are never permanently removed — they recycle with progressive spacing.
/// The queue automatically replenishes new cards when running low.
class SmartQueueService {
  SmartQueueService({
    required this.repo,
    required this.srsService,
    required this.chapterIds,
  });

  final VocabRepository repo;
  final SrsService srsService;
  final List<int> chapterIds;

  final List<QueueItem> _queue = [];
  final List<QueueItem> _waiting = []; // items waiting to be re-inserted
  final Set<int> _sessionNewWordIds = {};
  final SessionStats stats = SessionStats();

  /// Map to track original progress of cards modified during this session.
  /// Used to discard session changes.
  final Map<int, CardProgressData> _originalProgress = {};

  /// Removes a word from the original progress map.
  /// Useful when we want to keep changes (like hiding) even if the session is discarded.
  void removeFromOriginalProgress(int wordId) {
    _originalProgress.remove(wordId);
  }

  int _advanceCounter = 0; // total advances, used for waiting countdown

  /// Whether the queue has cards ready or waiting.
  bool get hasCards => _queue.isNotEmpty || _waiting.isNotEmpty;

  /// The current card at the front of the queue, or null if empty.
  QueueItem? get currentCard => _queue.isNotEmpty ? _queue.first : null;

  /// Loads words and progress from selected chapters and builds the initial queue.
  Future<void> initialize() async {
    final dueWords = await repo.getDueWordsForChapters(chapterIds);
    final newWords = await repo.getNewWordsForChapters(chapterIds, limit: 5);

    // Get progress for all these words
    final allWordIds = [
      ...dueWords.map((w) => w.id),
      ...newWords.map((w) => w.id),
    ];
    final progressMap = await repo.getProgressForWords(allWordIds);

    // Add due review cards first
    for (final word in dueWords) {
      _queue.add(QueueItem(
        word: word,
        progress: progressMap[word.id]!,
        type: QueueItemType.review,
      ));
    }

    // Interleave new cards: 1 new every 5 reviews
    final newItems = <QueueItem>[];
    for (final word in newWords) {
      _sessionNewWordIds.add(word.id);
      newItems.add(QueueItem(
        word: word,
        progress: progressMap[word.id]!,
        type: QueueItemType.newCard,
      ));
    }

    _interleaveNewCards(newItems);
  }

  /// Injects up to [limit] due memory echo cards (high-lapse cards) into the queue.
  /// Does not interrupt an active lesson or duplicate cards already in the session.
  Future<int> injectMemoryEchoes({
    int limit = 2,
    int lapseThreshold = 4,
    DateTime? now,
  }) async {
    final existingWordIds = {
      ..._queue.map((q) => q.word.id),
      ..._waiting.map((w) => w.word.id),
      ..._originalProgress.keys,
    };

    final candidates = await repo.getMemoryEchoWords(
      accessibleChapterIds: chapterIds,
      lapseThreshold: lapseThreshold,
      limit: limit + 5,
      now: now,
    );

    final toInject = candidates
        .where((w) => !existingWordIds.contains(w.id))
        .take(limit)
        .toList();
    if (toInject.isEmpty) return 0;

    final progressMap =
        await repo.getProgressForWords(toInject.map((w) => w.id).toList());
    final echoItems = toInject
        .map((w) => QueueItem(
              word: w,
              progress: progressMap[w.id]!,
              type: QueueItemType.memoryEcho,
            ))
        .toList();

    _interleaveNewCards(echoItems);
    return echoItems.length;
  }

  /// Interleaves new cards into the queue: 1 new card every 5 existing cards.
  void _interleaveNewCards(List<QueueItem> newItems) {
    if (newItems.isEmpty) return;
    if (_queue.isEmpty) {
      _queue.addAll(newItems);
      return;
    }

    int insertIndex = 0;
    for (final item in newItems) {
      // Place after every 5 cards, but don't exceed queue length
      insertIndex += 5;
      if (insertIndex > _queue.length) {
        _queue.add(item);
      } else {
        _queue.insert(insertIndex, item);
        insertIndex++; // account for the inserted item
      }
    }
  }

  /// Processes a rating for the current card and advances the queue.
  ///
  /// Rating: 0 = Znovu, 2 = Náročné, 3 = OK, 4 = Ľahké
  Future<void> discardSession() async {
    if (_originalProgress.isNotEmpty) {
      await repo.updateCardProgressBatch(_originalProgress.values.toList());
    }
    _originalProgress.clear();
  }

  Future<void> skipAndHideCurrent({bool hide = false}) async {
    if (_queue.isEmpty) return;

    final item = _queue.first;
    if (!_originalProgress.containsKey(item.word.id)) {
      _originalProgress[item.word.id] = item.progress.copyWith();
    }

    if (hide) {
      item.progress = item.progress.copyWith(isHidden: true);
      await repo.updateCardProgress(item.progress);
      removeFromOriginalProgress(item.word.id);
    }

    // Simply remove the card, don't requeue it, update stats but no learning update
    _queue.removeAt(0);

    if (_queue.length < 3) {
      await _replenish();
    }
  }

  Future<void> advance(int rating) async {
    if (_queue.isEmpty) return;

    final item = _queue.removeAt(0);
    if (!_originalProgress.containsKey(item.word.id)) {
      _originalProgress[item.word.id] = item.progress.copyWith();
    }

    item.timesSeenInSession++;
    _advanceCounter++;

    // Update stats
    stats.cardsStudied++;
    if (item.type == QueueItemType.newCard && item.timesSeenInSession == 1) {
      stats.newWordsStudied++;
    }
    if (item.timesSeenInSession == 1 && item.type != QueueItemType.newCard) {
      stats.reviewedCount++;
    }

    // Process SRS and determine requeue behavior
    final updatedProgress = srsService.review(item.progress, rating);
    item.progress = updatedProgress;

    switch (rating) {
      case 0: // Znovu — requeue after 3, save to DB to track learning state
        item.type = QueueItemType.relearn;
        item.requeueAfter = _advanceCounter + 3;
        await repo.updateCardProgress(updatedProgress);
        _waiting.add(item);
        break;

      case 2: // Náročné — requeue after 8, save to DB
        item.type = QueueItemType.reinjected;
        item.requeueAfter = _advanceCounter + 8;
        await repo.updateCardProgress(updatedProgress);
        _waiting.add(item);
        break;

      case 3: // OK — save to DB, requeue progressively (15, 30, 60, 120…)
        final baseGap = 15 * _progressiveMultiplier(item.timesSeenInSession);
        item.type = QueueItemType.reinjected;
        item.requeueAfter = _advanceCounter + baseGap;
        await repo.updateCardProgress(updatedProgress);
        _waiting.add(item);
        break;

      case 4: // Ľahké — save to DB, counts as naučené, requeue progressively (30, 60, 120…)
        stats.learnedCount++;
        final baseGap = 30 * _progressiveMultiplier(item.timesSeenInSession);
        item.type = QueueItemType.reinjected;
        item.requeueAfter = _advanceCounter + baseGap;
        await repo.updateCardProgress(updatedProgress);
        _waiting.add(item);
        break;
      default:
        assert(false, 'Unknown rating: $rating');
        break;
    }

    // Move waiting items whose countdown has arrived back into the queue
    _promoteWaiting();

    // Auto-replenish: when queue runs low, inject more new cards
    if (_queue.length < 3) {
      await _replenish();
    }
  }

  /// Checks waiting items and promotes them back into the active queue.
  void _promoteWaiting() {
    final ready =
        _waiting.where((item) => _advanceCounter >= item.requeueAfter).toList();
    for (final item in ready) {
      _waiting.remove(item);
      // Insert at a random position in the second half of the queue for variety
      final insertPos = _queue.isEmpty
          ? 0
          : (_queue.length ~/ 2) + Random().nextInt((_queue.length ~/ 2) + 1);
      _queue.insert(insertPos.clamp(0, _queue.length), item);
    }
  }

  /// Fetches more new cards when the queue is running low.
  Future<void> _replenish() async {
    // Get new words not yet seen in this session
    final candidates = await repo.getNewWordsForChapters(chapterIds, limit: 10);
    final fresh = candidates
        .where((w) => !_sessionNewWordIds.contains(w.id))
        .take(5)
        .toList();

    if (fresh.isEmpty) {
      // No more new cards — also try to get due cards that have become due during session
      final dueWords = await repo.getDueWordsForChapters(chapterIds);
      final freshDue = dueWords
          .where((w) =>
              !_queue.any((q) => q.word.id == w.id) &&
              !_waiting.any((q) => q.word.id == w.id))
          .take(5)
          .toList();
      if (freshDue.isNotEmpty) {
        final ids = freshDue.map((w) => w.id).toList();
        final progressMap = await repo.getProgressForWords(ids);
        for (final word in freshDue) {
          _queue.add(QueueItem(
            word: word,
            progress: progressMap[word.id]!,
            type: QueueItemType.review,
          ));
        }
      }
      return;
    }

    final ids = fresh.map((w) => w.id).toList();
    final progressMap = await repo.getProgressForWords(ids);
    for (final word in fresh) {
      _sessionNewWordIds.add(word.id);
      _queue.add(QueueItem(
        word: word,
        progress: progressMap[word.id]!,
        type: QueueItemType.newCard,
      ));
    }
  }

  /// Returns a doubling multiplier based on how many times a card has been seen.
  /// 1st time: 1x, 2nd time: 2x, 3rd time: 4x, etc.
  int _progressiveMultiplier(int timesSeen) {
    if (timesSeen <= 1) return 1;
    return 1 << (timesSeen - 1); // 2^(n-1): 1, 2, 4, 8, 16…
  }
}
