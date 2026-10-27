import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/models/script_element.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/widgets/games/character_tracing_widget.dart';
import 'package:thajcina/ui/widgets/games/syllable_lego_game.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/syllable_breakdown.dart';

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

  @override
  void initState() {
    super.initState();
    _loadCurriculum();
  }

  Future<void> _loadCurriculum() async {
    final repo = ref.read(vocabRepositoryProvider);
    final curriculum = await repo.getScriptCurriculum();
    final matches = curriculum.consonants.where((c) => widget.module.consonants.contains(c.char)).toList();
    setState(() {
      _consonants = matches;
    });
  }

  void _nextStep() {
    if (_isTracing) {
      setState(() {
        _isTracing = false;
      });
    } else {
      if (_currentIndex < _consonants.length - 1) {
        setState(() {
          _currentIndex++;
          _isTracing = true;
        });
      } else {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Písmo a čítanie'),
      ),
      backgroundColor: context.themeBackground,
      body: _consonants.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_isTracing)
                        CharacterTracingWidget(
                          key: ValueKey('trace_$_currentIndex'),
                          consonant: _consonants[_currentIndex],
                          onAnswer: (_) => _nextStep(),
                        )
                      else
                        SyllableLegoGame(
                          key: ValueKey('build_$_currentIndex'),
                          word: const Word(id: 0, chapterId: 0, cz: '', sk: '', th: '', czph: '', skph: '', syllablesJson: null),
                          explicitSyllable: SyllableBreakdown(
                            rawSyllable: _consonants[_currentIndex].char,
                            initialConsonant: _consonants[_currentIndex].char,
                            vowelPattern: "a",
                            finalConsonant: "",
                            toneMark: "",
                            transcribedSyllable: _consonants[_currentIndex].initial + "a",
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
