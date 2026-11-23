import '../data/curated_situational_dialogues.dart';
import '../data/database/app_database.dart';
import '../data/models/story_models.dart';
import '../data/repositories/story_content_repository.dart';
import '../utils/language_helper.dart';

class SituationalDialogueBuilder {
  static List<SituationalDialogueBundle> build({
    required int chapterId,
    required String chapterName,
    StoryContentRepository? storyRepo,
    required List<Sentence> sentences,
    required List<Word> words,
  }) {
    return buildForChapter(
      chapterId,
      chapterName,
      storyRepo,
      sentences,
      words,
    );
  }

  static List<SituationalDialogueBundle> buildForChapter(
    int chapterId,
    String chapterName,
    StoryContentRepository? storyRepo,
    List<Sentence> sentences,
    List<Word> words,
  ) {
    final act = storyRepo?.getActForChapter(chapterId);
    final actId = act?.id ?? 'act_01_first_footsteps';
    final locationId = act?.locationId ?? 'bangkok_riverfront';

    final List<StoryNpc> npcs = [];
    if (storyRepo != null && act != null && act.npcIds.isNotEmpty) {
      for (final nid in act.npcIds) {
        final npc = storyRepo.getNpcById(nid);
        if (npc != null) npcs.add(npc);
      }
    }
    if (npcs.isEmpty) {
      npcs.add(_fallbackNpcForChapter(chapterId));
    }

    // Use rich curated multi-turn dialogues when a full chapter is present
    // (real chapters have 10 sentences; tiny synthetic 1-3 sentence test stubs
    // continue exercising the dynamic builder directly on their stub data).
    final curatedScenes = sentences.length >= 4
        ? CuratedSituationalDialogues.forChapter(chapterId)
        : null;
    if (curatedScenes != null && curatedScenes.isNotEmpty) {
      return _buildFromCurated(
        chapterId: chapterId,
        actId: actId,
        locationId: locationId,
        npcs: npcs,
        curatedScenes: curatedScenes,
        sentences: sentences,
      );
    }

    final int sceneCount = sentences.length >= 2 ? 2 : 1;
    final enChapterName = AppTexts.chapterTitle(chapterId, chapterName, 'en');
    final List<SituationalDialogueBundle> bundles = [];

    for (int sceneIdx = 0; sceneIdx < sceneCount; sceneIdx++) {
      final npc = npcs[sceneIdx % npcs.length];
      final isNpcFemale = _isFemaleNpc(npc);
      final sceneId =
          'ch${chapterId.toString().padLeft(2, '0')}_node2_scene${sceneIdx + 1}';

      // Keep primarySentence aligned to sceneIdx % length so SRS attribution
      // always tracks the chapter's sentences cleanly.
      final Sentence? primarySentence = sentences.isNotEmpty
          ? sentences[sceneIdx % sentences.length]
          : null;

      final usedThai = <String>{};

      // Partition sentences between Scene 1 and Scene 2 when possible so
      // both scenes feel distinct and never recycle each other's dialogue.
      final List<Sentence> scenePool = sentences.length >= 4
          ? (sceneIdx == 0
              ? sentences.sublist(0, (sentences.length / 2).ceil())
              : sentences.sublist((sentences.length / 2).ceil()))
          : sentences;

      // Turn 2 (Prompt): pick a genuine question sentence from the pool, or
      // primarySentence formatted as a natural conversational lead-in.
      Sentence? promptSentence = _pickQuestionSentence(scenePool) ??
          (scenePool.isNotEmpty ? scenePool.first : primarySentence);

      // Correct reply target: pick an unused sentence distinct from promptSentence.
      Sentence? answerSentence = _pickDistinctAnswerSentence(
        primaryPool: scenePool,
        fallbackPool: sentences,
        excludedTh: promptSentence?.th,
      );

      // Turn 0 (NPC Opener): pick an unused non-question statement only when
      // enough distinct sentences exist; otherwise open with a natural greeting.
      final Sentence? openerSentence = sentences.length >= 4
          ? _pickDistinctOpenerSentence(
              pool: scenePool,
              excludedThs: {
                if (promptSentence != null) promptSentence.th,
                if (answerSentence != null) answerSentence.th,
              },
            )
          : null;

      final _FormattedSpeech turn0Speech = openerSentence != null
          ? _formatSpeech(
              th: openerSentence.th,
              czph: openerSentence.czph,
              skph: openerSentence.skph,
              cz: openerSentence.cz,
              sk: openerSentence.sk,
              en: openerSentence.en,
              isFemale: isNpcFemale,
            )
          : _npcGreetingOpener(
              chapterName: chapterName,
              enChapterName: enChapterName,
              sceneIdx: sceneIdx,
              isFemale: isNpcFemale,
            );
      usedThai.add(turn0Speech.th);

      // Turn 1 (Kamzík Response): natural conversational acknowledgment that
      // does not copy Turn 0 or reveal the quiz answer.
      final _FormattedSpeech turn1Speech =
          _kamzikBridgeResponse(sceneIdx: sceneIdx, hasCustomOpener: openerSentence != null);
      usedThai.add(turn1Speech.th);

      // Turn 2 (NPC Prompt / Question): ensure it is distinct from Turn 0 & Turn 1.
      if (promptSentence != null && usedThai.contains(promptSentence.th)) {
        promptSentence = sentences.firstWhere(
          (s) => !usedThai.contains(_stripPolite(s.th)),
          orElse: () => promptSentence!,
        );
      }

      final _FormattedSpeech turn2Speech = _buildPromptLine(
        promptSentence: promptSentence,
        primaryWord: words.isNotEmpty ? words[sceneIdx % words.length] : null,
        isFemale: isNpcFemale,
        usedThai: usedThai,
      );
      usedThai.add(turn2Speech.th);

      final List<StoryDialogueLine> lines = [
        StoryDialogueLine(
          id: 'line_${sceneId}_t0',
          sceneId: sceneId,
          turnIndex: 0,
          speakerId: npc.id,
          thai: turn0Speech.th,
          czph: turn0Speech.czph,
          skph: turn0Speech.skph,
          enph: AppTexts.phoneticFor(
            'en',
            skph: turn0Speech.skph,
            czph: turn0Speech.czph,
          ),
          cz: turn0Speech.cz,
          sk: turn0Speech.sk,
          en: turn0Speech.en,
          intent: openerSentence != null ? 'statement' : 'greeting',
          learningTargetIds: openerSentence != null
              ? ['sentence_${openerSentence.id}']
              : const [],
        ),
        StoryDialogueLine(
          id: 'line_${sceneId}_t1',
          sceneId: sceneId,
          turnIndex: 1,
          speakerId: 'kamzik',
          thai: turn1Speech.th,
          czph: turn1Speech.czph,
          skph: turn1Speech.skph,
          enph: AppTexts.phoneticFor(
            'en',
            skph: turn1Speech.skph,
            czph: turn1Speech.czph,
          ),
          cz: turn1Speech.cz,
          sk: turn1Speech.sk,
          en: turn1Speech.en,
          intent: 'response',
          learningTargetIds: const [],
        ),
        StoryDialogueLine(
          id: 'line_${sceneId}_t2',
          sceneId: sceneId,
          turnIndex: 2,
          speakerId: npc.id,
          thai: turn2Speech.th,
          czph: turn2Speech.czph,
          skph: turn2Speech.skph,
          enph: AppTexts.phoneticFor(
            'en',
            skph: turn2Speech.skph,
            czph: turn2Speech.czph,
          ),
          cz: turn2Speech.cz,
          sk: turn2Speech.sk,
          en: turn2Speech.en,
          intent: 'inquiry',
          learningTargetIds: promptSentence != null
              ? ['sentence_${promptSentence.id}']
              : const [],
        ),
      ];

      final questionId = 'q_$sceneId';
      final choices = _buildChoices(
        questionId: questionId,
        sceneIdx: sceneIdx,
        chapterId: chapterId,
        targetSentence: answerSentence,
        targetWord: words.isNotEmpty ? words[sceneIdx % words.length] : null,
        sentences: sentences,
        words: words,
        usedThai: usedThai,
      );

      final correctChoice = choices.firstWhere((c) => c.isCorrect);

      final question = StoryQuestion(
        id: questionId,
        sceneId: sceneId,
        type: 'replyInContext',
        promptLineId: lines.last.id,
        targetIds: [correctChoice.id],
        choiceIds: choices.map((c) => c.id).toList(),
        correctChoiceId: correctChoice.id,
        explanation: LocalizedText(
          sk: AppTexts.situationalExplanation('sk', correctChoice.sk),
          cz: AppTexts.situationalExplanation('cz', correctChoice.cz),
          en: AppTexts.situationalExplanation('en', correctChoice.en),
          th: AppTexts.situationalExplanation('th', correctChoice.thai),
        ),
        retryPolicy: 'explain_then_retry',
      );

      final scene = StoryScene(
        id: sceneId,
        chapterId: chapterId,
        nodeIndex: 2,
        actId: actId,
        locationId: locationId,
        npcIds: [npc.id],
        sceneType: 'situational_dialogue',
        objective: LocalizedText(
          sk: AppTexts.situationalObjective('sk', chapterName),
          cz: AppTexts.situationalObjective('cz', chapterName),
          en: AppTexts.situationalObjective('en', enChapterName),
          th: AppTexts.situationalObjective('th', enChapterName),
        ),
        openingLineIds: lines.map((l) => l.id).toList(),
        questionIds: [question.id],
        completionFlags: ['ch${chapterId}_situational_${sceneIdx + 1}_complete'],
      );

      bundles.add(SituationalDialogueBundle(
        scene: scene,
        lines: lines,
        question: question,
        choices: choices,
        sourceSentenceId: primarySentence?.id,
      ));
    }

    return bundles;
  }

