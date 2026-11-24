import 'package:thajcina/utils/language_helper.dart';

class LocalizedText {
  final String cz;
  final String sk;
  final String en;
  final String th;

  const LocalizedText({
    required this.cz,
    required this.sk,
    required this.en,
    required this.th,
  });

  factory LocalizedText.fromJson(Map<String, dynamic> json) {
    return LocalizedText(
      cz: json['cz'] as String? ?? '',
      sk: json['sk'] as String? ?? json['cz'] as String? ?? '',
      en: json['en'] as String? ?? '',
      th: json['th'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'cz': cz,
        'sk': sk,
        'en': en,
        'th': th,
      };

  String forLocale(String locale) {
    switch (locale) {
      case 'sk':
      case 'skph':
        return sk.isNotEmpty ? sk : cz;
      case 'cz':
      case 'czph':
        return cz.isNotEmpty ? cz : sk;
      case 'th':
        return th.isNotEmpty ? th : en;
      case 'en':
      case 'enph':
      default:
        return en.isNotEmpty ? en : (sk.isNotEmpty ? sk : cz);
    }
  }
}

class StoryAct {
  final String id;
  final int order;
  final LocalizedText title;
  final List<int> chapterIds;
  final String biomeId;
  final String locationId;
  final LocalizedText summary;
  final String objectiveId;
  final List<String> npcIds;
  final String chapterMilestoneId;

  const StoryAct({
    required this.id,
    required this.order,
    required this.title,
    required this.chapterIds,
    required this.biomeId,
    required this.locationId,
    required this.summary,
    required this.objectiveId,
    required this.npcIds,
    required this.chapterMilestoneId,
  });

  factory StoryAct.fromJson(Map<String, dynamic> json) {
    return StoryAct(
      id: json['id'] as String,
      order: (json['order'] as num).toInt(),
      title: LocalizedText.fromJson(
          Map<String, dynamic>.from(json['title'] ?? {})),
      chapterIds: (json['chapterIds'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      biomeId: json['biomeId'] as String,
      locationId: json['locationId'] as String,
      summary: LocalizedText.fromJson(
          Map<String, dynamic>.from(json['summary'] ?? {})),
      objectiveId: json['objectiveId'] as String,
      npcIds:
          (json['npcIds'] as List<dynamic>).map((e) => e.toString()).toList(),
      chapterMilestoneId: json['chapterMilestoneId'] as String,
    );
  }
}

class StoryNpc {
  final String id;
  final String nameTh;
  final String romanizedName;
  final LocalizedText displayName;
  final String role;
  final String voiceProfile;
  final String defaultRegister;
  final List<String> personalityTags;
  final List<int> associatedChapterIds;
  final bool affinityEnabled;
  final String portraitAsset;

  const StoryNpc({
    required this.id,
    required this.nameTh,
    required this.romanizedName,
    required this.displayName,
    required this.role,
    required this.voiceProfile,
    required this.defaultRegister,
    required this.personalityTags,
    required this.associatedChapterIds,
    required this.affinityEnabled,
    this.portraitAsset = '',
  });

  factory StoryNpc.fromJson(Map<String, dynamic> json) {
    return StoryNpc(
      id: json['id'] as String,
      nameTh: json['nameTh'] as String? ?? '',
      romanizedName: json['romanizedName'] as String? ?? '',
      displayName: LocalizedText.fromJson(
          Map<String, dynamic>.from(json['displayName'] ?? {})),
      role: json['role'] as String? ?? '',
      voiceProfile: json['voiceProfile'] as String? ?? '',
      defaultRegister: json['defaultRegister'] as String? ?? '',
      personalityTags: (json['personalityTags'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      associatedChapterIds:
          (json['associatedChapterIds'] as List<dynamic>? ?? [])
              .map((e) => (e as num).toInt())
              .toList(),
      affinityEnabled: json['affinityEnabled'] as bool? ?? false,
      portraitAsset: json['portraitAsset'] as String? ?? '',
    );
  }
}

class StoryBiome {
  final String id;
  final String paletteToken;
  final String backgroundAsset;
  final String renderMode;

  const StoryBiome({
    required this.id,
    required this.paletteToken,
    this.backgroundAsset = '',
    this.renderMode = 'procedural',
  });

  factory StoryBiome.fromJson(Map<String, dynamic> json) {
    return StoryBiome(
      id: json['id'] as String,
      paletteToken: json['paletteToken'] as String? ?? '',
      backgroundAsset: json['backgroundAsset'] as String? ?? '',
      renderMode: json['renderMode'] as String? ?? 'procedural',
    );
  }
}

class StoryScene {
  final String id;
  final int chapterId;
  final int nodeIndex;
  final String actId;
  final String locationId;
  final List<String> npcIds;
  final String sceneType;
  final LocalizedText objective;
  final List<String> openingLineIds;
  final List<String> questionIds;
  final List<String> completionFlags;
  final String? journalArtifactId;

  const StoryScene({
    required this.id,
    required this.chapterId,
    required this.nodeIndex,
    required this.actId,
    required this.locationId,
    required this.npcIds,
    required this.sceneType,
    required this.objective,
    required this.openingLineIds,
    required this.questionIds,
    required this.completionFlags,
    this.journalArtifactId,
  });

  factory StoryScene.fromJson(Map<String, dynamic> json) {
    return StoryScene(
      id: json['id'] as String,
      chapterId: (json['chapterId'] as num).toInt(),
      nodeIndex: (json['nodeIndex'] as num).toInt(),
      actId: json['actId'] as String,
      locationId: json['locationId'] as String,
      npcIds: (json['npcIds'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      sceneType: json['sceneType'] as String? ?? 'encounter',
      objective: LocalizedText.fromJson(
          Map<String, dynamic>.from(json['objective'] ?? {})),
      openingLineIds: (json['openingLineIds'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      questionIds: (json['questionIds'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      completionFlags: (json['completionFlags'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      journalArtifactId: json['journalArtifactId'] as String?,
    );
  }
}

class StoryDialogueLine {
  final String id;
  final String sceneId;
  final int turnIndex;
  final String speakerId;
  final String thai;
  final String czph;
  final String skph;
  final String enph;
  final String cz;
  final String sk;
  final String en;
  final String intent;
  final List<String> learningTargetIds;

  const StoryDialogueLine({
    required this.id,
    required this.sceneId,
    required this.turnIndex,
    required this.speakerId,
    required this.thai,
    required this.czph,
    required this.skph,
    this.enph = '',
    required this.cz,
    required this.sk,
    required this.en,
    required this.intent,
    required this.learningTargetIds,
  });

  String phoneticForLocale(String locale) =>
      AppTexts.phoneticFor(locale, skph: skph, czph: czph, enph: enph);

  factory StoryDialogueLine.fromJson(Map<String, dynamic> json) {
    return StoryDialogueLine(
      id: json['id'] as String,
      sceneId: json['sceneId'] as String,
      turnIndex: (json['turnIndex'] as num?)?.toInt() ?? 0,
      speakerId: json['speakerId'] as String? ?? '',
      thai: json['thai'] as String? ?? '',
      czph: json['czph'] as String? ?? '',
      skph: json['skph'] as String? ?? '',
      enph: json['enph'] as String? ?? '',
      cz: json['cz'] as String? ?? '',
      sk: json['sk'] as String? ?? '',
      en: json['en'] as String? ?? '',
      intent: json['intent'] as String? ?? '',
      learningTargetIds: (json['learningTargetIds'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}

class StoryQuestion {
  final String id;
  final String sceneId;
  final String type;
  final String promptLineId;
  final List<String> targetIds;
  final List<String> choiceIds;
  final String correctChoiceId;
  final LocalizedText explanation;
  final String retryPolicy;
  final String? affinityEventId;

  const StoryQuestion({
    required this.id,
    required this.sceneId,
    required this.type,
    required this.promptLineId,
    required this.targetIds,
    required this.choiceIds,
    required this.correctChoiceId,
    required this.explanation,
    required this.retryPolicy,
    this.affinityEventId,
  });

  factory StoryQuestion.fromJson(Map<String, dynamic> json) {
    return StoryQuestion(
      id: json['id'] as String,
      sceneId: json['sceneId'] as String,
      type: json['type'] as String? ?? 'replyInContext',
      promptLineId: json['promptLineId'] as String? ?? '',
      targetIds: (json['targetIds'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      choiceIds: (json['choiceIds'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      correctChoiceId: json['correctChoiceId'] as String? ?? '',
      explanation: LocalizedText.fromJson(
          Map<String, dynamic>.from(json['explanation'] ?? {})),
      retryPolicy: json['retryPolicy'] as String? ?? 'explain_then_retry',
      affinityEventId: json['affinityEventId'] as String?,
    );
  }
}

class StoryChoice {
  final String id;
  final String questionId;
  final String thai;
  final String czph;
  final String skph;
  final String enph;
  final String cz;
  final String sk;
  final String en;
  final bool isCorrect;
  final List<String> storyFlags;
  final int affinityDelta;

  const StoryChoice({
    required this.id,
    required this.questionId,
    required this.thai,
    required this.czph,
    required this.skph,
    this.enph = '',
    required this.cz,
    required this.sk,
    required this.en,
    required this.isCorrect,
    required this.storyFlags,
    required this.affinityDelta,
  });

  String phoneticForLocale(String locale) =>
      AppTexts.phoneticFor(locale, skph: skph, czph: czph, enph: enph);

  factory StoryChoice.fromJson(Map<String, dynamic> json) {
    return StoryChoice(
      id: json['id'] as String,
      questionId: json['questionId'] as String,
      thai: json['thai'] as String? ?? '',
      czph: json['czph'] as String? ?? '',
      skph: json['skph'] as String? ?? '',
      enph: json['enph'] as String? ?? '',
      cz: json['cz'] as String? ?? '',
      sk: json['sk'] as String? ?? '',
      en: json['en'] as String? ?? '',
      isCorrect: json['isCorrect'] as bool? ?? false,
      storyFlags: (json['storyFlags'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      affinityDelta: (json['affinityDelta'] as num?)?.toInt() ?? 0,
    );
  }
}

class StoryJournalArtifact {
  final String id;
  final int chapterId;
  final String actId;
  final LocalizedText title;
  final LocalizedText description;
  final List<String> thaiContent;
  final List<String> learningTargetIds;
  final String artifactType;

  const StoryJournalArtifact({
    required this.id,
    required this.chapterId,
    required this.actId,
    required this.title,
    required this.description,
    required this.thaiContent,
    required this.learningTargetIds,
    required this.artifactType,
  });

  factory StoryJournalArtifact.fromJson(Map<String, dynamic> json) {
    return StoryJournalArtifact(
      id: json['id'] as String,
      chapterId: (json['chapterId'] as num).toInt(),
      actId: json['actId'] as String,
      title: LocalizedText.fromJson(
          Map<String, dynamic>.from(json['title'] ?? {})),
      description: LocalizedText.fromJson(
          Map<String, dynamic>.from(json['description'] ?? {})),
      thaiContent: (json['thaiContent'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      learningTargetIds: (json['learningTargetIds'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      artifactType: json['artifactType'] as String? ?? 'conversation_card',
    );
  }
}

class StoryCurriculum {
  final int schemaVersion;
  final String contentVersion;
  final String storyId;
  final List<StoryAct> acts;
  final List<StoryNpc> npcs;
  final List<StoryBiome> biomes;
  final List<StoryScene> scenes;
  final List<StoryDialogueLine> dialogueLines;
  final List<StoryQuestion> questions;
  final List<StoryChoice> choices;
  final List<StoryJournalArtifact> journalArtifacts;

  const StoryCurriculum({
    required this.schemaVersion,
    required this.contentVersion,
    required this.storyId,
    required this.acts,
    required this.npcs,
    required this.biomes,
    required this.scenes,
    required this.dialogueLines,
    required this.questions,
    required this.choices,
    required this.journalArtifacts,
  });

  factory StoryCurriculum.fromJson(Map<String, dynamic> json) {
    return StoryCurriculum(
      schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 1,
      contentVersion: json['contentVersion'] as String? ?? '1.0.0',
      storyId: json['storyId'] as String? ?? 'kamziks_thai_odyssey',
      acts: (json['acts'] as List<dynamic>? ?? [])
          .map((e) => StoryAct.fromJson(e as Map<String, dynamic>))
          .toList(),
      npcs: (json['npcs'] as List<dynamic>? ?? [])
          .map((e) => StoryNpc.fromJson(e as Map<String, dynamic>))
          .toList(),
      biomes: (json['biomes'] as List<dynamic>? ?? [])
          .map((e) => StoryBiome.fromJson(e as Map<String, dynamic>))
          .toList(),
      scenes: (json['scenes'] as List<dynamic>? ?? [])
          .map((e) => StoryScene.fromJson(e as Map<String, dynamic>))
          .toList(),
      dialogueLines: (json['dialogueLines'] as List<dynamic>? ?? [])
          .map((e) => StoryDialogueLine.fromJson(e as Map<String, dynamic>))
          .toList(),
      questions: (json['questions'] as List<dynamic>? ?? [])
          .map((e) => StoryQuestion.fromJson(e as Map<String, dynamic>))
          .toList(),
      choices: (json['choices'] as List<dynamic>? ?? [])
          .map((e) => StoryChoice.fromJson(e as Map<String, dynamic>))
          .toList(),
      journalArtifacts: (json['journalArtifacts'] as List<dynamic>? ?? [])
          .map((e) => StoryJournalArtifact.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class SituationalDialogueBundle {
  final StoryScene scene;
  final List<StoryDialogueLine> lines;
  final StoryQuestion? question;
  final List<StoryChoice> choices;
  final int? sourceSentenceId;

  const SituationalDialogueBundle({
    required this.scene,
    required this.lines,
    this.question,
    this.choices = const [],
    this.sourceSentenceId,
  });

  StoryDialogueLine? lookupLine(String id) {
    for (final line in lines) {
      if (line.id == id) return line;
    }
    return null;
  }

  StoryChoice? lookupChoice(String id) {
    for (final choice in choices) {
      if (choice.id == id) return choice;
    }
    return null;
  }
}

