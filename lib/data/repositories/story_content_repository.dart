import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/story_models.dart';

final storyContentRepositoryProvider = Provider<StoryContentRepository>((ref) {
  final repo = StoryContentRepository();
  repo.load();
  return repo;
});

class StoryContentRepository {
  StoryCurriculum? _curriculum;

  final Map<String, StoryAct> _actsById = {};
  final Map<int, StoryAct> _actsByChapterId = {};
  final Map<String, StoryNpc> _npcsById = {};
  final Map<String, StoryBiome> _biomesById = {};
  final Map<String, StoryScene> _scenesById = {};
  final Map<String, StoryScene> _scenesByChapterNode = {};
  final Map<String, StoryDialogueLine> _dialogueLinesById = {};
  final Map<String, StoryQuestion> _questionsById = {};
  final Map<String, StoryChoice> _choicesById = {};
  final Map<String, StoryJournalArtifact> _artifactsById = {};

  StoryCurriculum? get curriculum => _curriculum;
  bool get isLoaded => _curriculum != null;

  List<StoryAct> get acts => _curriculum?.acts ?? [];
  List<StoryNpc> get npcs => _curriculum?.npcs ?? [];
  List<StoryBiome> get biomes => _curriculum?.biomes ?? [];
  List<StoryScene> get scenes => _curriculum?.scenes ?? [];

  Future<void> load({String? jsonString}) async {
    try {
      final rawJson = jsonString ??
          await rootBundle.loadString('assets/story_curriculum.json');
      final Map<String, dynamic> decoded =
          json.decode(rawJson) as Map<String, dynamic>;
      final parsed = StoryCurriculum.fromJson(decoded);
      _populate(parsed);
    } catch (e, st) {
      debugPrint('StoryContentRepository load error: $e\n$st');
    }
  }

  void loadCurriculum(StoryCurriculum curriculum) {
    _populate(curriculum);
  }

  void _populate(StoryCurriculum parsed) {
    _curriculum = parsed;
    _actsById.clear();
    _actsByChapterId.clear();
    _npcsById.clear();
    _biomesById.clear();
    _scenesById.clear();
    _scenesByChapterNode.clear();
    _dialogueLinesById.clear();
    _questionsById.clear();
    _choicesById.clear();
    _artifactsById.clear();

    for (final act in parsed.acts) {
      _actsById[act.id] = act;
      for (final ch in act.chapterIds) {
        _actsByChapterId[ch] = act;
      }
    }

    for (final npc in parsed.npcs) {
      _npcsById[npc.id] = npc;
    }

    for (final biome in parsed.biomes) {
      _biomesById[biome.id] = biome;
    }

    for (final scene in parsed.scenes) {
      _scenesById[scene.id] = scene;
      _scenesByChapterNode['${scene.chapterId}_${scene.nodeIndex}'] = scene;
    }

    for (final line in parsed.dialogueLines) {
      _dialogueLinesById[line.id] = line;
    }

    for (final q in parsed.questions) {
      _questionsById[q.id] = q;
    }

    for (final choice in parsed.choices) {
      _choicesById[choice.id] = choice;
    }

    for (final art in parsed.journalArtifacts) {
      _artifactsById[art.id] = art;
    }
  }

  StoryAct? getActById(String id) => _actsById[id];
  StoryAct? getActForChapter(int chapterId) => _actsByChapterId[chapterId];
  StoryNpc? getNpcById(String id) => _npcsById[id];
  StoryBiome? getBiomeById(String id) => _biomesById[id];
  StoryScene? getSceneById(String id) => _scenesById[id];
  StoryScene? getSceneForNode(int chapterId, int nodeIndex) =>
      _scenesByChapterNode['${chapterId}_$nodeIndex'];
  StoryDialogueLine? getDialogueLineById(String id) => _dialogueLinesById[id];
  StoryQuestion? getQuestionById(String id) => _questionsById[id];
  StoryChoice? getChoiceById(String id) => _choicesById[id];
  StoryJournalArtifact? getJournalArtifactById(String id) => _artifactsById[id];

  List<String> validate({Set<int>? expectedChapterIds}) {
    final errors = <String>[];
    final curr = _curriculum;
    if (curr == null) {
      return ['Curriculum is not loaded'];
    }

    if (expectedChapterIds != null) {
      final actChapters = <int>{};
      for (final act in curr.acts) {
        for (final ch in act.chapterIds) {
          if (!actChapters.add(ch)) {
            errors.add('Duplicate chapter $ch assigned across acts');
          }
        }
      }
      for (final req in expectedChapterIds) {
        if (!actChapters.contains(req)) {
          errors.add('Chapter $req is missing from act assignments');
        }
      }
    }

    for (final act in curr.acts) {
      if (!_biomesById.containsKey(act.biomeId)) {
        errors.add('Act ${act.id} references missing biome ${act.biomeId}');
      }
      for (final npcId in act.npcIds) {
        if (!_npcsById.containsKey(npcId)) {
          errors.add('Act ${act.id} references missing NPC $npcId');
        }
      }
    }

    for (final scene in curr.scenes) {
      if (scene.nodeIndex < 0 || scene.nodeIndex > 3) {
        errors.add(
            'Scene ${scene.id} has invalid nodeIndex ${scene.nodeIndex} (expected 0-3)');
      }
      if (!_actsById.containsKey(scene.actId)) {
        errors.add('Scene ${scene.id} references missing act ${scene.actId}');
      }
      for (final npcId in scene.npcIds) {
        if (!_npcsById.containsKey(npcId)) {
          errors.add('Scene ${scene.id} references missing NPC $npcId');
        }
      }
      for (final lineId in scene.openingLineIds) {
        if (!_dialogueLinesById.containsKey(lineId)) {
          errors
              .add('Scene ${scene.id} references missing opening line $lineId');
        }
      }
      for (final qId in scene.questionIds) {
        if (!_questionsById.containsKey(qId)) {
          errors.add('Scene ${scene.id} references missing question $qId');
        }
      }
      if (scene.journalArtifactId != null &&
          !_artifactsById.containsKey(scene.journalArtifactId)) {
        errors.add(
            'Scene ${scene.id} references missing artifact ${scene.journalArtifactId}');
      }
    }

    for (final q in curr.questions) {
      if (q.promptLineId.isNotEmpty &&
          !_dialogueLinesById.containsKey(q.promptLineId)) {
        errors.add(
            'Question ${q.id} references missing prompt line ${q.promptLineId}');
      }
      for (final cId in q.choiceIds) {
        if (!_choicesById.containsKey(cId)) {
          errors.add('Question ${q.id} references missing choice $cId');
        }
      }
      if (q.correctChoiceId.isNotEmpty &&
          !q.choiceIds.contains(q.correctChoiceId)) {
        errors.add(
            'Question ${q.id} correctChoiceId ${q.correctChoiceId} is not in choiceIds');
      }
    }

    return errors;
  }
}
