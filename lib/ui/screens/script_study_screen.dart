import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/models/script_element.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/widgets/games/character_tracing_widget.dart';
import 'package:thajcina/ui/widgets/games/syllable_lego_game.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/data/models/syllable_breakdown.dart';
import 'package:thajcina/utils/language_helper.dart';

class ScriptStudyScreen extends ConsumerStatefulWidget {
  const ScriptStudyScreen({required this.module, super.key});

  final ScriptModule module;

  @override
  ConsumerState<ScriptStudyScreen> createState() => _ScriptStudyScreenState();
}

class _ScriptStudyScreenState extends ConsumerState<ScriptStudyScreen> {
  int _currentIndex = 0;
  List<ScriptConsonant> _consonants = [];
  bool _isTracing = true;
  bool _isDrawingOnCanvas = false;

  @override
  void initState() {
    super.initState();
    _loadCurriculum();
  }

  Future<void> _loadCurriculum() async {
    final repo = ref.read(vocabRepositoryProvider);
    final curriculum = await repo.getScriptCurriculum();
    final matches = curriculum.consonants
        .where((c) => widget.module.consonants.contains(c.char))
        .toList();
    setState(() {
      _consonants = matches;
    });
  }

  void _nextStep() {
    final writingGamesEnabled =
        ref.read(appSettingsStateProvider).value?.writingGamesEnabled ?? true;
    if (_isTracing && writingGamesEnabled) {
      setState(() {
        _isTracing = false;
      });
    } else {
      if (_currentIndex < _consonants.length - 1) {
        setState(() {
          _currentIndex++;
          _isTracing = writingGamesEnabled;
        });
      } else {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final writingGamesEnabled =
        ref.watch(appSettingsStateProvider).value?.writingGamesEnabled ?? true;
    final showTracing = _isTracing && writingGamesEnabled;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppTexts.scriptAndReading(lang)),
      ),
      backgroundColor: context.themeBackground,
      body: _consonants.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: SingleChildScrollView(
                physics: _isDrawingOnCanvas
                    ? const NeverScrollableScrollPhysics()
                    : const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (showTracing)
                        CharacterTracingWidget(
                          key: ValueKey('trace_$_currentIndex'),
                          consonant: _consonants[_currentIndex],
                          onDrawingStateChanged: (drawing) {
                            setState(() {
                              _isDrawingOnCanvas = drawing;
                            });
                          },
                          onAnswer: (_) => _nextStep(),
                        )
                      else
                        SyllableLegoGame(
                          key: ValueKey('build_$_currentIndex'),
                          explicitSyllable: SyllableBreakdown(
                            rawSyllable: _consonants[_currentIndex].char,
                            initialConsonant: _consonants[_currentIndex].char,
                            vowelPattern: "a",
                            finalConsonant: "",
                            toneMark: "",
                            transcribedSyllable: AppTexts.phoneticFor(
                              lang,
                              skph: '${_consonants[_currentIndex].initial}a',
                              czph: '${_consonants[_currentIndex].initial}a',
                            ),
                          ),
                          onAnswer: (_) => _nextStep(),
                        ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
