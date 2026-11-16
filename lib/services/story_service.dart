import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/database/app_database.dart';
import '../data/models/story_models.dart';
import '../data/repositories/story_content_repository.dart';
import '../data/repositories/vocab_repository.dart' show appDatabaseProvider;

final storyServiceProvider = Provider<StoryService>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final repo = ref.watch(storyContentRepositoryProvider);
  return StoryService(db, repo);
});

class StoryChoiceResolution {
  final StoryChoice? choice;
  final bool isCorrect;
  final int affinityDelta;

  const StoryChoiceResolution({
    required this.choice,
    required this.isCorrect,
    required this.affinityDelta,
  });
}

class StoryNodeCompletionResult {
  final bool isFirstCompletion;
  final int xpAwarded;
  final String? unlockedArtifactId;

  const StoryNodeCompletionResult({
    required this.isFirstCompletion,
    required this.xpAwarded,
    this.unlockedArtifactId,
  });
}

class StoryService {
  final AppDatabase _db;
  final StoryContentRepository _contentRepo;

  StoryService(this._db, this._contentRepo);

  AppDatabase get db => _db;
  StoryContentRepository get contentRepo => _contentRepo;

  Future<StoryProgressData?> getStoryProgress(
      int chapterId, int nodeIndex) async {
    return (_db.select(_db.storyProgress)
          ..where((t) =>
              t.chapterId.equals(chapterId) & t.nodeIndex.equals(nodeIndex)))
        .getSingleOrNull();
  }

  Future<StoryProgressData> startOrResumeNode(
      int chapterId, int nodeIndex) async {
    final existing = await getStoryProgress(chapterId, nodeIndex);
    final scene = _contentRepo.getSceneForNode(chapterId, nodeIndex);
    final now = DateTime.now();

    if (existing != null) {
      if (existing.status == 'locked') {
        await (_db.update(_db.storyProgress)
              ..where((t) =>
                  t.chapterId.equals(chapterId) &
                  t.nodeIndex.equals(nodeIndex)))
            .write(StoryProgressCompanion(
          status: const Value('inProgress'),
          updatedAt: Value(now),
        ));
        return (await getStoryProgress(chapterId, nodeIndex))!;
      }
      return existing;
    }

    final newRow = StoryProgressCompanion(
      chapterId: Value(chapterId),
      nodeIndex: Value(nodeIndex),
      status: const Value('inProgress'),
      sceneId: Value(scene?.id),
      dialogueTurnIndex: const Value(0),
      startedAt: Value(now),
      attemptCount: const Value(1),
      updatedAt: Value(now),
    );
    await _db.into(_db.storyProgress).insert(newRow);
    return (await getStoryProgress(chapterId, nodeIndex))!;
  }

  Future<void> advanceDialogueTurn(
      int chapterId, int nodeIndex, int nextTurn) async {
    final now = DateTime.now();
    await (_db.update(_db.storyProgress)
          ..where((t) =>
              t.chapterId.equals(chapterId) & t.nodeIndex.equals(nodeIndex)))
        .write(StoryProgressCompanion(
      dialogueTurnIndex: Value(nextTurn),
      updatedAt: Value(now),
    ));
  }

  Future<StoryChoiceResolution> resolveChoice({
    required int chapterId,
    required int nodeIndex,
    required String choiceId,
    String? explicitNpcId,
    StoryChoice? explicitChoice,
  }) async {
    final choice = explicitChoice ?? _contentRepo.getChoiceById(choiceId);
    final isCorrect = choice?.isCorrect ?? false;
    final affinityDelta = choice?.affinityDelta ?? 0;

    final progress = await getStoryProgress(chapterId, nodeIndex);
    if (progress != null && choice != null && choice.storyFlags.isNotEmpty) {
      final existingFlags = <String>{};
      if (progress.storyFlagsJson != null &&
          progress.storyFlagsJson!.isNotEmpty) {
        try {
          final List<dynamic> decoded =
              json.decode(progress.storyFlagsJson!) as List<dynamic>;
          existingFlags.addAll(decoded.map((e) => e.toString()));
        } catch (_) {}
      }
      existingFlags.addAll(choice.storyFlags);
      await (_db.update(_db.storyProgress)
            ..where((t) =>
                t.chapterId.equals(chapterId) & t.nodeIndex.equals(nodeIndex)))
          .write(StoryProgressCompanion(
        storyFlagsJson: Value(json.encode(existingFlags.toList())),
        updatedAt: Value(DateTime.now()),
      ));
    }

    if (affinityDelta != 0) {
      String? targetNpcId = explicitNpcId;
      if (targetNpcId == null) {
        final scene = _contentRepo.getSceneForNode(chapterId, nodeIndex);
        if (scene != null && scene.npcIds.isNotEmpty) {
          targetNpcId = scene.npcIds.first;
        } else {
          final act = _contentRepo.getActForChapter(chapterId);
          if (act != null && act.npcIds.isNotEmpty) {
            targetNpcId = act.npcIds.first;
          }
        }
      }
      if (targetNpcId != null && targetNpcId.isNotEmpty) {
        await applyAffinityDelta(targetNpcId, affinityDelta);
      }
    }

    return StoryChoiceResolution(
      choice: choice,
      isCorrect: isCorrect,
      affinityDelta: affinityDelta,
    );
  }

