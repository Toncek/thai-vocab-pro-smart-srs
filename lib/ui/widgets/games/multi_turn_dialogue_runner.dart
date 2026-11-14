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

  const MultiTurnDialogueRunner({
    super.key,
    required this.scene,
    required this.chapterId,
    required this.nodeIndex,
    required this.onAnswer,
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

    final service = ref.read(storyServiceProvider);
    await service.resolveChoice(
      chapterId: widget.chapterId,
      nodeIndex: widget.nodeIndex,
      choiceId: choice.id,
    );
  }

  void _onQuestionResolved() {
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
    final act = repo.getActById(widget.scene.actId);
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
        currentLineId != null ? repo.getDialogueLineById(currentLineId) : null;

    if (currentLine != null &&
        autoPlay &&
        _lastPlayedLineId != currentLine.id &&
        !_showingQuestion) {
      _lastPlayedLineId = currentLine.id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _playLineAudio(currentLine);
      });
    }

    final questionId = widget.scene.questionIds.isNotEmpty
        ? widget.scene.questionIds.first
        : null;
    final question =
        questionId != null ? repo.getQuestionById(questionId) : null;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(act, lang),
          const SizedBox(height: 12),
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

  Widget _buildDialogueCard(
    StoryDialogueLine line,
    StoryContentRepository repo,
    String lang,
    bool showPhonetics,
  ) {
    final isKamzik = line.speakerId == 'kamzik';
    final npc = !isKamzik ? repo.getNpcById(line.speakerId) : null;
    final speakerName = isKamzik
        ? 'Kamzík'
        : (npc?.displayName.forLocale(lang) ?? line.speakerId);

    final phonetic = (lang == 'sk' || lang == 'skph') ? line.skph : line.czph;
    final translation =
        lang == 'sk' ? line.sk : (lang == 'en' ? line.en : line.cz);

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
                  width: 48,
                  height: 48,
                  child: isKamzik
                      ? const KamzikMascotWidget(state: MascotState.idle)
                      : CircleAvatar(
                          backgroundColor: Colors.teal.shade100,
                          child: Text(
                            npc?.nameTh.isNotEmpty == true
                                ? npc!.nameTh.characters.first
                                : '?',
                            style: GoogleFonts.sarabun(
                                fontSize: 20, fontWeight: FontWeight.bold),
                          ),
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
                                fontSize: 12, color: Colors.grey.shade600)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.volume_up, color: Colors.teal),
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
                  fontSize: 22, fontWeight: FontWeight.w600, height: 1.5),
            ),
            if (showPhonetics && phonetic.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(phonetic,
                  style: TextStyle(
                      fontSize: 13,
                      color: Colors.teal.shade700,
                      fontStyle: FontStyle.italic)),
            ],
            if (_showTranslation && translation.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(translation,
                  style: const TextStyle(fontSize: 15, color: Colors.grey)),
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
                    label: Text(
                        _showTranslation ? 'Skryť preklad' : 'Ukázať preklad'),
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
    final promptLine = repo.getDialogueLineById(question.promptLineId);
    final choices = question.choiceIds
        .map((id) => repo.getChoiceById(id))
        .whereType<StoryChoice>()
        .toList();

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
                  const Icon(Icons.forum_outlined,
                      size: 20, color: Colors.teal),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppTexts.dialogueContext(lang),
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.teal.shade800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(promptLine.thai,
                  style: GoogleFonts.sarabun(
                      fontSize: 18, fontWeight: FontWeight.w500)),
              const Divider(height: 24),
            ],
            Text(
              AppTexts.dialogueSelectAnswer(lang),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...choices.map((choice) {
              final isSelected = _selectedChoice?.id == choice.id;
              final phonetic =
                  (lang == 'sk' || lang == 'skph') ? choice.skph : choice.czph;
              final translation = lang == 'sk'
                  ? choice.sk
                  : (lang == 'en' ? choice.en : choice.cz);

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
                                      fontWeight: FontWeight.bold)),
                              if (showPhonetics && phonetic.isNotEmpty)
                                Text(phonetic,
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.teal.shade700)),
                              if (translation.isNotEmpty)
                                Text(translation,
                                    style: const TextStyle(
                                        fontSize: 13, color: Colors.grey)),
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
                  child: const Text('Skúsiť znova'),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
