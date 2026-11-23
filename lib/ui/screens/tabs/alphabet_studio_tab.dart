import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/data/models/script_element.dart';
import 'package:thajcina/ui/widgets/games/character_tracing_widget.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/script_mastery_service.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/script_curriculum_service.dart';
import 'package:thajcina/ui/screens/tone_studio_screen.dart';
import 'dart:math';

class AlphabetStudioTabWidget extends ConsumerStatefulWidget {
  const AlphabetStudioTabWidget({super.key});

  @override
  ConsumerState<AlphabetStudioTabWidget> createState() =>
      _AlphabetStudioTabWidgetState();
}

class _AlphabetStudioTabWidgetState
    extends ConsumerState<AlphabetStudioTabWidget>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Set<String> _masteredCharacters = {};
  int _consonantStageFilter = 0; // 0 = All, 1..4 = Stage 1..4
  int _vowelStageFilter = 0; // 0 = All, 1..4 = Stage 1..4

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadMastery();
  }

  Future<void> _loadMastery() async {
    final repo = ref.read(vocabRepositoryProvider);
    final scriptProgress = await repo.getAllScriptProgress();
    final writingGamesEnabled =
        ref.read(appSettingsStateProvider).value?.writingGamesEnabled ?? true;

    final mastered = <String>{};
    for (final entry in scriptProgress.entries) {
      if (ScriptMasteryService.isCharacterMastered(
        entry.value,
        requireWriting: writingGamesEnabled,
      )) {
        mastered.add(entry.key);
      }
    }
    if (mounted) {
      setState(() {
        _masteredCharacters
          ..clear()
          ..addAll(mastered);
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<String> _buildConsonantQuizOptions(
      ScriptConsonant current, String lang) {
    final rawCorrect = current.initial.isNotEmpty
        ? current.initial
        : current.localizedName(lang);
    final correct = current.initial.isNotEmpty
        ? AppTexts.phoneticFor(lang, skph: rawCorrect, czph: rawCorrect)
        : rawCorrect;
    final curriculum = ref.read(scriptModulesProvider).value;
    final pool = <String>{};
    if (curriculum != null) {
      for (final c in curriculum.consonants) {
        final val = c.initial.isNotEmpty
            ? AppTexts.phoneticFor(lang, skph: c.initial, czph: c.initial)
            : c.localizedName(lang);
        if (val.isNotEmpty && val != correct) {
          pool.add(val);
        }
      }
    }
    const fallback = [
      'k',
      'kh',
      'ng',
      'ch',
      's',
      'd',
      't',
      'th',
      'n',
      'b',
      'p',
      'ph',
      'm',
      'y',
      'r',
      'l',
      'w',
      'h',
    ];
    for (final f in fallback) {
      final locF = AppTexts.phoneticFor(lang, skph: f, czph: f);
      if (locF != correct) {
        pool.add(locF);
      }
    }
    final distractors = pool.take(3).toList();
    final list = [correct, ...distractors]..sort();
    return list;
  }

  List<String> _buildVowelQuizOptions(ScriptVowel current, String lang) {
    final rawCorrect =
        current.transcription.isNotEmpty ? current.transcription : current.name;
    final correct = current.transcription.isNotEmpty
        ? AppTexts.phoneticFor(lang, skph: rawCorrect, czph: rawCorrect)
        : rawCorrect;
    final curriculum = ref.read(scriptModulesProvider).value;
    final pool = <String>{};
    if (curriculum != null) {
      for (final v in curriculum.vowels) {
        final val = v.transcription.isNotEmpty
            ? AppTexts.phoneticFor(
                lang, skph: v.transcription, czph: v.transcription)
            : v.name;
        if (val.isNotEmpty && val != correct) {
          pool.add(val);
        }
      }
    }
    const fallback = [
      'a',
      'i',
      'u',
      'e',
      'o',
      'ae',
      'oe',
      'ia',
      'ua',
      'am',
      'ai',
    ];
    for (final f in fallback) {
      if (f != correct) {
        pool.add(f);
      }
    }
    final distractors = pool.take(3).toList();
    final list = [correct, ...distractors]..sort();
    return list;
  }

  Widget _buildSheetHeader(
    BuildContext context,
    BuildContext sheetContext,
    String char,
  ) {
    return Row(
      children: [
        const SizedBox(width: 48),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    char,
                    style: const TextStyle(
                        fontSize: 80, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.volume_up, size: 40, color: Colors.blue),
                onPressed: () {
                  ref.read(ttsServiceProvider).speak(char);
                },
              ),
            ],
          ),
        ),
        IconButton(
          key: const Key('alphabet_sheet_close_button'),
          icon: const Icon(Icons.close),
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: () => Navigator.of(sheetContext).pop(),
        ),
      ],
    );
  }

  void _showConsonantBottomSheet(ScriptConsonant data, [int unlockedStage = 1]) async {
    ref.read(ttsServiceProvider).speak(data.char);

    final exampleWords =
        await ref.read(vocabRepositoryProvider).searchWords(data.char);

    if (!mounted) return;
    final lang = ref.read(languageProvider);
    final quizOptions = _buildConsonantQuizOptions(data, lang);
    final quizCorrect = data.initial.isNotEmpty
        ? AppTexts.phoneticFor(lang, skph: data.initial, czph: data.initial)
        : data.localizedName(lang);
    final writingGamesEnabled =
        ref.read(appSettingsStateProvider).value?.writingGamesEnabled ?? true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        bool isDrawing = false;
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              decoration: BoxDecoration(
                color: context.themeSurface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                physics: isDrawing
                    ? const NeverScrollableScrollPhysics()
                    : const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    _buildSheetHeader(context, sheetContext, data.char),
                    Text(
                      data.localizedName(lang),
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    // Gor Gai Anchor card (TASK-011)
                    Container(
                      key: Key('gor_gai_anchor_card_${data.char}'),
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: context.themePrimary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: context.themePrimary.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (data.anchorEmoji.isNotEmpty) ...[
                                      Text(data.anchorEmoji,
                                          style: const TextStyle(fontSize: 22)),
                                      const SizedBox(width: 8),
                                    ],
                                    Flexible(
                                      child: Text(
                                        AppTexts.gorGaiAnchorLabel(lang),
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: context.themePrimary,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: context.themePrimary
                                      .withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  AppTexts.obecStageBadge(lang, data.obecStage),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: context.themePrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (data.anchorWordTh.isNotEmpty ||
                              data.localizedAnchorMeaning(lang).isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              [
                                if (data.anchorWordTh.isNotEmpty)
                                  data.anchorWordTh,
                                if (data.localizedAnchorMeaning(lang).isNotEmpty)
                                  '(${data.localizedAnchorMeaning(lang)})',
                              ].join(' '),
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w600),
                              textAlign: TextAlign.center,
                            ),
                          ],
                          if (data.localizedMnemonicHint(lang).isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              data.localizedMnemonicHint(lang),
                              style: TextStyle(
                                fontSize: 13,
                                fontStyle: FontStyle.italic,
                                color: context.themeTextSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                          if (data.obecStage > unlockedStage) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.amber.shade900
                                        .withValues(alpha: 0.35)
                                    : Colors.amber.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                    color: isDark
                                        ? Colors.amber.shade700
                                        : Colors.amber.withValues(alpha: 0.5)),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.lock_outline,
                                      size: 16,
                                      color: isDark
                                          ? Colors.amber.shade300
                                          : Colors.amber.shade900),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      AppTexts.stageLockedNotice(
                                          lang, data.obecStage),
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: isDark
                                              ? Colors.amber.shade300
                                              : Colors.amber.shade900),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (AppTexts.kLookAlikePairs.containsKey(data.char)) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: Colors.orange.withValues(alpha: 0.5)),
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            const Icon(Icons.warning_amber_rounded,
                                size: 16, color: Colors.orange),
                            Text(
                              AppTexts.lookAlikeAlert(lang),
                              style: const TextStyle(
                                  color: Colors.orange,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12),
                            ),
                            Text(
                              '${data.char} vs ${AppTexts.kLookAlikePairs[data.char]!.join(', ')}',
                              style: const TextStyle(fontSize: 18, height: 1.8),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _InfoChip(
                            label: AppTexts.consonantClass(lang),
                            value: data.localizedClass(lang),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _InfoChip(
                            label: AppTexts.initialSound(lang),
                            value: AppTexts.phoneticFor(
                              lang,
                              skph: data.initial,
                              czph: data.initial,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _InfoChip(
                            label: AppTexts.finalSound(lang),
                            value: data.finalSound.isEmpty
                                ? '-'
                                : AppTexts.phoneticFor(
                                    lang,
                                    skph: data.finalSound,
                                    czph: data.finalSound,
                                  ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      data.localizedExplanation(lang),
                      style: const TextStyle(fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                    if (exampleWords.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        AppTexts.examples(lang),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      ...exampleWords.take(2).map((w) => Text(
                            '${w.th} - ${AppTexts.primaryText(lang, w.sk, w.cz, w.en)}',
                          )),
                    ],
                    const SizedBox(height: 16),
                    _ReadingRecallQuiz(
                      key: Key('recall_quiz_${data.char}'),
                      char: data.char,
                      prompt: AppTexts.whichSoundHasCharacter(lang),
                      correctAnswer: quizCorrect,
                      options: quizOptions,
                      onAnswered: _loadMastery,
                    ),
                    if (writingGamesEnabled) ...[
                      const SizedBox(height: 16),
                      CharacterTracingWidget(
                        consonant: data,
                        showSkipButton: false,
                        showHeaderPrompt: false,
                        onDrawingStateChanged: (drawing) {
                          setSheetState(() {
                            isDrawing = drawing;
                          });
                        },
                        onAnswer: (_) {
                          Navigator.of(sheetContext).pop();
                        },
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showVowelBottomSheet(ScriptVowel data) async {
    ref.read(ttsServiceProvider).speak(data.char);

    final exampleWords = await ref
        .read(vocabRepositoryProvider)
        .searchWords(data.char.replaceAll('-', ''));

    if (!mounted) return;
    final lang = ref.read(languageProvider);
    final quizOptions = _buildVowelQuizOptions(data, lang);
    final quizCorrect = data.transcription.isNotEmpty
        ? AppTexts.phoneticFor(
            lang,
            skph: data.transcription,
            czph: data.transcription,
          )
        : data.name;
    final writingGamesEnabled =
        ref.read(appSettingsStateProvider).value?.writingGamesEnabled ?? true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        bool isDrawing = false;
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              decoration: BoxDecoration(
                color: context.themeSurface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                physics: isDrawing
                    ? const NeverScrollableScrollPhysics()
                    : const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    _buildSheetHeader(context, sheetContext, data.char),
                    const SizedBox(height: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _InfoChip(
                          label: AppTexts.pronunciation(lang),
                          value: AppTexts.phoneticFor(
                            lang,
                            skph: data.transcription,
                            czph: data.transcription,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _InfoChip(
                          label: AppTexts.explanation(lang),
                          value: data.localizedExplanation(lang),
                        ),
                      ],
                    ),
                    if (exampleWords.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        AppTexts.examples(lang),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      ...exampleWords.take(2).map((w) => Text(
                            '${w.th} - ${AppTexts.primaryText(lang, w.sk, w.cz, w.en)}',
                          )),
                    ],
                    const SizedBox(height: 16),
                    _ReadingRecallQuiz(
                      key: Key('recall_quiz_${data.char}'),
                      char: data.char,
                      prompt: AppTexts.chooseCorrectPronunciation(lang),
                      correctAnswer: quizCorrect,
                      options: quizOptions,
                      onAnswered: _loadMastery,
                    ),
                    if (writingGamesEnabled) ...[
                      const SizedBox(height: 16),
                      CharacterTracingWidget(
                        consonant: ScriptConsonant(
                          char: data.char.replaceAll('-', '').trim(),
                          name: data.name,
                          meaning: '',
                          consonantClass: '',
                          initial: AppTexts.phoneticFor(
                            lang,
                            skph: data.transcription,
                            czph: data.transcription,
                          ),
                          finalSound: '',
                          hint: '',
                          explanation: data.localizedExplanation(lang),
                          freq: 0,
                        ),
                        showSkipButton: false,
                        showHeaderPrompt: false,
                        onDrawingStateChanged: (drawing) {
                          setSheetState(() {
                            isDrawing = drawing;
                          });
                        },
                        onAnswer: (_) {
                          Navigator.of(sheetContext).pop();
                        },
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildStageFilterChips({
    required int selectedStage,
    required ValueChanged<int> onStageSelected,
    required String lang,
    required String prefix,
    required int unlockedStage,
  }) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          ChoiceChip(
            key: Key('${prefix}_stage_filter_all'),
            label: Text(AppTexts.allStagesLabel(lang)),
            selected: selectedStage == 0,
            onSelected: (_) => onStageSelected(0),
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          for (int stage = 1; stage <= 4; stage++) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              key: Key('${prefix}_stage_filter_$stage'),
              showCheckmark: stage <= unlockedStage,
              avatar: stage > unlockedStage
                  ? const Icon(Icons.lock_outline, size: 13)
                  : null,
              label: Text('S$stage'),
              selected: selectedStage == stage,
              onSelected: (_) => onStageSelected(stage),
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ],
          const SizedBox(width: 12),
          Text(
            AppTexts.unlockedUpToStage(lang, unlockedStage),
            key: Key('${prefix}_unlocked_stage_label'),
            style: TextStyle(
              fontSize: 12,
              color: context.themeTextSecondary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool?>(
      appSettingsStateProvider.select((s) => s.value?.writingGamesEnabled),
      (prev, next) {
        if (prev != next) {
          _loadMastery();
        }
      },
    );
    final curriculumAsync = ref.watch(scriptModulesProvider);
    final lang = ref.watch(languageProvider);

    int unlockedStage = 1;
    try {
      final chaptersAsync = ref.watch(homeChaptersProvider);
      unlockedStage = chaptersAsync.when(
        data: (chapters) {
          int highestChapterId = 0;
          for (final c in chapters) {
            if (c.learnedCount > 0 || c.dueCount > 0) {
              if (c.chapter.id > highestChapterId) {
                highestChapterId = c.chapter.id;
              }
            }
          }
          return highestChapterId > 0
              ? ScriptCurriculumService.stageForChapter(highestChapterId)
              : 1;
        },
        loading: () => 1,
        error: (_, __) => 1,
      );
    } catch (_) {
      unlockedStage = 1;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(AppTexts.tabAlphabet(lang)),
        actions: [
          IconButton(
            icon: const Icon(Icons.music_note_outlined),
            tooltip: AppTexts.tonesAndRules(lang),
            onPressed: () => _tabController.animateTo(3),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          padding: EdgeInsets.zero,
          labelPadding: const EdgeInsets.symmetric(horizontal: 6),
          labelColor: context.themePrimary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: context.themePrimary,
          tabs: [
            Tab(text: AppTexts.consonantsCount(lang, 44)),
            Tab(text: AppTexts.vowelsCount(lang, 32)),
            Tab(text: AppTexts.learningHeader(lang)),
            Tab(text: AppTexts.toneStudioTabLabel(lang)),
          ],
        ),
      ),
      body: curriculumAsync.when(
        data: (curriculum) {
          final displayedConsonants = _consonantStageFilter == 0
              ? curriculum.consonants
              : curriculum.consonants
                  .where((c) => c.obecStage == _consonantStageFilter)
                  .toList();

          final displayedVowels = _vowelStageFilter == 0
              ? curriculum.vowels
              : curriculum.vowels
                  .where((v) => v.obecStage == _vowelStageFilter)
                  .toList();

          return TabBarView(
            controller: _tabController,
            children: [
              // Consonants Tab
              Column(
                children: [
                  _buildStageFilterChips(
                    selectedStage: _consonantStageFilter,
                    onStageSelected: (s) =>
                        setState(() => _consonantStageFilter = s),
                    lang: lang,
                    prefix: 'consonant',
                    unlockedStage: unlockedStage,
                  ),
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.78,
                      ),
                      itemCount: displayedConsonants.length,
                      itemBuilder: (context, index) {
                        final cons = displayedConsonants[index];
                        final isMastered =
                            _masteredCharacters.contains(cons.char);
                        final clsColor =
                            _getClassColor(context, cons.consonantClass);
                        final clsTextColor =
                            ThemeData.estimateBrightnessForColor(clsColor) ==
                                    Brightness.light
                                ? Colors.black87
                                : Colors.white;
                        return InkWell(
                          onTap: () =>
                              _showConsonantBottomSheet(cons, unlockedStage),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            decoration: BoxDecoration(
                              color: context.themeSurface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: Colors.grey.withValues(alpha: 0.28)),
                              boxShadow: const [
                                BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 2,
                                    offset: Offset(0, 2))
                              ],
                            ),
                            child: Stack(
                              children: [
                                Positioned(
                                  top: 6,
                                  left: 6,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 4, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'S${cons.obecStage}',
                                      style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                                Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            cons.char,
                                            style: TextStyle(
                                                fontSize: 28,
                                                fontWeight: FontWeight.bold,
                                                color: context.themeTextPrimary),
                                          ),
                                          if (cons.anchorEmoji.isNotEmpty) ...[
                                            const SizedBox(width: 4),
                                            Text(cons.anchorEmoji,
                                                style: const TextStyle(
                                                    fontSize: 16)),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                          '${AppTexts.phoneticFor(lang, skph: cons.initial, czph: cons.initial)} \u2192 ${AppTexts.phoneticFor(lang, skph: cons.finalSound, czph: cons.finalSound)}',
                                          style: TextStyle(
                                              fontSize: 12,
                                              color:
                                                  context.themeTextSecondary)),
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 4, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: clsColor,
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          cons.localizedClass(lang),
                                          style: TextStyle(
                                              fontSize: 10,
                                              color: clsTextColor),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isMastered)
                                  const Positioned(
                                    top: 8,
                                    right: 8,
                                    child: Icon(Icons.check_circle,
                                        color: Colors.green, size: 16),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),

              // Vowels Tab
              Column(
                children: [
                  _buildStageFilterChips(
                    selectedStage: _vowelStageFilter,
                    onStageSelected: (s) =>
                        setState(() => _vowelStageFilter = s),
                    lang: lang,
                    prefix: 'vowel',
                    unlockedStage: unlockedStage,
                  ),
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: displayedVowels.length,
                      itemBuilder: (context, index) {
                        final vow = displayedVowels[index];
                        final isMastered =
                            _masteredCharacters.contains(vow.char);
                        return InkWell(
                          onTap: () => _showVowelBottomSheet(vow),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            decoration: BoxDecoration(
                              color: context.themeSurface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: Colors.grey.withValues(alpha: 0.28)),
                              boxShadow: const [
                                BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 2,
                                    offset: Offset(0, 2))
                              ],
                            ),
                            child: Stack(
                              children: [
                                Positioned(
                                  top: 4,
                                  left: 4,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 4, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'S${vow.obecStage}',
                                      style: const TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                                Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(vow.char,
                                          style: TextStyle(
                                              fontSize: 24,
                                              fontWeight: FontWeight.bold,
                                              color: context.themeTextPrimary)),
                                      const SizedBox(height: 4),
                                      Text(
                                          AppTexts.phoneticFor(
                                            lang,
                                            skph: vow.transcription,
                                            czph: vow.transcription,
                                          ),
                                          style: TextStyle(
                                              fontSize: 12,
                                              color:
                                                  context.themeTextSecondary)),
                                    ],
                                  ),
                                ),
                                if (isMastered)
                                  const Positioned(
                                    top: 8,
                                    right: 8,
                                    child: Icon(Icons.check_circle,
                                        color: Colors.green, size: 16),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),

              // Tracing Training & Look-Alike Practice Tab
              SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 500),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _LookAlikeContrastWidget(curriculum: curriculum),
                        const SizedBox(height: 24),
                        Text(
                          AppTexts.pickRandomCharToPractice(lang),
                          style: const TextStyle(fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.shuffle),
                          label: Text(AppTexts.randomCharacter(lang)),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 12),
                            textStyle: const TextStyle(fontSize: 18),
                          ),
                          onPressed: () {
                            if (curriculum.consonants.isEmpty) return;
                            final random = Random();
                            final cons = curriculum.consonants[
                                random.nextInt(curriculum.consonants.length)];
                            _showConsonantBottomSheet(cons, unlockedStage);
                          },
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.music_note),
                          label: Text(AppTexts.toneStudioAndRules(lang)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 12),
                            textStyle: const TextStyle(fontSize: 16),
                          ),
                          onPressed: () {
                            _tabController.animateTo(3);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Tone Studio Inline Tab
              const ToneStudioTabs(showSubTabBar: true),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
            child: Text(
                AppTexts.errorLoadingCurriculum(ref.watch(languageProvider)))),
      ),
    );
  }

  Color _getClassColor(BuildContext context, String c) {
    final lower = c.toLowerCase();
    if (lower.contains('stredná') ||
        lower.contains('střední') ||
        lower.contains('mid')) {
      return context.thaiColors.midClass;
    }
    if (lower.contains('vysoká') || lower.contains('high')) {
      return context.thaiColors.highClass;
    }
    if (lower.contains('nízka') ||
        lower.contains('nízká') ||
        lower.contains('low')) {
      return context.thaiColors.lowClass;
    }
    return context.themePrimary;
  }
}

class _LookAlikeContrastWidget extends ConsumerStatefulWidget {
  final ScriptCurriculum curriculum;

  const _LookAlikeContrastWidget({required this.curriculum});

  @override
  ConsumerState<_LookAlikeContrastWidget> createState() =>
      _LookAlikeContrastWidgetState();
}

class _LookAlikeContrastWidgetState
    extends ConsumerState<_LookAlikeContrastWidget> {
  int _currentIndex = 0;
  String? _selectedChar;
  bool? _isCorrect;

  List<ScriptConsonant> _getPool() {
    return widget.curriculum.consonants
        .where((c) => AppTexts.kLookAlikePairs.containsKey(c.char))
        .toList();
  }

  ScriptConsonant? _getCurrentTarget(List<ScriptConsonant> pool) {
    if (pool.isEmpty) {
      return widget.curriculum.consonants.firstOrNull;
    }
    return pool[_currentIndex % pool.length];
  }

  List<ScriptConsonant> _getOptions(ScriptConsonant target) {
    final service = ScriptCurriculumService();
    var peers = service.getConfusableConsonants(
      target.char,
      widget.curriculum.consonants,
    );
    if (peers.isEmpty) {
      final pairChars = AppTexts.kLookAlikePairs[target.char] ?? const [];
      peers = widget.curriculum.consonants
          .where((c) => pairChars.contains(c.char))
          .toList();
    }
    final list = <ScriptConsonant>{target, ...peers}.toList();
    list.sort((a, b) => a.char.compareTo(b.char));
    return list;
  }

  void _nextPair(int poolLength) {
    if (poolLength == 0) return;
    setState(() {
      _currentIndex = (_currentIndex + 1) % poolLength;
      _selectedChar = null;
      _isCorrect = null;
    });
  }

  void _select(ScriptConsonant option, ScriptConsonant target) {
    if (_selectedChar != null) return;
    final isCorrect = option.char == target.char;
    setState(() {
      _selectedChar = option.char;
      _isCorrect = isCorrect;
    });
    ref.read(ttsServiceProvider).speak(option.char);
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final pool = _getPool();
    final target = _getCurrentTarget(pool);

    if (target == null) {
      return const SizedBox.shrink();
    }

    final options = _getOptions(target);

    return Container(
      key: const Key('look_alike_contrast_widget'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.themeSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.compare_arrows, color: Colors.orange, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  AppTexts.lookAlikeContrastTitle(lang),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                key: const Key('look_alike_dialog_button'),
                icon: const Icon(Icons.fullscreen),
                tooltip: AppTexts.lookAlikeContrastTitle(lang),
                onPressed: () =>
                    _showContrastDialog(context, widget.curriculum, lang),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            AppTexts.lookAlikeContrastSubtitle(lang),
            style: TextStyle(
              fontSize: 13,
              color: context.themeTextSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                if (target.anchorWordTh.isNotEmpty) ...[
                  Text(
                    '${target.anchorWordTh} ${target.anchorEmoji} (${target.localizedAnchorMeaning(lang)})',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  target.localizedName(lang),
                  style: TextStyle(
                    fontSize: 14,
                    color: context.themeTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: options.map((opt) {
              final isSelected = _selectedChar == opt.char;
              final isTarget = opt.char == target.char;
              Color? btnBg;
              Color borderCol = Colors.grey.shade400;

              if (_selectedChar != null) {
                if (isTarget) {
                  btnBg = Colors.green.withValues(alpha: 0.2);
                  borderCol = Colors.green;
                } else if (isSelected) {
                  btnBg = Colors.red.withValues(alpha: 0.2);
                  borderCol = Colors.red;
                }
              }

              return OutlinedButton(
                key: Key('look_alike_opt_${opt.char}'),
                style: OutlinedButton.styleFrom(
                  backgroundColor: btnBg,
                  side: BorderSide(color: borderCol, width: 2),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => _select(opt, target),
                child: Text(
                  opt.char,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: context.themeTextPrimary,
                  ),
                ),
              );
            }).toList(),
          ),
          if (_selectedChar != null) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _isCorrect == true ? Icons.check_circle : Icons.cancel,
                  color: _isCorrect == true ? Colors.green : Colors.red,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  _isCorrect == true
                      ? AppTexts.correct(lang)
                      : AppTexts.wrong(lang),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _isCorrect == true ? Colors.green : Colors.red,
                  ),
                ),
                if (pool.length > 1) ...[
                  const SizedBox(width: 16),
                  TextButton.icon(
                    key: const Key('look_alike_next_button'),
                    icon: const Icon(Icons.arrow_forward),
                    label: Text(AppTexts.continueButton(lang)),
                    onPressed: () => _nextPair(pool.length),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  static void _showContrastDialog(
    BuildContext context,
    ScriptCurriculum curriculum,
    String lang,
  ) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppTexts.lookAlikeContrastTitle(lang),
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _LookAlikeContrastWidget(curriculum: curriculum),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final String value;

  const _InfoChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.grey.shade800
                : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            value,
            textAlign: TextAlign.center,
            softWrap: true,
            maxLines: null,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

class _ReadingRecallQuiz extends ConsumerStatefulWidget {
  final String char;
  final String prompt;
  final String correctAnswer;
  final List<String> options;
  final VoidCallback? onAnswered;

  const _ReadingRecallQuiz({
    super.key,
    required this.char,
    required this.prompt,
    required this.correctAnswer,
    required this.options,
    this.onAnswered,
  });

  @override
  ConsumerState<_ReadingRecallQuiz> createState() => _ReadingRecallQuizState();
}

class _ReadingRecallQuizState extends ConsumerState<_ReadingRecallQuiz> {
  String? _selectedOption;
  bool? _isCorrect;

  Future<void> _handleSelect(String option) async {
    if (_selectedOption != null) return;
    final isCorrect = option == widget.correctAnswer;
    setState(() {
      _selectedOption = option;
      _isCorrect = isCorrect;
    });

    final repo = ref.read(vocabRepositoryProvider);
    await repo.recordScriptReadingPractice(widget.char, isCorrect: isCorrect);
    widget.onAnswered?.call();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    return Container(
      key: const Key('readingRecallQuiz'),
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.themeSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _selectedOption == null
              ? Colors.grey.withValues(alpha: 0.3)
              : (_isCorrect == true
                  ? context.thaiColors.correctBorder
                  : context.thaiColors.wrongBorder),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.quiz_outlined,
                size: 20,
                color: context.themePrimary,
              ),
              const SizedBox(width: 8),
              Text(
                AppTexts.readingQuiz(lang),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            widget.prompt,
            style: TextStyle(
              fontSize: 14,
              color: context.themeTextSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: widget.options.map((option) {
              final isSelected = _selectedOption == option;
              final isAnswerCorrect = option == widget.correctAnswer;
              Color? btnColor;
              Color textColor = context.themeTextPrimary;

              if (_selectedOption != null) {
                if (isAnswerCorrect) {
                  btnColor = context.thaiColors.correctBg;
                  textColor = context.thaiColors.correctFg;
                } else if (isSelected) {
                  btnColor = context.thaiColors.wrongBg;
                  textColor = context.thaiColors.wrongFg;
                }
              }

              return OutlinedButton(
                key: Key('recall_option_$option'),
                style: OutlinedButton.styleFrom(
                  backgroundColor: btnColor,
                  disabledBackgroundColor: btnColor,
                  foregroundColor: textColor,
                  disabledForegroundColor: textColor,
                  side: BorderSide(
                    color: _selectedOption != null && isAnswerCorrect
                        ? context.thaiColors.correctBorder
                        : (_selectedOption != null && isSelected
                            ? context.thaiColors.wrongBorder
                            : Colors.grey.shade400),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                ),
                onPressed: () => _handleSelect(option),
                child: Text(
                  option,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              );
            }).toList(),
          ),
          if (_selectedOption != null) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _isCorrect == true ? Icons.check_circle : Icons.cancel,
                  color: _isCorrect == true
                      ? context.thaiColors.correctFg
                      : context.thaiColors.wrongFg,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  _isCorrect == true
                      ? AppTexts.correct(lang)
                      : AppTexts.incorrectCorrectAnswer(
                          lang, widget.correctAnswer),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _isCorrect == true
                        ? context.thaiColors.correctFg
                        : context.thaiColors.wrongFg,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
