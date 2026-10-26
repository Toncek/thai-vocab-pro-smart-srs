import 'dart:io';

void main() {
  var file = File('lib/ui/screens/about_screen.dart');
  var contents = file.readAsStringSync();

  contents = contents.replaceFirst(
    '''
              SwitchListTile(
                title: Text(lang == 'sk' ? 'Automaticky prehrať zvuk' : 'Automaticky přehrát zvuk'),
                subtitle: Text(lang == 'sk' ? 'Pri otočení kartičky' : 'Při otočení kartičky'),
                value: settings.autoPlayThaiOnReveal,
                activeTrackColor: context.themePrimary,
                onChanged: (val) {
                  ref.read(appSettingsStateProvider.notifier).setAutoPlayThaiOnReveal(val);
                },
              ),
''',
    '''
              SwitchListTile(
                title: Text(lang == 'sk' ? 'Automaticky prehrať zvuk' : 'Automaticky přehrát zvuk'),
                subtitle: Text(lang == 'sk' ? 'Pri otočení kartičky' : 'Při otočení kartičky'),
                value: settings.autoPlayThaiOnReveal,
                activeTrackColor: context.themePrimary,
                onChanged: (val) {
                  ref.read(appSettingsStateProvider.notifier).setAutoPlayThaiOnReveal(val);
                },
              ),
              SwitchListTile(
                title: Text(lang == 'sk' ? 'Zobraziť výslovnosť v hrách' : 'Zobrazit výslovnost ve hrách'),
                subtitle: Text(lang == 'sk' ? 'Pomôcka pre začiatočníkov' : 'Pomůcka pro začátečníky'),
                value: settings.showPhoneticsInGames,
                activeTrackColor: context.themePrimary,
                onChanged: (val) {
                  ref.read(appSettingsStateProvider.notifier).setShowPhoneticsInGames(val);
                },
              ),
'''
  );

  file.writeAsStringSync(contents);
}