  static List<SituationalDialogueBundle> _buildFromCurated({
    required int chapterId,
    required String actId,
    required String locationId,
    required List<StoryNpc> npcs,
    required List<CuratedDialogueScene> curatedScenes,
    required List<Sentence> sentences,
  }) {
    final List<SituationalDialogueBundle> bundles = [];
    for (int sceneIdx = 0; sceneIdx < curatedScenes.length; sceneIdx++) {
      final curated = curatedScenes[sceneIdx];
      final npc = npcs[sceneIdx % npcs.length];
      final sceneId =
          'ch${chapterId.toString().padLeft(2, '0')}_node2_scene${sceneIdx + 1}';
      final primarySentence = sentences.isNotEmpty
          ? sentences[sceneIdx % sentences.length]
          : null;

      final lines = <StoryDialogueLine>[];
      for (int t = 0; t < curated.turns.length; t++) {
        final turn = curated.turns[t];
        lines.add(StoryDialogueLine(
          id: 'line_${sceneId}_t$t',
          sceneId: sceneId,
          turnIndex: t,
          speakerId: turn.isKamzik ? 'kamzik' : npc.id,
          thai: turn.th,
          czph: turn.czph,
          skph: turn.skph,
          enph: AppTexts.phoneticFor(
            'en',
            skph: turn.skph,
            czph: turn.czph,
          ),
          cz: turn.cz,
          sk: turn.sk,
          en: turn.en,
          intent: turn.intent,
          learningTargetIds: t == 0 && primarySentence != null
              ? ['sentence_${primarySentence.id}']
              : const [],
        ));
      }

      final questionId = 'q_$sceneId';
      final correctChoice = StoryChoice(
        id: '${questionId}_c_correct',
        questionId: questionId,
        thai: curated.correctChoice.th,
        czph: curated.correctChoice.czph,
        skph: curated.correctChoice.skph,
        enph: AppTexts.phoneticFor(
          'en',
          skph: curated.correctChoice.skph,
          czph: curated.correctChoice.czph,
        ),
        cz: curated.correctChoice.cz,
        sk: curated.correctChoice.sk,
        en: curated.correctChoice.en,
        isCorrect: true,
        storyFlags: ['situational_reply_ch${chapterId}_scene${sceneIdx + 1}'],
        affinityDelta: 1,
      );

      final distractors = <StoryChoice>[];
      for (int i = 0; i < curated.distractors.length; i++) {
        final d = curated.distractors[i];
        distractors.add(StoryChoice(
          id: '${questionId}_c_dist${i + 1}',
          questionId: questionId,
          thai: d.th,
          czph: d.czph,
          skph: d.skph,
          enph: AppTexts.phoneticFor(
            'en',
            skph: d.skph,
            czph: d.czph,
          ),
          cz: d.cz,
          sk: d.sk,
          en: d.en,
          isCorrect: false,
          storyFlags: const [],
          affinityDelta: 0,
        ));
      }

      final choices = _placeChoicesDeterministically(
        correctChoice: correctChoice,
        distractors: distractors,
        slotIndex: (chapterId + sceneIdx) % 3,
      );

      final question = StoryQuestion(
        id: questionId,
        sceneId: sceneId,
        type: 'replyInContext',
        promptLineId: lines.last.id,
        targetIds: [correctChoice.id],
        choiceIds: choices.map((c) => c.id).toList(),
        correctChoiceId: correctChoice.id,
        explanation: LocalizedText(
          sk: AppTexts.situationalExplanation('sk', correctChoice.sk),
          cz: AppTexts.situationalExplanation('cz', correctChoice.cz),
          en: AppTexts.situationalExplanation('en', correctChoice.en),
          th: AppTexts.situationalExplanation('th', correctChoice.thai),
        ),
        retryPolicy: 'explain_then_retry',
      );

      final scene = StoryScene(
        id: sceneId,
        chapterId: chapterId,
        nodeIndex: 2,
        actId: actId,
        locationId: locationId,
        npcIds: [npc.id],
        sceneType: 'situational_dialogue',
        objective: curated.objective,
        openingLineIds: lines.map((l) => l.id).toList(),
        questionIds: [question.id],
        completionFlags: ['ch${chapterId}_situational_${sceneIdx + 1}_complete'],
      );

      bundles.add(SituationalDialogueBundle(
        scene: scene,
        lines: lines,
        question: question,
        choices: choices,
        sourceSentenceId: primarySentence?.id,
      ));
    }
    return bundles;
  }

