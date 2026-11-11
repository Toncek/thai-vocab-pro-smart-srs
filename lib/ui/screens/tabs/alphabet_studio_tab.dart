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
import 'package:thajcina/ui/screens/tone_studio_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
    final prefs = await SharedPreferences.getInstance();
    final legacyList = prefs.getStringList('mastered_characters') ?? [];

    final mastered = <String>{...legacyList};
    for (final entry in scriptProgress.entries) {
      if (ScriptMasteryService.isCharacterMastered(entry.value)) {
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

  Future<void> _markMastered(String char) async {
    final repo = ref.read(vocabRepositoryProvider);
    await repo.recordScriptReadingPractice(char, isCorrect: true);
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('mastered_characters') ?? [];
    if (!list.contains(char)) {
      list.add(char);
      await prefs.setStringList('mastered_characters', list);
    }
    await _loadMastery();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showConsonantBottomSheet(ScriptConsonant data) async {
    ref.read(ttsServiceProvider).speak(data.char);
    _markMastered(data.char);

    final exampleWords =
        await ref.read(vocabRepositoryProvider).searchWords(data.char);

    if (!mounted) return;
    final lang = ref.read(languageProvider);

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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          data.char,
                          style: const TextStyle(
                              fontSize: 80, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: const Icon(Icons.volume_up,
                              size: 40, color: Colors.blue),
                          onPressed: () {
                            ref.read(ttsServiceProvider).speak(data.char);
                          },
                        ),
                      ],
                    ),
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
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.warning_amber_rounded,
                                size: 16, color: Colors.orange),
                            const SizedBox(width: 6),
                            Text(
                              AppTexts.lookAlikeAlert(lang),
                              style: const TextStyle(
                                  color: Colors.orange,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12),
                            ),
                            const SizedBox(width: 8),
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
                            label: lang == 'sk' ? 'Trieda' : 'Třída',
                            value: data.localizedClass(lang),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _InfoChip(
                            label: lang == 'sk' ? 'Začiatok' : 'Začátek',
                            value: data.initial,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _InfoChip(
                            label: lang == 'sk' ? 'Koniec' : 'Konec',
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
                        lang == 'sk' ? 'Príklady:' : 'Příklady:',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      ...exampleWords.take(2).map((w) => Text(
                            '${w.th} - ${lang == 'sk' && w.sk.isNotEmpty ? w.sk : w.cz}',
                          )),
                    ],
                    const SizedBox(height: 16),
                    CharacterTracingWidget(
                      consonant: data,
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
    _markMastered(data.char);

    final exampleWords = await ref
        .read(vocabRepositoryProvider)
        .searchWords(data.char.replaceAll('-', ''));

    if (!mounted) return;
    final lang = ref.read(languageProvider);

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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          data.char,
                          style: const TextStyle(
                              fontSize: 80, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: const Icon(Icons.volume_up,
                              size: 40, color: Colors.blue),
                          onPressed: () {
                            ref.read(ttsServiceProvider).speak(data.char);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _InfoChip(
                          label: lang == 'sk' ? 'Výslovnosť' : 'Výslovnost',
                          value: data.transcription,
                        ),
                        const SizedBox(height: 12),
                        _InfoChip(
                          label: lang == 'sk' ? 'Vysvetlenie' : 'Vysvětlení',
                          value: data.localizedExplanation(lang),
                        ),
                      ],
                    ),
                    if (exampleWords.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        lang == 'sk' ? 'Príklady:' : 'Příklady:',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      ...exampleWords.take(2).map((w) => Text(
                            '${w.th} - ${lang == 'sk' && w.sk.isNotEmpty ? w.sk : w.cz}',
                          )),
                    ],
                    const SizedBox(height: 16),
                    CharacterTracingWidget(
                      consonant: ScriptConsonant(
                        char: data.char,
                        name: data.name,
                        meaning: '',
                        consonantClass: '',
                        initial: data.transcription,
                        finalSound: '',
                        hint: '',
                        explanation: data.explanation,
                        freq: 0,
                      ),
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
    final curriculumAsync = ref.watch(scriptModulesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppTexts.tabAlphabet(ref.watch(languageProvider))),
        actions: [
          IconButton(
            icon: const Icon(Icons.music_note_outlined),
            tooltip: 'Tóny & Pravidlá',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ToneStudioScreen()),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: context.themePrimary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: context.themePrimary,
          tabs: [
            Tab(
                text:
                    AppTexts.consonantsCount(ref.watch(languageProvider), 44)),
            Tab(text: AppTexts.vowelsCount(ref.watch(languageProvider), 32)),
            Tab(text: AppTexts.learningHeader(ref.watch(languageProvider))),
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
                  const Text('Vyber si náhodný znak na precvičenie',
                      style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.shuffle),
                    label: const Text('Náhodný znak'),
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
                    label: const Text('Tónové štúdio & Pravidlá'),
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
        error: (e, s) => Center(child: Text('Error loading curriculum: $e')),
      ),
    );
  }

  Color _getClassColor(String c) {
    final lower = c.toLowerCase();
    if (lower.contains('stredná') || lower.contains('střední')) {
      return const Color(0xFF2E8B57);
    }
    if (lower.contains('vysoká')) {
      return const Color(0xFF0288D1);
    }
    if (lower.contains('nízka') || lower.contains('nízká')) {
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
