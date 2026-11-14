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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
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

  List<String> _buildConsonantQuizOptions(ScriptConsonant current) {
    final correct = current.initial.isNotEmpty ? current.initial : current.name;
    final curriculum = ref.read(scriptModulesProvider).value;
    final pool = <String>{};
    if (curriculum != null) {
      for (final c in curriculum.consonants) {
        final val = c.initial.isNotEmpty ? c.initial : c.name;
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
      if (f != correct) {
        pool.add(f);
      }
    }
    final distractors = pool.take(3).toList();
    final list = [correct, ...distractors]..sort();
    return list;
  }

  List<String> _buildVowelQuizOptions(ScriptVowel current) {
    final correct = current.transcription.isNotEmpty
        ? current.transcription
        : current.name;
    final curriculum = ref.read(scriptModulesProvider).value;
    final pool = <String>{};
    if (curriculum != null) {
      for (final v in curriculum.vowels) {
        final val = v.transcription.isNotEmpty ? v.transcription : v.name;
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

  void _showConsonantBottomSheet(ScriptConsonant data) async {
    ref.read(ttsServiceProvider).speak(data.char);

    final exampleWords =
        await ref.read(vocabRepositoryProvider).searchWords(data.char);

    if (!mounted) return;
    final lang = ref.read(languageProvider);
    final quizOptions = _buildConsonantQuizOptions(data);
    final quizCorrect = data.initial.isNotEmpty ? data.initial : data.name;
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
                    Text(
                      data.name,
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.bold),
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
                            value: data.initial,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _InfoChip(
                            label: AppTexts.finalSound(lang),
                            value:
                                data.finalSound.isEmpty ? '-' : data.finalSound,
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
    final quizOptions = _buildVowelQuizOptions(data);
    final quizCorrect =
        data.transcription.isNotEmpty ? data.transcription : data.name;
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
                          value: data.transcription,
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
                          initial: data.transcription,
                          finalSound: '',
                          hint: '',
                          explanation: data.explanation,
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

    return Scaffold(
      appBar: AppBar(
        title: Text(AppTexts.tabAlphabet(ref.watch(languageProvider))),
        actions: [
          IconButton(
            icon: const Icon(Icons.music_note_outlined),
            tooltip: AppTexts.tonesAndRules(ref.watch(languageProvider)),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ToneStudioScreen()),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelPadding: const EdgeInsets.symmetric(horizontal: 4),
          labelColor: context.themePrimary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: context.themePrimary,
          tabs: [
            Tab(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  AppTexts.consonantsCount(ref.watch(languageProvider), 44),
                ),
              ),
            ),
            Tab(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  AppTexts.vowelsCount(ref.watch(languageProvider), 32),
                ),
              ),
            ),
            Tab(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  AppTexts.learningHeader(ref.watch(languageProvider)),
                ),
              ),
            ),
          ],
        ),
      ),
      body: curriculumAsync.when(
        data: (curriculum) => TabBarView(
          controller: _tabController,
          children: [
            // Consonants Tab
            GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.8,
              ),
              itemCount: curriculum.consonants.length,
              itemBuilder: (context, index) {
                final cons = curriculum.consonants[index];
                final isMastered = _masteredCharacters.contains(cons.char);
                return InkWell(
                  onTap: () => _showConsonantBottomSheet(cons),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: context.themeSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                      boxShadow: const [
                        BoxShadow(
                            color: Colors.black12,
                            blurRadius: 2,
                            offset: Offset(0, 2))
                      ],
                    ),
                    child: Stack(
                      children: [
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(cons.char,
                                  style: TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      color: context.themeTextPrimary)),
                              const SizedBox(height: 4),
                              Text('${cons.initial} \u2192 ${cons.finalSound}',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: context.themeTextSecondary)),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 4, vertical: 2),
                                decoration: BoxDecoration(
                                  color: _getClassColor(cons.consonantClass),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  cons.consonantClass,
                                  style: const TextStyle(
                                      fontSize: 10, color: Colors.white),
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

            // Vowels Tab
            GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: curriculum.vowels.length,
              itemBuilder: (context, index) {
                final vow = curriculum.vowels[index];
                final isMastered = _masteredCharacters.contains(vow.char);
                return InkWell(
                  onTap: () => _showVowelBottomSheet(vow),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: context.themeSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                      boxShadow: const [
                        BoxShadow(
                            color: Colors.black12,
                            blurRadius: 2,
                            offset: Offset(0, 2))
                      ],
                    ),
                    child: Stack(
                      children: [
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
                              Text(vow.transcription,
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: context.themeTextSecondary)),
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

            // Tracing Training Tab
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(AppTexts.pickRandomCharToPractice(ref.watch(languageProvider)),
                      style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.shuffle),
                    label: Text(AppTexts.randomCharacter(ref.watch(languageProvider))),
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
                      _showConsonantBottomSheet(cons);
                    },
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.music_note),
                    label: Text(AppTexts.toneStudioAndRules(ref.watch(languageProvider))),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      textStyle: const TextStyle(fontSize: 16),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ToneStudioScreen()),
                      );
                    },
                  ),
                ],
              ),
            )
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(AppTexts.errorLoadingCurriculum(ref.watch(languageProvider)))),
      ),
    );
  }

  Color _getClassColor(String c) {
    final lower = c.toLowerCase();
    if (lower.contains('stredná') || lower.contains('střední') || lower.contains('mid')) {
      return const Color(0xFF2E8B57);
    }
    if (lower.contains('vysoká') || lower.contains('high')) {
      return const Color(0xFF0288D1);
    }
    if (lower.contains('nízka') || lower.contains('nízká') || lower.contains('low')) {
      return const Color(0xFFF57C00);
    }
    return Colors.blue;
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
              : (_isCorrect == true ? Colors.green : Colors.red),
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
                  btnColor = Colors.green.withValues(alpha: 0.2);
                  textColor = Colors.green.shade800;
                } else if (isSelected) {
                  btnColor = Colors.red.withValues(alpha: 0.2);
                  textColor = Colors.red.shade800;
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
                        ? Colors.green
                        : (_selectedOption != null && isSelected
                            ? Colors.red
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
                  color: _isCorrect == true ? Colors.green : Colors.red,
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
                    color: _isCorrect == true ? Colors.green : Colors.red,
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
