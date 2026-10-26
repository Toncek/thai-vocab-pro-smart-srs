import 'dart:io';

void main() {
  var files = [
    'lib/ui/screens/game_lesson_screen.dart',
    'lib/ui/widgets/games/story_encounter_game.dart',
    'lib/ui/widgets/games/match_pairs_game.dart',
    'lib/ui/widgets/games/sentence_word_bank_game.dart',
    'lib/ui/widgets/games/syllable_lego_game.dart',
    'lib/ui/widgets/games/character_tracing_widget.dart',
    'lib/ui/widgets/games/word_intro_card.dart',
  ];

  for (var path in files) {
    var file = File(path);
    if (file.existsSync()) {
      var contents = file.readAsStringSync();
      contents = contents.replaceAll('.valueOrNull?', '.value?');
      file.writeAsStringSync(contents);
    }
  }
}
