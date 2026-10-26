import 'dart:io';

void main() {
  var file = File('lib/ui/widgets/games/match_pairs_game.dart');
  var contents = file.readAsStringSync();

  contents = contents.replaceFirst(
    '''
  void _onThaiSelected(String text) {
    if (_matchedPairs.contains(text)) return;
    setState(() {
      _selectedThai = text;
      _checkMatch();
    });
  }
''',
    '''
  void _onThaiSelected(String text) {
    if (_matchedPairs.contains(text)) return;
    ref.read(ttsServiceProvider).speak(text);
    setState(() {
      _selectedThai = text;
      _checkMatch();
    });
  }
'''
  );

  if (!contents.contains('tts_service.dart')) {
    contents = contents.replaceFirst('import \'package:thajcina/services/app_settings_service.dart\';', 'import \'package:thajcina/services/app_settings_service.dart\';\nimport \'package:thajcina/services/tts_service.dart\';');
  }

  // we only answer once all pairs are matched. don't fail immediately on mismatch.
  contents = contents.replaceFirst(
    '''
      if (isMatch) {
        _matchedPairs.add(_selectedThai!);
        _matchedPairs.add(_selectedLocal!);
        _selectedThai = null;
        _selectedLocal = null;

        if (_matchedPairs.length == 10) {
          Future.delayed(const Duration(milliseconds: 500), () {
            widget.onAnswer(_mistakes == 0);
          });
        }
      } else {
        _mistakes++;
        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted) {
            setState(() {
              _selectedThai = null;
              _selectedLocal = null;
            });
          }
        });
      }
''',
    '''
      if (isMatch) {
        _matchedPairs.add(_selectedThai!);
        _matchedPairs.add(_selectedLocal!);
        _selectedThai = null;
        _selectedLocal = null;

        if (_matchedPairs.length == 10) {
          Future.delayed(const Duration(milliseconds: 500), () {
            widget.onAnswer(true); // Don't fail the user, let them complete it.
          });
        }
      } else {
        _mistakes++;
        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted) {
            setState(() {
              _selectedThai = null;
              _selectedLocal = null;
            });
          }
        });
      }
'''
  );

  file.writeAsStringSync(contents);
}
