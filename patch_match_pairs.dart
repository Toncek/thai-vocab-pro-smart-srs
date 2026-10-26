import 'dart:io';

void main() {
  var file = File('lib/ui/widgets/games/match_pairs_game.dart');
  var contents = file.readAsStringSync();

  if (!contents.contains('app_settings_service.dart')) {
    contents = contents.replaceFirst('import \'package:thajcina/data/database/app_database.dart\';', 'import \'package:thajcina/data/database/app_database.dart\';\nimport \'package:flutter_riverpod/flutter_riverpod.dart\';\nimport \'package:thajcina/services/app_settings_service.dart\';');
  }

  contents = contents.replaceFirst(
    'class MatchPairsGame extends StatefulWidget {',
    'class MatchPairsGame extends ConsumerStatefulWidget {'
  );

  contents = contents.replaceFirst(
    'State<MatchPairsGame> createState() => _MatchPairsGameState();',
    'ConsumerState<MatchPairsGame> createState() => _MatchPairsGameState();'
  );

  contents = contents.replaceFirst(
    'class _MatchPairsGameState extends State<MatchPairsGame> {',
    'class _MatchPairsGameState extends ConsumerState<MatchPairsGame> {'
  );

  contents = contents.replaceFirst(
    '''
        child: Text(
          text,
          style: TextStyle(
            fontSize: isThai ? 24 : 16,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.blue.shade800 : Colors.black87,
          ),
          textAlign: TextAlign.center,
        ),
''',
    '''
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              text,
              style: TextStyle(
                fontSize: isThai ? 24 : 16,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.blue.shade800 : Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            if (isThai && (ref.watch(appSettingsStateProvider).valueOrNull?.showPhoneticsInGames ?? true)) ...[
              const SizedBox(height: 2),
              Text(
                _getPhonetic(text),
                style: TextStyle(
                  fontSize: 12,
                  color: isSelected ? Colors.blue.shade600 : Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
'''
  );

  contents = contents.replaceFirst(
    '''
  Widget _buildCard(String text, bool isSelected, bool isThai) {
''',
    '''
  String _getPhonetic(String thaiText) {
    if (thaiText == widget.word.th) return widget.word.skph.isNotEmpty ? widget.word.skph : widget.word.czph;
    try {
      final w = widget.chapterWords.firstWhere((w) => w.th == thaiText);
      return w.skph.isNotEmpty ? w.skph : w.czph;
    } catch (_) {
      return '';
    }
  }

  Widget _buildCard(String text, bool isSelected, bool isThai) {
'''
  );

  file.writeAsStringSync(contents);
}
