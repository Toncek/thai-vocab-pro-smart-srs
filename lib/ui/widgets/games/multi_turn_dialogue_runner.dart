import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thajcina/data/models/story_models.dart';
import 'package:thajcina/data/repositories/story_content_repository.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/story_service.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/widgets/kamzik_mascot_widget.dart';
import 'package:thajcina/utils/language_helper.dart';

class MultiTurnDialogueRunner extends ConsumerStatefulWidget {
  final StoryScene scene;
  final int chapterId;
  final int nodeIndex;
  final Function(bool) onAnswer;
  final SituationalDialogueBundle? inlineBundle;

  const MultiTurnDialogueRunner({
    super.key,
    required this.scene,
    required this.chapterId,
    required this.nodeIndex,
    required this.onAnswer,
    this.inlineBundle,
  });

  @override
  ConsumerState<MultiTurnDialogueRunner> createState() =>
      _MultiTurnDialogueRunnerState();
}

class _MultiTurnDialogueRunnerState
    extends ConsumerState<MultiTurnDialogueRunner> {
  int _currentStepIndex = 0; // 0..lines.length-1, then question
  bool _showingQuestion = false;
  StoryChoice? _selectedChoice;
  bool? _isChoiceCorrect;
  String? _lastPlayedLineId;
  bool _showTranslation = true;
  late final TtsService _tts;

  @override
  void initState() {
    super.initState();
    _tts = ref.read(ttsServiceProvider);
    _initTurnState();
  }

  void _initTurnState() {
    if (widget.inlineBundle != null) return;
    final service = ref.read(storyServiceProvider);
    service.getStoryProgress(widget.chapterId, widget.nodeIndex).then((prog) {
      if (!mounted) return;
      if (prog != null && prog.dialogueTurnIndex > 0) {
        final lineCount = widget.scene.openingLineIds.length;
        if (prog.dialogueTurnIndex < lineCount) {
          setState(() {
            _currentStepIndex = prog.dialogueTurnIndex;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  void _playLineAudio(StoryDialogueLine line, {double rate = 1.0}) {
    if (line.thai.isNotEmpty) {
      _tts.stop();
      _tts.speak(line.thai, rate: rate);
      _lastPlayedLineId = line.id;
    }
  }

  void _advanceTurn() {
    final lineCount = widget.scene.openingLineIds.length;
    if (_currentStepIndex + 1 < lineCount) {
      setState(() {
        _currentStepIndex++;
      });
      ref.read(storyServiceProvider).advanceDialogueTurn(
            widget.chapterId,
            widget.nodeIndex,
            _currentStepIndex,
          );
    } else {
      setState(() {
        _showingQuestion = true;
      });
    }
  }

  void _onChoiceSelected(StoryChoice choice, StoryQuestion question) async {
    setState(() {
      _selectedChoice = choice;
      _isChoiceCorrect = choice.isCorrect;
    });

    final String? explicitNpcId = widget.scene.npcIds.isNotEmpty
        ? widget.scene.npcIds.first
        : widget.inlineBundle?.lines
            .where((l) => l.speakerId != 'kamzik')
            .map((l) => l.speakerId)
            .firstOrNull;

    final service = ref.read(storyServiceProvider);
    await service.resolveChoice(
      chapterId: widget.chapterId,
      nodeIndex: widget.nodeIndex,
      choiceId: choice.id,
      explicitChoice: choice,
      explicitNpcId: explicitNpcId,
    );
  }

  StoryDialogueLine? _getDialogueLine(String id, StoryContentRepository repo) {
    return widget.inlineBundle?.lookupLine(id) ?? repo.getDialogueLineById(id);
  }

  StoryChoice? _getChoice(String id, StoryContentRepository repo) {
    return widget.inlineBundle?.lookupChoice(id) ?? repo.getChoiceById(id);
  }

  StoryQuestion? _getQuestion(StoryContentRepository repo) {
    if (widget.inlineBundle?.question != null) {
      return widget.inlineBundle!.question;
    }
    final questionId = widget.scene.questionIds.isNotEmpty
        ? widget.scene.questionIds.first
        : null;
    return questionId != null ? repo.getQuestionById(questionId) : null;
  }

  List<StoryChoice> _getChoices(
      StoryQuestion question, StoryContentRepository repo) {
    if (widget.inlineBundle != null && widget.inlineBundle!.choices.isNotEmpty) {
      return widget.inlineBundle!.choices;
    }
    return question.choiceIds
        .map((id) => _getChoice(id, repo))
        .whereType<StoryChoice>()
        .toList();
  }

  void _onQuestionResolved() {
    ref.read(storyServiceProvider).advanceDialogueTurn(
          widget.chapterId,
          widget.nodeIndex,
          0,
        );
    widget.onAnswer(true);
  }

  void _retryQuestion() {
    setState(() {
      _selectedChoice = null;
      _isChoiceCorrect = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(storyContentRepositoryProvider);
    final lang = ref.watch(languageProvider);
    final act = widget.inlineBundle != null
        ? repo.getActById(widget.inlineBundle!.scene.actId)
        : repo.getActById(widget.scene.actId);
    final showPhonetics =
        ref.watch(appSettingsStateProvider).value?.showPhoneticsInGames ?? true;
    final autoPlay =
        ref.watch(appSettingsStateProvider).value?.autoPlayThaiOnReveal ?? true;

    final lineIds = widget.scene.openingLineIds;
    final currentLineId =
        lineIds.isNotEmpty && _currentStepIndex < lineIds.length
            ? lineIds[_currentStepIndex]
            : null;
    final currentLine =
        currentLineId != null ? _getDialogueLine(currentLineId, repo) : null;

    if (currentLine != null &&
        autoPlay &&
        _lastPlayedLineId != currentLine.id &&
        !_showingQuestion) {
      _lastPlayedLineId = currentLine.id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _playLineAudio(currentLine);
      });
    }

    final question = _getQuestion(repo);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(act, lang),
          const SizedBox(height: 12),
          _buildConversationThread(repo, lang, showPhonetics),
          if (!_showingQuestion && currentLine != null)
            _buildDialogueCard(currentLine, repo, lang, showPhonetics)
          else if (_showingQuestion && question != null)
            _buildQuestionCard(question, repo, lang, showPhonetics)
          else
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle_outline,
                        size: 48, color: Colors.teal),
                    const SizedBox(height: 12),
                    Text(
                      AppTexts.continueButton(lang),
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _onQuestionResolved,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(AppTexts.continueButton(lang)),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(StoryAct? act, String lang) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: context.themeSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.map_outlined, size: 16, color: context.themePrimary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  act?.title.forLocale(lang) ?? 'Kamzík\'s Thai Odyssey',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: context.themePrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            widget.scene.objective.forLocale(lang),
            style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).textTheme.bodyMedium?.color),
          ),
        ],
      ),
    );
  }

  Widget _buildNpcAvatar({
    required StoryNpc? npc,
    required String fallbackText,
    required double size,
    required double fontSize,
    required bool isDark,
  }) {
    final fallbackChild = Text(
      fallbackText,
      style: GoogleFonts.sarabun(
        fontSize: fontSize,
        fontWeight: FontWeight.bold,
        color: isDark ? context.themePrimary : Colors.teal.shade900,
      ),
    );
    return CircleAvatar(
      backgroundColor: isDark
          ? context.themePrimary.withValues(alpha: 0.25)
          : Colors.teal.shade100,
      child: npc != null && npc.portraitAsset.isNotEmpty
          ? ClipOval(
              child: Image.asset(
                npc.portraitAsset,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => fallbackChild,
              ),
            )
          : fallbackChild,
    );
  }

  Widget _buildConversationThread(
    StoryContentRepository repo,
    String lang,
    bool showPhonetics,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lineIds = widget.scene.openingLineIds;
    final priorCount = _showingQuestion
        ? lineIds.length
        : (_currentStepIndex < lineIds.length
            ? _currentStepIndex
            : lineIds.length);
    if (priorCount <= 0) return const SizedBox.shrink();

    final List<Widget> bubbles = [];
    for (int i = 0; i < priorCount; i++) {
      final lineId = lineIds[i];
      final line = _getDialogueLine(lineId, repo);
      if (line == null) continue;

      final isKamzik = line.speakerId == 'kamzik';
      final npc = !isKamzik ? repo.getNpcById(line.speakerId) : null;
      final speakerName = isKamzik
          ? 'Kamzík'
          : (npc?.displayName.forLocale(lang) ?? line.speakerId);
      final phonetic = line.phoneticForLocale(lang);
      final translation = AppTexts.primaryText(lang, line.sk, line.cz, line.en);

      bubbles.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: Row(
            mainAxisAlignment:
                isKamzik ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!isKamzik) ...[
                SizedBox(
                  width: 36,
                  height: 36,
                  child: _buildNpcAvatar(
                    npc: npc,
                    fallbackText: npc?.nameTh.isNotEmpty == true
                        ? npc!.nameTh.characters.first
                        : (speakerName.isNotEmpty ? speakerName[0] : '?'),
                    size: 36,
                    fontSize: 14,
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: InkWell(
                  onTap: () => _playLineAudio(line),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(16),
                    topRight: const Radius.circular(16),
                    bottomLeft: Radius.circular(isKamzik ? 16 : 4),
                    bottomRight: Radius.circular(isKamzik ? 4 : 16),
                  ),
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 280),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isKamzik
                          ? (isDark
                              ? Colors.blue.shade900.withValues(alpha: 0.3)
                              : Colors.blue.shade50)
                          : (isDark
                              ? context.themePrimary.withValues(alpha: 0.2)
                              : Colors.teal.shade50),
                      border: Border.all(
                        color: isKamzik
                            ? (isDark
                                ? Colors.blue.shade700
                                : Colors.blue.shade200)
                            : (isDark
                                ? context.themePrimary.withValues(alpha: 0.5)
                                : Colors.teal.shade200),
                      ),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: Radius.circular(isKamzik ? 16 : 4),
                        bottomRight: Radius.circular(isKamzik ? 4 : 16),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: isKamzik
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              speakerName,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isKamzik
                                    ? (isDark
                                        ? Colors.blue.shade300
                                        : Colors.blue.shade900)
                                    : (isDark
                                        ? context.themePrimary
                                        : Colors.teal.shade900),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              Icons.volume_up,
                              size: 14,
                              color: isKamzik
                                  ? (isDark
                                      ? Colors.blue.shade300
                                      : Colors.blue.shade700)
                                  : (isDark
                                      ? context.themePrimary
                                      : Colors.teal.shade700),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          line.thai,
                          style: GoogleFonts.sarabun(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: context.themeTextPrimary,
                          ),
                        ),
                        if (showPhonetics && phonetic.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            phonetic,
                            style: TextStyle(
                              fontSize: 11,
                              color: context.themePrimary,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                        if (_showTranslation && translation.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            translation,
                            style: TextStyle(
                              fontSize: 12,
                              color: context.themeTextSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              if (isKamzik) ...[
                const SizedBox(width: 8),
                const SizedBox(
                  width: 36,
                  height: 36,
                  child: KamzikMascotWidget(size: 36, state: MascotState.idle),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: bubbles,
    );
  }

  Widget _buildDialogueCard(
    StoryDialogueLine line,
    StoryContentRepository repo,
    String lang,
    bool showPhonetics,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isKamzik = line.speakerId == 'kamzik';
    final npc = !isKamzik ? repo.getNpcById(line.speakerId) : null;
    final speakerName = isKamzik
        ? 'Kamzík'
        : (npc?.displayName.forLocale(lang) ?? line.speakerId);

    final phonetic = line.phoneticForLocale(lang);
    final translation = AppTexts.primaryText(lang, line.sk, line.cz, line.en);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 44,
                  height: 44,
                  child: isKamzik
                      ? KamzikMascotWidget(
                          key: ValueKey('kamzik_active_${line.id}'),
                          size: 44,
                          state: MascotState.talking,
                        )
                      : _buildNpcAvatar(
                          npc: npc,
                          fallbackText: npc?.nameTh.isNotEmpty == true
                              ? npc!.nameTh.characters.first
                              : '?',
                          size: 44,
                          fontSize: 18,
                          isDark: isDark,
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(speakerName,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      if (npc != null && npc.nameTh.isNotEmpty)
                        Text(npc.nameTh,
                            style: GoogleFonts.sarabun(
                                fontSize: 12,
                                color: context.themeTextSecondary)),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.volume_up, color: context.themePrimary),
                  onPressed: () => _playLineAudio(line),
                ),
                IconButton(
                  icon: const Icon(Icons.pest_control_rodent,
                      color: Colors.green),
                  onPressed: () => _playLineAudio(line, rate: 0.6),
                ),
              ],
            ),
            const Divider(height: 24),
            Text(
              line.thai,
              style: GoogleFonts.sarabun(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  height: 1.5,
                  color: context.themeTextPrimary),
            ),
            if (showPhonetics && phonetic.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(phonetic,
                  style: TextStyle(
                      fontSize: 13,
                      color: context.themePrimary,
                      fontStyle: FontStyle.italic)),
            ],
            if (_showTranslation && translation.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(translation,
                  style: TextStyle(
                      fontSize: 15, color: context.themeTextSecondary)),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  TextButton.icon(
                    onPressed: () =>
                        setState(() => _showTranslation = !_showTranslation),
                    icon: Icon(
                        _showTranslation
                            ? Icons.visibility_off
                            : Icons.visibility,
                        size: 16),
                    label: Text(_showTranslation
                        ? _hideTranslationText(lang)
                        : _showTranslationText(lang)),
                  ),
                  ElevatedButton(
                    onPressed: _advanceTurn,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 48),
                    ),
                    child: Text(AppTexts.continueButton(lang)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionCard(
    StoryQuestion question,
    StoryContentRepository repo,
    String lang,
    bool showPhonetics,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final promptLine = _getDialogueLine(question.promptLineId, repo);
    final choices = _getChoices(question, repo);
    final suppressPromptThai = widget.scene.openingLineIds.isNotEmpty &&
        widget.scene.openingLineIds.last == question.promptLineId;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (promptLine != null) ...[
              Row(
                children: [
                  Icon(Icons.forum_outlined,
                      size: 20, color: context.themePrimary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppTexts.dialogueContext(lang),
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? context.themePrimary
                              : Colors.teal.shade800),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IgnorePointer(
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: KamzikMascotWidget(
                        size: 36,
                        state: _isChoiceCorrect == null
                            ? MascotState.thinking
                            : (_isChoiceCorrect!
                                ? MascotState.celebration
                                : MascotState.mistake),
                      ),
                    ),
                  ),
                ],
              ),
              if (!suppressPromptThai) ...[
                const SizedBox(height: 6),
                Text(promptLine.thai,
                    style: GoogleFonts.sarabun(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: context.themeTextPrimary)),
              ],
              const Divider(height: 24),
            ],
            Text(
              AppTexts.dialogueSelectAnswer(lang),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...choices.map((choice) {
              final isSelected = _selectedChoice?.id == choice.id;
              final phonetic = choice.phoneticForLocale(lang);
              final translation =
                  AppTexts.primaryText(lang, choice.sk, choice.cz, choice.en);

              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: InkWell(
                  onTap: _isChoiceCorrect == null
                      ? () => _onChoiceSelected(choice, question)
                      : null,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? (choice.isCorrect
                              ? context.thaiColors.correctBg
                              : context.thaiColors.wrongBg)
                          : context.themeSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? (choice.isCorrect
                                ? context.thaiColors.correctBorder
                                : context.thaiColors.wrongBorder)
                            : Colors.grey.withValues(alpha: 0.3),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(choice.thai,
                                  style: GoogleFonts.sarabun(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: context.themeTextPrimary)),
                              if (showPhonetics && phonetic.isNotEmpty)
                                Text(phonetic,
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: context.themePrimary)),
                              if (translation.isNotEmpty)
                                Text(translation,
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: context.themeTextSecondary)),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Icon(
                              choice.isCorrect
                                  ? Icons.check_circle
                                  : Icons.cancel,
                              color: choice.isCorrect
                                  ? context.thaiColors.correctFg
                                  : context.thaiColors.wrongFg),
                      ],
                    ),
                  ),
                ),
              );
            }),
            if (_isChoiceCorrect != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _isChoiceCorrect!
                      ? context.thaiColors.correctBg
                      : context.thaiColors.wrongBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  question.explanation.forLocale(lang),
                  style: TextStyle(
                    fontSize: 14,
                    color: _isChoiceCorrect!
                        ? context.thaiColors.correctFg
                        : context.thaiColors.wrongFg,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_isChoiceCorrect!)
                ElevatedButton(
                  onPressed: _onQuestionResolved,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    backgroundColor: context.thaiColors.correctBorder,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(AppTexts.continueButton(lang)),
                )
              else
                OutlinedButton(
                  onPressed: _retryQuestion,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    foregroundColor: context.thaiColors.wrongBorder,
                  ),
                  child: Text(AppTexts.tryAgain(lang)),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

String _hideTranslationText(String lang) {
  switch (lang) {
    case 'cz':
    case 'cs':
    case 'czph':
      return 'Skrýt překlad';
    case 'en':
    case 'enph':
      return 'Hide translation';
    case 'th':
      return 'ซ่อนคำแปล';
    case 'sk':
    case 'skph':
    default:
      return 'Skryť preklad';
  }
}

String _showTranslationText(String lang) {
  switch (lang) {
    case 'cz':
    case 'cs':
    case 'czph':
      return 'Ukázat překlad';
    case 'en':
    case 'enph':
      return 'Show translation';
    case 'th':
      return 'แสดงคำแปล';
    case 'sk':
    case 'skph':
    default:
      return 'Ukázať preklad';
  }
}

