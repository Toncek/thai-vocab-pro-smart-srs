import 'dart:io';

void main() {
  var file = File('lib/ui/screens/game_lesson_screen.dart');
  var contents = file.readAsStringSync();

  if (!contents.contains('word_intro_card.dart')) {
    contents = contents.replaceFirst('import \'package:thajcina/ui/widgets/games/listening_ears_game.dart\';', 'import \'package:thajcina/ui/widgets/games/listening_ears_game.dart\';\nimport \'package:thajcina/ui/widgets/games/word_intro_card.dart\';');
  }

  contents = contents.replaceFirst(
    '''
  Widget _buildGameWidget(GameQuestion question, List<Word> chapterWords) {
    void onAnswer(bool correct) {
      ref.read(gameLessonProvider.notifier).submitAnswer(correct);
      if (!correct) {
        WordBottomSheet.show(context, ref, question.word);
      }
    }

    switch (question.type) {
      case GameType.story:
''',
    '''
  bool? _lastAnswerCorrect;

  Widget _buildGameWidget(GameQuestion question, List<Word> chapterWords) {
    void onAnswer(bool correct) {
      if (question.type == GameType.intro) {
         ref.read(gameLessonProvider.notifier).submitAnswer(true);
         return;
      }
      setState(() {
        _lastAnswerCorrect = correct;
      });
    }

    void proceed() {
      final wasCorrect = _lastAnswerCorrect ?? true;
      setState(() {
        _lastAnswerCorrect = null;
      });
      ref.read(gameLessonProvider.notifier).submitAnswer(wasCorrect);
      if (!wasCorrect) {
        WordBottomSheet.show(context, ref, question.word);
      }
    }

    Widget content;
    switch (question.type) {
      case GameType.intro:
        content = WordIntroCard(word: question.word, onContinue: () => onAnswer(true));
        break;
      case GameType.story:
'''
  );

  contents = contents.replaceFirst(
    '''
      case GameType.story:
        return StoryEncounterGame(word: question.word, chapterWords: chapterWords, onAnswer: onAnswer);
      case GameType.tracing:
        return CharacterTracingWidget(word: question.word, chapterWords: chapterWords, onAnswer: onAnswer);
      case GameType.lego:
        return SyllableLegoGame(word: question.word, onAnswer: onAnswer);
      case GameType.matchPairs:
        return MatchPairsGame(word: question.word, chapterWords: chapterWords, onAnswer: onAnswer);
      case GameType.sentenceBank:
        return SentenceWordBankGame(word: question.word, chapterWords: chapterWords, onAnswer: onAnswer);
      case GameType.listening:
        return ListeningEarsGame(word: question.word, chapterWords: chapterWords, onAnswer: onAnswer);
    }
  }
''',
    '''
      case GameType.story:
        content = StoryEncounterGame(word: question.word, chapterWords: chapterWords, onAnswer: onAnswer);
        break;
      case GameType.tracing:
        content = CharacterTracingWidget(word: question.word, chapterWords: chapterWords, onAnswer: onAnswer);
        break;
      case GameType.lego:
        content = SyllableLegoGame(word: question.word, onAnswer: onAnswer);
        break;
      case GameType.matchPairs:
        content = MatchPairsGame(word: question.word, chapterWords: chapterWords, onAnswer: onAnswer);
        break;
      case GameType.sentenceBank:
        content = SentenceWordBankGame(word: question.word, chapterWords: chapterWords, onAnswer: onAnswer);
        break;
      case GameType.listening:
        content = ListeningEarsGame(word: question.word, chapterWords: chapterWords, onAnswer: onAnswer);
        break;
    }

    if (_lastAnswerCorrect != null) {
      return Column(
        children: [
          Expanded(child: IgnorePointer(child: content)),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _lastAnswerCorrect! ? Colors.green.shade50 : Colors.red.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _lastAnswerCorrect! ? Colors.green : Colors.red, width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(_lastAnswerCorrect! ? Icons.check_circle : Icons.cancel, color: _lastAnswerCorrect! ? Colors.green : Colors.red, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _lastAnswerCorrect! ? 'Správne!' : 'Nesprávna odpoveď: \${question.word.sk.isNotEmpty ? question.word.sk : question.word.cz}',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _lastAnswerCorrect! ? Colors.green.shade800 : Colors.red.shade800),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: proceed,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: _lastAnswerCorrect! ? Colors.green : Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Pokračovať', style: TextStyle(fontSize: 18)),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return content;
  }
'''
  );

  file.writeAsStringSync(contents);
}