  static bool _isQuestionSentence(Sentence s) {
    final th = s.th;
    const markers = [
      'ไหม',
      'อะไร',
      'ที่ไหน',
      'ไหน',
      'เท่าไหร่',
      'เท่าไร',
      'กี่',
      'อย่างไร',
      'ยังไง',
      'ทำไม',
      'ใคร',
      'หรือเปล่า',
    ];
    if (markers.any((m) => th.contains(m))) return true;
    return s.en.trimRight().endsWith('?') ||
        s.cz.trimRight().endsWith('?') ||
        s.sk.trimRight().endsWith('?');
  }

  static Sentence? _pickQuestionSentence(List<Sentence> pool) {
    for (final s in pool) {
      if (_isQuestionSentence(s)) return s;
    }
    return null;
  }

  static Sentence? _pickDistinctAnswerSentence({
    required List<Sentence> primaryPool,
    required List<Sentence> fallbackPool,
    String? excludedTh,
  }) {
    final normEx = excludedTh != null ? _stripPolite(excludedTh) : '';
    for (final s in primaryPool) {
      if (_stripPolite(s.th) != normEx && !_isQuestionSentence(s)) {
        return s;
      }
    }
    for (final s in fallbackPool) {
      if (_stripPolite(s.th) != normEx && !_isQuestionSentence(s)) {
        return s;
      }
    }
    for (final s in fallbackPool) {
      if (_stripPolite(s.th) != normEx) {
        return s;
      }
    }
    return null;
  }