  Future<StoryNodeCompletionResult> completeNode(
    int chapterId,
    int nodeIndex, {
    int defaultXp = 20,
  }) async {
    final progress = await getStoryProgress(chapterId, nodeIndex);
    final now = DateTime.now();

    if (progress != null &&
        (progress.status == 'completed' || progress.completedAt != null)) {
      return const StoryNodeCompletionResult(
        isFirstCompletion: false,
        xpAwarded: 0,
        unlockedArtifactId: null,
      );
    }

    final scene = _contentRepo.getSceneForNode(chapterId, nodeIndex);
    String? unlockedArtifact;

    if (scene != null && scene.journalArtifactId != null) {
      final unlocked = await unlockJournalArtifact(
        scene.journalArtifactId!,
        chapterId,
        scene.actId,
      );
      if (unlocked) {
        unlockedArtifact = scene.journalArtifactId;
      }
    }

    if (progress != null) {
      await (_db.update(_db.storyProgress)
            ..where((t) =>
                t.chapterId.equals(chapterId) & t.nodeIndex.equals(nodeIndex)))
          .write(StoryProgressCompanion(
        status: const Value('completed'),
        completedAt: Value(now),
        xpAwarded: Value(defaultXp),
        updatedAt: Value(now),
      ));
    } else {
      await _db.into(_db.storyProgress).insert(StoryProgressCompanion(
            chapterId: Value(chapterId),
            nodeIndex: Value(nodeIndex),
            status: const Value('completed'),
            sceneId: Value(scene?.id),
            dialogueTurnIndex: const Value(0),
            startedAt: Value(now),
            completedAt: Value(now),
            xpAwarded: Value(defaultXp),
            attemptCount: const Value(1),
            updatedAt: Value(now),
          ));
    }

    return StoryNodeCompletionResult(
      isFirstCompletion: true,
      xpAwarded: defaultXp,
      unlockedArtifactId: unlockedArtifact,
    );
  }

  Future<int> applyAffinityDelta(String npcId, int delta) async {
    final now = DateTime.now();
    final existing = await (_db.select(_db.npcAffinity)
          ..where((t) => t.npcId.equals(npcId)))
        .getSingleOrNull();

    final currentScore = existing?.score ?? 0;
    final newScore = (currentScore + delta).clamp(0, 100);

    final stage = _stageForScore(newScore);

    final companion = NpcAffinityCompanion(
      npcId: Value(npcId),
      score: Value(newScore),
      relationshipStage: Value(stage),
      lastInteractionAt: Value(now),
      updatedAt: Value(now),
    );

    await _db.into(_db.npcAffinity).insertOnConflictUpdate(companion);
    return newScore;
  }

  static String _stageForScore(int score) {
    if (score >= 75) return 'confidant';
    if (score >= 50) return 'friend';
    if (score >= 25) return 'acquaintance';
    return 'stranger';
  }

  Future<bool> unlockJournalArtifact(
    String artifactId,
    int chapterId,
    String actId, {
    Map<String, dynamic>? metadata,
  }) async {
    final existing = await (_db.select(_db.storyJournalEntries)
          ..where((t) => t.artifactId.equals(artifactId)))
        .getSingleOrNull();

    if (existing != null) {
      return false;
    }

    await _db.into(_db.storyJournalEntries).insert(StoryJournalEntriesCompanion(
          artifactId: Value(artifactId),
          chapterId: Value(chapterId),
          actId: Value(actId),
          unlockedAt: Value(DateTime.now()),
          metadataJson: Value(metadata != null ? json.encode(metadata) : null),
        ));
    return true;
  }

  Future<List<StoryJournalEntry>> getUnlockedJournalEntries() async {
    return _db.select(_db.storyJournalEntries).get();
  }

  Future<List<NpcAffinityData>> getAllNpcAffinities() async {
    return _db.select(_db.npcAffinity).get();
  }

  /// Migrates legacy SharedPreferences 'completed_adventure_nodes' entries into StoryProgress.
  Future<int> migrateLegacyCompletedNodes() async {
    final prefs = await SharedPreferences.getInstance();
    final legacyList = prefs.getStringList('completed_adventure_nodes') ?? [];
    int migratedCount = 0;
    final now = DateTime.now();

    for (final entry in legacyList) {
      final match = RegExp(r'^chapter_(\d+)_node_([0-3])$').firstMatch(entry);
      if (match != null) {
        final chapterId = int.tryParse(match.group(1)!);
        final nodeIndex = int.tryParse(match.group(2)!);
        if (chapterId != null &&
            nodeIndex != null &&
            chapterId >= 1 &&
            chapterId <= 80) {
          final existing = await getStoryProgress(chapterId, nodeIndex);
          if (existing == null) {
            await _db.into(_db.storyProgress).insert(StoryProgressCompanion(
                  chapterId: Value(chapterId),
                  nodeIndex: Value(nodeIndex),
                  status: const Value('completed'),
                  dialogueTurnIndex: const Value(0),
                  completedAt: Value(now),
                  updatedAt: Value(now),
                  attemptCount: const Value(1),
                ));
            migratedCount++;
          } else if (existing.status != 'completed') {
            await (_db.update(_db.storyProgress)
                  ..where((t) =>
                      t.chapterId.equals(chapterId) &
                      t.nodeIndex.equals(nodeIndex)))
                .write(StoryProgressCompanion(
              status: const Value('completed'),
              completedAt: Value(existing.completedAt ?? now),
              updatedAt: Value(now),
            ));
            migratedCount++;
          }
        }
      }
    }
    return migratedCount;
  }
}
