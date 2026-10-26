import 'dart:io';

void main() {
  var file = File('lib/ui/widgets/games/character_tracing_widget.dart');
  var contents = file.readAsStringSync();

  if (!contents.contains('app_settings_service.dart')) {
    contents = contents.replaceFirst('import \'package:thajcina/data/database/app_database.dart\';', 'import \'package:thajcina/data/database/app_database.dart\';\nimport \'package:flutter_riverpod/flutter_riverpod.dart\';\nimport \'package:thajcina/services/app_settings_service.dart\';');
  }

  contents = contents.replaceFirst('class CharacterTracingWidget extends StatefulWidget {', 'class CharacterTracingWidget extends ConsumerStatefulWidget {');
  contents = contents.replaceFirst('State<CharacterTracingWidget> createState() => _CharacterTracingWidgetState();', 'ConsumerState<CharacterTracingWidget> createState() => _CharacterTracingWidgetState();');
  contents = contents.replaceFirst('class _CharacterTracingWidgetState extends State<CharacterTracingWidget> {', 'class _CharacterTracingWidgetState extends ConsumerState<CharacterTracingWidget> {');

  contents = contents.replaceFirst(
    '''
        Text(
          'Nakresli znak pre slovo: \${widget.word.th}',
          style: const TextStyle(fontSize: 18, color: Colors.grey),
        ),
''',
    '''
        Text(
          'Nakresli znak pre slovo: \${widget.word.th}',
          style: const TextStyle(fontSize: 18, color: Colors.grey),
        ),
        if (ref.watch(appSettingsStateProvider).valueOrNull?.showPhoneticsInGames ?? true) ...[
          const SizedBox(height: 8),
          Text(
            widget.word.skph.isNotEmpty ? widget.word.skph : widget.word.czph,
            style: const TextStyle(fontSize: 16, color: Colors.grey, fontStyle: FontStyle.italic),
          ),
        ],
'''
  );

  file.writeAsStringSync(contents);
}