  static Sentence? _pickDistinctOpenerSentence({
    required List<Sentence> pool,
    required Set<String> excludedThs,
  }) {
    final normExcluded = excludedThs.map(_stripPolite).toSet();
    for (final s in pool) {
      if (!normExcluded.contains(_stripPolite(s.th)) &&
          !_isQuestionSentence(s)) {
        return s;
      }
    }
    for (final s in pool) {
      if (!normExcluded.contains(_stripPolite(s.th))) {
        return s;
      }
    }
    return null;
  }

  static String _stripPolite(String thai) {
    var t = thai.trim();
    for (final suffix in ['ครับ', 'ค่ะ', 'คะ']) {
      if (t.endsWith(suffix)) {
        t = t.substring(0, t.length - suffix.length).trim();
      }
    }
    return t;
  }

  static _FormattedSpeech _npcGreetingOpener({
    required String chapterName,
    required String enChapterName,
    required int sceneIdx,
    required bool isFemale,
  }) {
    final suffixTh = isFemale ? 'ค่ะ' : 'ครับ';
    final suffixPh = isFemale ? 'khâ' : 'khráp';
    if (sceneIdx % 2 == 0) {
      return _FormattedSpeech(
        th: 'สวัสดี$suffixTh วันนี้มาฝึกบทสนทนาเรื่องนี้ด้วยกันนะ$suffixTh',
        czph: 'sà-wàt-dii $suffixPh, wan-níi maa fùek bòt-sǒn-thá-naa nîi dûai-kan ná $suffixPh',
        skph: 'sa-wat-díí $suffixPh, wan-níí máa fük bot-son-tha-náa níí duaj-kan na $suffixPh',
        cz: 'Dobrý den! Dnes si spolu procvičíme rozhovor k tématu "$chapterName".',
        sk: 'Dobrý deň! Dnes si spolu precvičíme rozhovor k téme "$chapterName".',
        en: 'Hello! Today let us practice a conversation about "$enChapterName".',
      );
    }
    return _FormattedSpeech(
      th: 'คุยกันต่อเลยนะ$suffixTh ลองฟังประโยคนี้ดูนะ$suffixTh',
      czph: 'khui kan tòo loei ná $suffixPh, loong fang prà-yòok níi duu ná $suffixPh',
      skph: 'khuj kan tó löj na $suffixPh, lóng fang pra-jók níí duu na $suffixPh',
      cz: 'Pokračujme v rozhovoru! Poslechněte si tuto situaci ($chapterName).',
      sk: 'Pokračujme v rozhovore! Vypočujte si túto situáciu ($chapterName).',
      en: 'Let us continue chatting about "$enChapterName" in another situation.',
    );
  }

