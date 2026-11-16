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

    final int sceneCount = sentences.length >= 2 ? 2 : 1;
    final List<SituationalDialogueBundle> bundles = [];

    for (int sceneIdx = 0; sceneIdx < sceneCount; sceneIdx++) {
      final npc = npcs[sceneIdx % npcs.length];
      final isNpcFemale = _isFemaleNpc(npc);
      final sceneId =
          'ch${chapterId.toString().padLeft(2, '0')}_node2_scene${sceneIdx + 1}';

      Sentence? primarySentence;
      Sentence? secondarySentence;
      if (sentences.isNotEmpty) {
        primarySentence = sentences[sceneIdx % sentences.length];
        if (sentences.length > 1) {
          secondarySentence = sentences[(sceneIdx + 1) % sentences.length];
        }
      }

      final Word? primaryWord =
          words.isNotEmpty ? words[sceneIdx % words.length] : null;

      final List<StoryDialogueLine> lines = [];

      // Line 0: NPC speaks (female -> ค่ะ, male -> ครับ)
      final npcGreeting = _formatSpeech(
        th: primarySentence?.th ?? primaryWord?.th ?? 'สวัสดี',
        czph: primarySentence?.czph ?? primaryWord?.czph ?? 'sawàtdii',
        skph: primarySentence?.skph ?? primaryWord?.skph ?? 'sawàtdii',
        cz: primarySentence?.cz ?? primaryWord?.cz ?? 'Ahoj / Dobrý den',
        sk: primarySentence?.sk ?? primaryWord?.sk ?? 'Ahoj / Dobrý deň',
        en: primarySentence?.en ?? primaryWord?.en ?? 'Hello',
        isFemale: isNpcFemale,
      );

      lines.add(StoryDialogueLine(
        id: 'line_${sceneId}_t0',
        sceneId: sceneId,
        turnIndex: 0,
        speakerId: npc.id,
        thai: npcGreeting.th,
        czph: npcGreeting.czph,
        skph: npcGreeting.skph,
        cz: npcGreeting.cz,
        sk: npcGreeting.sk,
        en: npcGreeting.en,
        intent: 'greeting',
        learningTargetIds: primarySentence != null
            ? ['sentence_${primarySentence.id}']
            : (primaryWord != null ? ['word_${primaryWord.id}'] : const []),
      ));

      // Line 1: Kamzík speaks (male -> ครับ)
      final kamzikReply = _formatSpeech(
        th: secondarySentence?.th ??
            (words.length > 1 ? words[1].th : 'ยินดีที่ได้รู้จัก'),
        czph: secondarySentence?.czph ??
            (words.length > 1 ? words[1].czph : 'yindii thîi dâi rúu-jàk'),
        skph: secondarySentence?.skph ??
            (words.length > 1 ? words[1].skph : 'yindii thîi dâj rúu-džak'),
        cz: secondarySentence?.cz ??
            (words.length > 1 ? words[1].cz : 'Rád tě poznávám'),
        sk: secondarySentence?.sk ??
            (words.length > 1 ? words[1].sk : 'Rád ťa spoznávam'),
        en: secondarySentence?.en ??
            (words.length > 1 ? words[1].en : 'Nice to meet you'),
        isFemale: false,
      );

      lines.add(StoryDialogueLine(
        id: 'line_${sceneId}_t1',
        sceneId: sceneId,
        turnIndex: 1,
        speakerId: 'kamzik',
        thai: kamzikReply.th,
        czph: kamzikReply.czph,
        skph: kamzikReply.skph,
        cz: kamzikReply.cz,
        sk: kamzikReply.sk,
        en: kamzikReply.en,
        intent: 'response',
        learningTargetIds: secondarySentence != null
            ? ['sentence_${secondarySentence.id}']
            : const [],
      ));

      // Line 2: NPC contextual question / prompt
      final promptText = _buildPromptLine(
        primarySentence: primarySentence,
        primaryWord: primaryWord,
        isFemale: isNpcFemale,
      );

      lines.add(StoryDialogueLine(
        id: 'line_${sceneId}_t2',
        sceneId: sceneId,
        turnIndex: 2,
        speakerId: npc.id,
        thai: promptText.th,
        czph: promptText.czph,
        skph: promptText.skph,
        cz: promptText.cz,
        sk: promptText.sk,
        en: promptText.en,
        intent: 'inquiry',
        learningTargetIds: primarySentence != null
            ? ['sentence_${primarySentence.id}']
            : const [],
      ));

      // 3 choices for Kamzík (male -> ครับ)
      final questionId = 'q_$sceneId';
      final choices = _buildChoices(
        questionId: questionId,
        sceneIdx: sceneIdx,
        chapterId: chapterId,
        targetSentence: secondarySentence ?? primarySentence,
        targetWord: primaryWord,
        sentences: sentences,
        words: words,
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
          en: AppTexts.situationalObjective('en', chapterName),
          th: AppTexts.situationalObjective('th', chapterName),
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
    Sentence? primarySentence,
    Word? primaryWord,
    required bool isFemale,
  }) {
    if (primarySentence != null && primarySentence.th.isNotEmpty) {
      return _formatSpeech(
        th: primarySentence.th,
        czph: primarySentence.czph,
        skph: primarySentence.skph,
        cz: primarySentence.cz,
        sk: primarySentence.sk,
        en: primarySentence.en,
        isFemale: isFemale,
      );
    }
    if (primaryWord != null && primaryWord.th.isNotEmpty) {
      return _formatSpeech(
        th: primaryWord.th,
        czph: primaryWord.czph,
        skph: primaryWord.skph,
        cz: primaryWord.cz,
        sk: primaryWord.sk,
        en: primaryWord.en,
        isFemale: isFemale,
      );
    }
    return _formatSpeech(
      th: 'สบายดีไหม',
      czph: 'sà-baai-dii mǎi',
      skph: 'sa-báj-díí maj',
      cz: 'Jak se máš?',
      sk: 'Ako sa máš?',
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
  }) {
    final target = _formatSpeech(
      th: targetSentence?.th ?? targetWord?.th ?? 'สบายดี',
      czph: targetSentence?.czph ?? targetWord?.czph ?? 'sà-baai-dii',
      skph: targetSentence?.skph ?? targetWord?.skph ?? 'sa-báj-díí',
      cz: targetSentence?.cz ?? targetWord?.cz ?? 'Mám se dobře',
      sk: targetSentence?.sk ?? targetWord?.sk ?? 'Mám sa dobre',
      en: targetSentence?.en ?? targetWord?.en ?? 'I am fine',
      isFemale: false, // Kamzík is male -> ครับ
    );

    final correctChoice = StoryChoice(
      id: '${questionId}_c_correct',
      questionId: questionId,
      thai: target.th,
      czph: target.czph,
      skph: target.skph,
      cz: target.cz,
      sk: target.sk,
      en: target.en,
      isCorrect: true,
      storyFlags: ['situational_reply_ch${chapterId}_scene${sceneIdx + 1}'],
      affinityDelta: 1,
    );

    final distractorCandidates = <_FormattedSpeech>[];

    // Try sentences
    for (final s in sentences) {
      if (s.th != targetSentence?.th) {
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

    // Try words
    for (final w in words) {
      if (w.th != targetWord?.th &&
          !distractorCandidates.any((d) => d.th.contains(w.th))) {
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

    // Standard conversational fallbacks
    final standardFallbacks = [
      const _FormattedSpeech(
        th: 'ไม่เป็นไรครับ',
        czph: 'mâi pen rai khráp',
        skph: 'mâj pen raj khráp',
        cz: 'To je v pořádku',
        sk: 'To je v poriadku',
        en: 'No problem',
      ),
      const _FormattedSpeech(
        th: 'ขอบคุณครับ',
        czph: 'khòop-khun khráp',
        skph: 'khóp-khun khráp',
        cz: 'Děkuji',
        sk: 'Ďakujem',
        en: 'Thank you',
      ),
      const _FormattedSpeech(
        th: 'ขอโทษครับ',
        czph: 'khɔ̌ɔ-thôot khráp',
        skph: 'khó-tót khráp',
        cz: 'Promiňte',
        sk: 'Prepáčte',
        en: 'Excuse me',
      ),
      const _FormattedSpeech(
        th: 'ลาก่อนครับ',
        czph: 'laa-kɔ̀ɔn khráp',
        skph: 'laa-kón khráp',
        cz: 'Na shledanou',
        sk: 'Dovidenia',
        en: 'Goodbye',
      ),
    ];

    for (final fb in standardFallbacks) {
      if (fb.th != target.th && !distractorCandidates.any((d) => d.th == fb.th)) {
        distractorCandidates.add(fb);
      }
    }

    final dist1 = distractorCandidates.isNotEmpty
        ? distractorCandidates[0]
        : standardFallbacks[0];
    final dist2 = distractorCandidates.length > 1
        ? distractorCandidates[1]
        : standardFallbacks[1];

    final choiceDist1 = StoryChoice(
      id: '${questionId}_c_dist1',
      questionId: questionId,
      thai: dist1.th,
      czph: dist1.czph,
      skph: dist1.skph,
      cz: dist1.cz,
      sk: dist1.sk,
      en: dist1.en,
      isCorrect: false,
      storyFlags: const [],
      affinityDelta: 0,
    );

    final choiceDist2 = StoryChoice(
      id: '${questionId}_c_dist2',
      questionId: questionId,
      thai: dist2.th,
      czph: dist2.czph,
      skph: dist2.skph,
      cz: dist2.cz,
      sk: dist2.sk,
      en: dist2.en,
      isCorrect: false,
      storyFlags: const [],
      affinityDelta: 0,
    );

    if (sceneIdx % 2 == 0) {
      return [correctChoice, choiceDist1, choiceDist2];
    } else {
      return [choiceDist1, correctChoice, choiceDist2];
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
        czp = _replaceEnding(czp, ['khráp', 'khrap', 'kráp', 'krap'], 'kha');
        skp = _replaceEnding(skp, ['khráp', 'khrap', 'kráp', 'krap'], 'kha');
      } else if (!thai.endsWith('ค่ะ') && !thai.endsWith('คะ')) {
        thai = '$thai ค่ะ';
        czp = czp.isNotEmpty ? '$czp kha' : '';
        skp = skp.isNotEmpty ? '$skp kha' : '';
      }
    } else {
      if (thai.endsWith('ค่ะ')) {
        thai = '${thai.substring(0, thai.length - 3).trim()}ครับ';
        czp = _replaceEnding(czp, ['khá', 'kha'], 'khráp');
        skp = _replaceEnding(skp, ['khá', 'kha'], 'khráp');
      } else if (thai.endsWith('คะ')) {
        thai = '${thai.substring(0, thai.length - 2).trim()}ครับ';
        czp = _replaceEnding(czp, ['khá', 'kha'], 'khráp');
        skp = _replaceEnding(skp, ['khá', 'kha'], 'khráp');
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
