import 'dart:io';

void main() {
  var file = File('lib/ui/screens/game_lesson_screen.dart');
  var contents = file.readAsStringSync();

  if (!contents.contains('app_settings_service.dart')) {
    contents = contents.replaceFirst('import \'package:thajcina/ui/view_models/game_lesson_view_model.dart\';', 'import \'package:thajcina/ui/view_models/game_lesson_view_model.dart\';\nimport \'package:thajcina/services/app_settings_service.dart\';');
  }

  contents = contents.replaceFirst(
    '''
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.grey),
          onPressed: () => Navigator.of(context).pop(),
        ),
''',
    '''
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.grey),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: Icon(
              ref.watch(appSettingsStateProvider).valueOrNull?.showPhoneticsInGames ?? true
                  ? Icons.translate
                  : Icons.g_translate,
              color: Colors.grey,
            ),
            onPressed: () {
              final current = ref.read(appSettingsStateProvider).valueOrNull?.showPhoneticsInGames ?? true;
              ref.read(appSettingsStateProvider.notifier).setShowPhoneticsInGames(!current);
            },
          ),
        ],
'''
  );

  file.writeAsStringSync(contents);
}