  static _FormattedSpeech _kamzikBridgeResponse({
    required int sceneIdx,
    required bool hasCustomOpener,
  }) {
    if (!hasCustomOpener) {
      return const _FormattedSpeech(
        th: 'สวัสดีครับ ยินดีเลยครับ ผมพร้อมแล้วครับ',
        czph: 'sà-wàt-dii khráp, jin-dii loei khráp, phǒm phróom láew khráp',
        skph: 'sa-wat-díí khráp, jin-díí löj khráp, phom phróm léu khráp',
        cz: 'Dobrý den, moc rád! Už jsem připraven.',
        sk: 'Dobrý deň, veľmi rád! Už som pripravený.',
        en: 'Hello, gladly! I am ready.',
      );
    }
    if (sceneIdx % 2 == 0) {
      return const _FormattedSpeech(
        th: 'จริงเหรอครับ น่าสนใจมากเลยครับ',
        czph: 'jing rǒe khráp, nâa sǒn-jai mâak loei khráp',
        skph: 'džing rö khráp, náa son-džaj mák löj khráp',
        cz: 'Opravdu? To zní moc zajímavě!',
        sk: 'Naozaj? To znie veľmi zaujímavo!',
        en: 'Really? That sounds very interesting!',
      );
    }
    return const _FormattedSpeech(
      th: 'เข้าใจแล้วครับ ดีมากเลยครับ',
      czph: 'khâo-jai láew khráp, dii mâak loei khráp',
      skph: 'khao-džaj léu khráp, díí mák löj khráp',
      cz: 'Rozumím, to je moc fajn.',
      sk: 'Rozumiem, to je veľmi fajn.',
      en: 'I see, that is great.',
    );
  }

  static bool _isFemaleNpc(StoryNpc npc) {
    final vp = npc.voiceProfile.toLowerCase();
    if (vp.contains('female')) return true;
    if (vp.contains('male')) return false;
    switch (npc.id.toLowerCase()) {
      case 'mali':
      case 'dao':
      case 'kanya':
        return true;
      case 'niran':
      case 'preecha':
      case 'boonmee':
      case 'lek':
        return false;
      default:
        return true;
    }
  }

