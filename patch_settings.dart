import 'dart:io';

void main() {
  var file = File('lib/services/app_settings_service.dart');
  var contents = file.readAsStringSync();

  contents = contents.replaceFirst(
    'final bool autoPlayThaiOnReveal;',
    'final bool autoPlayThaiOnReveal;\n  final bool showPhoneticsInGames;'
  );

  contents = contents.replaceFirst(
    'required this.autoPlayThaiOnReveal,\n    required this.reverseCardDirection,',
    'required this.autoPlayThaiOnReveal,\n    required this.reverseCardDirection,\n    required this.showPhoneticsInGames,'
  );

  contents = contents.replaceFirst(
    'bool? autoPlayThaiOnReveal,\n    bool? reverseCardDirection,',
    'bool? autoPlayThaiOnReveal,\n    bool? reverseCardDirection,\n    bool? showPhoneticsInGames,'
  );

  contents = contents.replaceFirst(
    'autoPlayThaiOnReveal: autoPlayThaiOnReveal ?? this.autoPlayThaiOnReveal,\n      reverseCardDirection: reverseCardDirection ?? this.reverseCardDirection,',
    'autoPlayThaiOnReveal: autoPlayThaiOnReveal ?? this.autoPlayThaiOnReveal,\n      reverseCardDirection: reverseCardDirection ?? this.reverseCardDirection,\n      showPhoneticsInGames: showPhoneticsInGames ?? this.showPhoneticsInGames,'
  );

  contents = contents.replaceFirst(
    'static const _reverseCardDirectionKey = \'reverse_card_direction\';',
    'static const _reverseCardDirectionKey = \'reverse_card_direction\';\n  static const _showPhoneticsKey = \'show_phonetics_in_games\';'
  );

  contents = contents.replaceFirst(
    'final reverseCardDir = prefs.getBool(_reverseCardDirectionKey) ?? false;',
    'final reverseCardDir = prefs.getBool(_reverseCardDirectionKey) ?? false;\n    final showPhonetics = prefs.getBool(_showPhoneticsKey) ?? true;'
  );

  contents = contents.replaceFirst(
    'autoPlayThaiOnReveal: autoPlay,\n      reverseCardDirection: reverseCardDir,',
    'autoPlayThaiOnReveal: autoPlay,\n      reverseCardDirection: reverseCardDir,\n      showPhoneticsInGames: showPhonetics,'
  );

  contents = contents + '''

  Future<void> setShowPhoneticsInGames(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_showPhoneticsKey, value);
    final currentState = state.value;
    if (currentState != null) {
      state = AsyncData(currentState.copyWith(showPhoneticsInGames: value));
    }
  }
''';

  file.writeAsStringSync(contents);
}
