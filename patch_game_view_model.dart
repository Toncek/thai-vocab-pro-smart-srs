import 'dart:io';

void main() {
  var file = File('lib/ui/view_models/game_lesson_view_model.dart');
  var contents = file.readAsStringSync();

  contents = contents.replaceFirst(
    'enum GameType { story, tracing, lego, matchPairs, sentenceBank, listening }',
    'enum GameType { intro, story, tracing, lego, matchPairs, sentenceBank, listening }'
  );

  contents = contents.replaceFirst(
    '''
      final queue = <GameQuestion>[];
      for (var word in limitedWords) {
        if (nodeIndex == 0) {
          queue.add(GameQuestion(word, GameType.tracing));
          queue.add(GameQuestion(word, GameType.lego));
        } else if (nodeIndex == 1) {
          queue.add(GameQuestion(word, GameType.story));
          queue.add(GameQuestion(word, GameType.matchPairs));
        } else {
          queue.add(GameQuestion(word, GameType.sentenceBank));
          queue.add(GameQuestion(word, GameType.listening));
        }
      }
''',
    '''
      final queue = <GameQuestion>[];
      for (var word in limitedWords) {
        if (nodeIndex == 0) {
          queue.add(GameQuestion(word, GameType.intro));
          queue.add(GameQuestion(word, GameType.tracing));
          queue.add(GameQuestion(word, GameType.lego));
        } else if (nodeIndex == 1) {
          queue.add(GameQuestion(word, GameType.intro));
          queue.add(GameQuestion(word, GameType.story));
          queue.add(GameQuestion(word, GameType.matchPairs));
        } else {
          queue.add(GameQuestion(word, GameType.intro));
          queue.add(GameQuestion(word, GameType.sentenceBank));
          queue.add(GameQuestion(word, GameType.listening));
        }
      }
'''
  );

  file.writeAsStringSync(contents);
}