  static StoryNpc _fallbackNpcForChapter(int chapterId) {
    if (chapterId >= 11 && chapterId <= 20) {
      return const StoryNpc(
        id: 'niran',
        nameTh: 'นิรันดร์',
        romanizedName: 'Niran',
        displayName: LocalizedText(
          cz: 'Niran',
          sk: 'Niran',
          en: 'Niran',
          th: 'นิรันดร์',
        ),
        role: 'community_language_teacher',
        voiceProfile: 'male_conventional_polite',
        defaultRegister: 'calm_standard',
        personalityTags: ['precise', 'encouraging', 'scholarly'],
        associatedChapterIds: [11, 12, 13, 14, 15, 16, 17, 18, 19, 20],
        affinityEnabled: true,
      );
    }
    return const StoryNpc(
      id: 'mali',
      nameTh: 'มะลิ',
      romanizedName: 'Mali',
      displayName: LocalizedText(
        cz: 'Mali',
        sk: 'Mali',
        en: 'Mali',
        th: 'มะลิ',
      ),
      role: 'homestay_host_and_local_guide',
      voiceProfile: 'female_conventional_polite',
      defaultRegister: 'friendly_polite',
      personalityTags: ['patient', 'observant', 'warm'],
      associatedChapterIds: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10],
      affinityEnabled: true,
    );
  }

  static _FormattedSpeech _buildPromptLine({
    Sentence? promptSentence,
    Word? primaryWord,
    required bool isFemale,
    required Set<String> usedThai,
  }) {
    if (promptSentence != null && promptSentence.th.isNotEmpty) {
      final base = _formatSpeech(
        th: promptSentence.th,
        czph: promptSentence.czph,
        skph: promptSentence.skph,
        cz: promptSentence.cz,
        sk: promptSentence.sk,
        en: promptSentence.en,
        isFemale: isFemale,
      );
      if (!usedThai.contains(base.th)) {
        if (!_isQuestionSentence(promptSentence)) {
          final followTh = isFemale ? 'แล้วคุณล่ะคะ' : 'แล้วคุณล่ะครับ';
          final followPh = isFemale ? 'láew khun lâ khá' : 'láew khun lâ khráp';
          return _FormattedSpeech(
            th: '${base.th} $followTh',
            czph: base.czph.isNotEmpty ? '${base.czph}, $followPh' : followPh,
            skph: base.skph.isNotEmpty ? '${base.skph}, $followPh' : followPh,
            cz: '${base.cz} A co vy?',
            sk: '${base.sk} A čo vy?',
            en: '${base.en} And what about you?',
          );
        }
        return base;
      }
    }
    if (primaryWord != null && primaryWord.th.isNotEmpty) {
      final suffix = isFemale ? 'คะ' : 'ครับ';
      final suffixPh = isFemale ? 'khá' : 'khráp';
      return _FormattedSpeech(
        th: 'คำว่า "${primaryWord.th}" หมายถึงอะไร$suffix',
        czph: 'kham wâa ${primaryWord.czph} mǎai-thǔeng à-rai $suffixPh',
        skph: 'kham wáa ${primaryWord.skph} máj-thüng a-raj $suffixPh',
        cz: 'Co znamená "${primaryWord.cz}"?',
        sk: 'Čo znamená "${primaryWord.sk}"?',
        en: 'What does "${primaryWord.en}" mean?',
      );
    }
    return _formatSpeech(
      th: 'สบายดีไหม',
      czph: 'sà-baai-dii mǎi',
      skph: 'sa-báj-díí maj',
      cz: 'Jak se máte?',
      sk: 'Ako sa máte?',
      en: 'How are you?',
      isFemale: isFemale,
    );
  }

  static List<StoryChoice> _buildChoices({
    required String questionId,
    required int sceneIdx,
    required int chapterId,
    Sentence? targetSentence,
    Word? targetWord,
    required List<Sentence> sentences,
    required List<Word> words,
    required Set<String> usedThai,
  }) {
    late final _FormattedSpeech target;
    if (targetSentence != null &&
        !usedThai.contains(_formatSpeech(
          th: targetSentence.th,
          czph: targetSentence.czph,
          skph: targetSentence.skph,
          cz: targetSentence.cz,
          sk: targetSentence.sk,
          en: targetSentence.en,
          isFemale: false,
        ).th)) {
      target = _formatSpeech(
        th: targetSentence.th,
        czph: targetSentence.czph,
        skph: targetSentence.skph,
        cz: targetSentence.cz,
        sk: targetSentence.sk,
        en: targetSentence.en,
        isFemale: false,
      );
    } else if (targetWord != null &&
        !usedThai.contains(_formatSpeech(
          th: targetWord.th,
          czph: targetWord.czph,
          skph: targetWord.skph,
          cz: targetWord.cz,
          sk: targetWord.sk,
          en: targetWord.en,
          isFemale: false,
        ).th)) {
      target = _formatSpeech(
        th: targetWord.th,
        czph: targetWord.czph,
        skph: targetWord.skph,
        cz: targetWord.cz,
        sk: targetWord.sk,
        en: targetWord.en,
        isFemale: false,
      );
    } else {
      target = const _FormattedSpeech(
        th: 'ครับ ผมเข้าใจดีเลยครับ',
        czph: 'khráp, phǒm khâo-jai dii loei khráp',
        skph: 'khráp, phom khao-džaj díí löj khráp',
        cz: 'Ano, rozumím tomu velmi dobře.',
        sk: 'Áno, rozumiem tomu veľmi dobre.',
        en: 'Yes, I understand very well.',
      );
    }

    final excludedNorms = {
      ...usedThai.map(_stripPolite),
      _stripPolite(target.th),
    };

    final correctChoice = StoryChoice(
      id: '${questionId}_c_correct',
      questionId: questionId,
      thai: target.th,
      czph: target.czph,
      skph: target.skph,
      enph: AppTexts.phoneticFor(
        'en',
        skph: target.skph,
        czph: target.czph,
      ),
      cz: target.cz,
      sk: target.sk,
      en: target.en,
      isCorrect: true,
      storyFlags: ['situational_reply_ch${chapterId}_scene${sceneIdx + 1}'],
      affinityDelta: 1,
    );

    final distractorCandidates = <_FormattedSpeech>[];

    const standardFallbacks = [
      _FormattedSpeech(
        th: 'ลาก่อนครับ พบกันวันจันทร์หน้าครับ',
        czph: 'laa-kòon khráp, phóp-kan wan jan nâa khráp',
        skph: 'láa-kón khráp, phop-kan wan džan náa khráp',
        cz: 'Na shledanou, uvidíme se příští pondělí.',
        sk: 'Dovidenia, uvidíme sa budúci pondelok.',
        en: 'Goodbye, see you next Monday.',
      ),
      _FormattedSpeech(
        th: 'ขอโทษครับ วันนี้ฝนตกหนักมากครับ',
        czph: 'khǒo-thôot khráp, wan-níi fǒn tòk nàk mâak khráp',
        skph: 'khó-tót khráp, wan-níí fon tok nak mák khráp',
        cz: 'Promiňte, dnes silně prší.',
        sk: 'Prepáčte, dnes silno prší.',
        en: 'Excuse me, it is raining heavily today.',
      ),
      _FormattedSpeech(
        th: 'ขอกาแฟร้อนหนึ่งแก้วครับ',
        czph: 'khǒo kaa-fae róon nùeng kâew khráp',
        skph: 'khó káa-fé rón nüng keo khráp',
        cz: 'Prosím si jednu horkou kávu.',
        sk: 'Prosím si jednu horúcu kávu.',
        en: 'One hot coffee, please.',
      ),
      _FormattedSpeech(
        th: 'ไม่เป็นไรครับ ขอบคุณมากครับ',
        czph: 'mâi pen rai khráp, khòop-khun mâak khráp',
        skph: 'maj pen raj khráp, khóp-khun mák khráp',
        cz: 'To je v pořádku, děkuji.',
        sk: 'To je v poriadku, ďakujem.',
        en: 'No problem, thank you very much.',
      ),
    ];

    for (final fb in standardFallbacks) {
      if (!excludedNorms.contains(_stripPolite(fb.th))) {
        distractorCandidates.add(fb);
      }
    }

    for (final s in sentences) {
      final norm = _stripPolite(s.th);
      if (!excludedNorms.contains(norm) &&
          !distractorCandidates.any((d) => _stripPolite(d.th) == norm)) {
        distractorCandidates.add(_formatSpeech(
          th: s.th,
          czph: s.czph,
          skph: s.skph,
          cz: s.cz,
          sk: s.sk,
          en: s.en,
          isFemale: false,
        ));
      }
    }

    for (final w in words) {
      final norm = _stripPolite(w.th);
      if (!excludedNorms.contains(norm) &&
          !distractorCandidates.any((d) => _stripPolite(d.th) == norm)) {
        distractorCandidates.add(_formatSpeech(
          th: w.th,
          czph: w.czph,
          skph: w.skph,
          cz: w.cz,
          sk: w.sk,
          en: w.en,
          isFemale: false,
        ));
      }
    }

    final dist1 = distractorCandidates.isNotEmpty
        ? distractorCandidates[0]
        : standardFallbacks[0];
    final dist2 = distractorCandidates.length > 1
        ? distractorCandidates[1]
        : standardFallbacks[1];

    final distractors = [
      StoryChoice(
        id: '${questionId}_c_dist1',
        questionId: questionId,
        thai: dist1.th,
        czph: dist1.czph,
        skph: dist1.skph,
        enph: AppTexts.phoneticFor(
          'en',
          skph: dist1.skph,
          czph: dist1.czph,
        ),
        cz: dist1.cz,
        sk: dist1.sk,
        en: dist1.en,
        isCorrect: false,
        storyFlags: const [],
        affinityDelta: 0,
      ),
      StoryChoice(
        id: '${questionId}_c_dist2',
        questionId: questionId,
        thai: dist2.th,
        czph: dist2.czph,
        skph: dist2.skph,
        enph: AppTexts.phoneticFor(
          'en',
          skph: dist2.skph,
          czph: dist2.czph,
        ),
        cz: dist2.cz,
        sk: dist2.sk,
        en: dist2.en,
        isCorrect: false,
        storyFlags: const [],
        affinityDelta: 0,
      ),
    ];

    final slotIndex = sentences.length < 2 ? 0 : (chapterId + sceneIdx) % 3;
    return _placeChoicesDeterministically(
      correctChoice: correctChoice,
      distractors: distractors,
      slotIndex: slotIndex,
    );
  }

  static List<StoryChoice> _placeChoicesDeterministically({
    required StoryChoice correctChoice,
    required List<StoryChoice> distractors,
    required int slotIndex,
  }) {
    if (distractors.length < 2) {
      return [correctChoice, ...distractors];
    }
    switch (slotIndex % 3) {
      case 0:
        return [correctChoice, distractors[0], distractors[1]];
      case 1:
        return [distractors[0], correctChoice, distractors[1]];
      default:
        return [distractors[0], distractors[1], correctChoice];
    }
  }

  static _FormattedSpeech _formatSpeech({
    required String th,
    required String czph,
    required String skph,
    required String cz,
    required String sk,
    required String en,
    required bool isFemale,
  }) {
    var thai = th.trim();
    var czp = czph.trim();
    var skp = skph.trim();

    if (isFemale) {
      if (thai.endsWith('ครับ')) {
        thai = '${thai.substring(0, thai.length - 4).trim()}ค่ะ';
        czp = _replaceEnding(czp, ['khráp', 'khrap', 'kráp', 'krap'], 'khâ');
        skp = _replaceEnding(skp, ['khráp', 'khrap', 'kráp', 'krap'], 'khá');
      } else if (!thai.endsWith('ค่ะ') && !thai.endsWith('คะ')) {
        thai = '$thai ค่ะ';
        czp = czp.isNotEmpty ? '$czp khâ' : '';
        skp = skp.isNotEmpty ? '$skp khá' : '';
      }
    } else {
      if (thai.endsWith('ค่ะ')) {
        thai = '${thai.substring(0, thai.length - 3).trim()}ครับ';
        czp = _replaceEnding(czp, ['khâ', 'khá', 'kha'], 'khráp');
        skp = _replaceEnding(skp, ['khâ', 'khá', 'kha'], 'khráp');
      } else if (thai.endsWith('คะ')) {
        thai = '${thai.substring(0, thai.length - 2).trim()}ครับ';
        czp = _replaceEnding(czp, ['khâ', 'khá', 'kha'], 'khráp');
        skp = _replaceEnding(skp, ['khâ', 'khá', 'kha'], 'khráp');
      } else if (!thai.endsWith('ครับ')) {
        thai = '$thai ครับ';
        czp = czp.isNotEmpty ? '$czp khráp' : '';
        skp = skp.isNotEmpty ? '$skp khráp' : '';
      }
    }

    return _FormattedSpeech(
      th: thai,
      czph: czp,
      skph: skp,
      cz: cz,
      sk: sk,
      en: en,
    );
  }

  static String _replaceEnding(
      String input, List<String> targets, String replacement) {
    if (input.isEmpty) return '';
    for (final t in targets) {
      if (input.toLowerCase().endsWith(t.toLowerCase())) {
        final prefix =
            input.substring(0, input.length - t.length).trimRight();
        return prefix.isNotEmpty ? '$prefix $replacement' : replacement;
      }
    }
    return input;
  }
}

class _FormattedSpeech {
  final String th;
  final String czph;
  final String skph;
  final String cz;
  final String sk;
  final String en;

  const _FormattedSpeech({
    required this.th,
    required this.czph,
    required this.skph,
    required this.cz,
    required this.sk,
    required this.en,
  });
}
