import 'dart:io';

void main() {
  var file = File('lib/ui/widgets/games/syllable_lego_game.dart');
  var contents = file.readAsStringSync();

  if (!contents.contains('app_settings_service.dart')) {
    contents = contents.replaceFirst('import \'package:thajcina/data/models/syllable_breakdown.dart\';', 'import \'package:thajcina/data/models/syllable_breakdown.dart\';\nimport \'package:flutter_riverpod/flutter_riverpod.dart\';\nimport \'package:thajcina/services/app_settings_service.dart\';');
  }

  contents = contents.replaceFirst('class SyllableLegoGame extends StatefulWidget {', 'class SyllableLegoGame extends ConsumerStatefulWidget {');
  contents = contents.replaceFirst('State<SyllableLegoGame> createState() => _SyllableLegoGameState();', 'ConsumerState<SyllableLegoGame> createState() => _SyllableLegoGameState();');
  contents = contents.replaceFirst('class _SyllableLegoGameState extends State<SyllableLegoGame> {', 'class _SyllableLegoGameState extends ConsumerState<SyllableLegoGame> {');

  contents = contents.replaceFirst(
    '''
        Text('Ako sa píše: \${widget.word.sk.isNotEmpty ? widget.word.sk : widget.word.cz} (\${widget.word.czph})?',
            style: const TextStyle(fontSize: 18, color: Colors.grey)),
''',
    '''
        Text('Ako sa píše: \${widget.word.sk.isNotEmpty ? widget.word.sk : widget.word.cz}?',
            style: const TextStyle(fontSize: 18, color: Colors.grey)),
        if (ref.watch(appSettingsStateProvider).valueOrNull?.showPhoneticsInGames ?? true)
          Text('(\${widget.word.czph})', style: const TextStyle(fontSize: 16, color: Colors.grey, fontStyle: FontStyle.italic)),
'''
  );

  file.writeAsStringSync(contents);
}
