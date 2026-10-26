import 'dart:io';

void main() {
  var file = File('lib/ui/screens/tabs/adventure_map_tab.dart');
  var contents = file.readAsStringSync();

  contents = contents.replaceFirst('import \'package:thajcina/ui/screens/about_screen.dart\';', 'import \'package:thajcina/ui/screens/about_screen.dart\' hide MascotState;');

  file.writeAsStringSync(contents);
}
