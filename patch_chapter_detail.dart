import 'dart:io';

void main() {
  var file = File('lib/ui/screens/chapter_detail_screen.dart');
  var contents = file.readAsStringSync();

  // Make sure GameLessonScreen is imported
  if (!contents.contains('game_lesson_screen.dart')) {
    contents = contents.replaceFirst('import \'package:thajcina/ui/screens/study_screen.dart\';', 'import \'package:thajcina/ui/screens/study_screen.dart\';\nimport \'package:thajcina/ui/screens/game_lesson_screen.dart\';');
  }

  contents = contents.replaceFirst(
    '''
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ScriptStudyScreen(module: matchingModule),
                    ),
                  );
                },
                icon: const Icon(Icons.draw),
                label: const Text('Písmo a čítanie'),
              ),
''',
    '''
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => GameLessonScreen(chapterId: widget.chapterId, nodeIndex: 0),
                    ),
                  );
                },
                icon: const Icon(Icons.draw),
                label: const Text('Písmo a čítanie'),
              ),
'''
  );

  file.writeAsStringSync(contents);
}
