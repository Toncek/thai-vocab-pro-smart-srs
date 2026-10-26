import 'dart:io';

void main() {
  var file = File('lib/ui/screens/game_lesson_screen.dart');
  var contents = file.readAsStringSync();

  contents = contents.replaceFirst(
    '''
          if (state.isFinished) {
            return VictorySummaryWidget(
              xp: state.xp,
              streak: state.streak,
              onContinue: () => Navigator.of(context).pop(),
            );
          }
''',
    '''
          if (state.isFinished) {
            return VictorySummaryWidget(
              xp: state.xp,
              streak: state.streak,
              practicedWords: state.queue.map((q) => q.word).toSet().toList(),
              onContinue: () => Navigator.of(context).pop(),
            );
          }
'''
  );

  file.writeAsStringSync(contents);
}
