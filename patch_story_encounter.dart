import 'dart:io';

void main() {
  var file = File('lib/ui/widgets/games/story_encounter_game.dart');
  var contents = file.readAsStringSync();

  if (!contents.contains('app_settings_service.dart')) {
    contents = contents.replaceFirst('import \'package:thajcina/services/tts_service.dart\';', 'import \'package:thajcina/services/tts_service.dart\';\nimport \'package:thajcina/services/app_settings_service.dart\';');
  }

  contents = contents.replaceFirst(
    '''
                if (_showHint || widget.word.chapterId <= 15) ...[
                  const SizedBox(height: 8),
                  Text(
                    widget.word.skph.isNotEmpty ? widget.word.skph : widget.word.czph,
                    style: const TextStyle(fontSize: 18, color: Colors.grey, fontStyle: FontStyle.italic),
                  ),
                ] else ...[
                  TextButton(
                    onPressed: () => setState(() => _showHint = true),
                    child: const Text('Zobraziť nápovedu'),
                  ),
                ]
''',
    '''
                if (ref.watch(appSettingsStateProvider).valueOrNull?.showPhoneticsInGames ?? true) ...[
                  const SizedBox(height: 8),
                  Text(
                    widget.word.skph.isNotEmpty ? widget.word.skph : widget.word.czph,
                    style: const TextStyle(fontSize: 18, color: Colors.grey, fontStyle: FontStyle.italic),
                  ),
                ] else if (_showHint || widget.word.chapterId <= 15) ...[
                  const SizedBox(height: 8),
                  Text(
                    widget.word.skph.isNotEmpty ? widget.word.skph : widget.word.czph,
                    style: const TextStyle(fontSize: 18, color: Colors.grey, fontStyle: FontStyle.italic),
                  ),
                ] else ...[
                  TextButton(
                    onPressed: () => setState(() => _showHint = true),
                    child: const Text('Zobraziť nápovedu'),
                  ),
                ]
'''
  );

  file.writeAsStringSync(contents);
}
