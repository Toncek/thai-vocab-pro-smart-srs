import 'dart:io';

void main() {
  var file = File('lib/ui/widgets/games/sentence_word_bank_game.dart');
  var contents = file.readAsStringSync();

  if (!contents.contains('app_settings_service.dart')) {
    contents = contents.replaceFirst('import \'package:thajcina/data/models/word_extension.dart\';', 'import \'package:thajcina/data/models/word_extension.dart\';\nimport \'package:flutter_riverpod/flutter_riverpod.dart\';\nimport \'package:thajcina/services/app_settings_service.dart\';');
  }

  contents = contents.replaceFirst('class SentenceWordBankGame extends StatefulWidget {', 'class SentenceWordBankGame extends ConsumerStatefulWidget {');
  contents = contents.replaceFirst('State<SentenceWordBankGame> createState() => _SentenceWordBankGameState();', 'ConsumerState<SentenceWordBankGame> createState() => _SentenceWordBankGameState();');
  contents = contents.replaceFirst('class _SentenceWordBankGameState extends State<SentenceWordBankGame> {', 'class _SentenceWordBankGameState extends ConsumerState<SentenceWordBankGame> {');

  contents = contents.replaceFirst(
    '''
  void _setupGame() {
''',
    '''
  String _getPhonetic(String thaiWord) {
    if (widget.word.parsedSyllables.isNotEmpty) {
      try {
        return widget.word.parsedSyllables.firstWhere((s) => s.rawSyllable == thaiWord).transcribedSyllable;
      } catch (_) {}
    }

    try {
      final w = widget.chapterWords.firstWhere((w) {
        if (w.parsedSyllables.isNotEmpty) return w.parsedSyllables.first.rawSyllable == thaiWord;
        if (w.th.contains(' ')) return w.th.split(' ').first == thaiWord;
        return w.th == thaiWord;
      });
      if (w.parsedSyllables.isNotEmpty) return w.parsedSyllables.first.transcribedSyllable;
      return w.skph.isNotEmpty ? w.skph : w.czph;
    } catch (_) {}
    return '';
  }

  void _setupGame() {
'''
  );

  contents = contents.replaceFirst(
    '''
            children: _selectedWords.map((word) {
              return ActionChip(
                label: Text(word, style: const TextStyle(fontSize: 18)),
''',
    '''
            children: _selectedWords.map((word) {
              final showPhonetics = ref.watch(appSettingsStateProvider).valueOrNull?.showPhoneticsInGames ?? true;
              return ActionChip(
                label: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(word, style: const TextStyle(fontSize: 18)),
                    if (showPhonetics)
                      Text(_getPhonetic(word), style: const TextStyle(fontSize: 10, color: Colors.grey)),
                  ],
                ),
'''
  );

  contents = contents.replaceFirst(
    '''
          children: _availableWords.map((word) {
            return ActionChip(
              label: Text(word, style: const TextStyle(fontSize: 18)),
''',
    '''
          children: _availableWords.map((word) {
            final showPhonetics = ref.watch(appSettingsStateProvider).valueOrNull?.showPhoneticsInGames ?? true;
            return ActionChip(
              label: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(word, style: const TextStyle(fontSize: 18)),
                  if (showPhonetics)
                    Text(_getPhonetic(word), style: const TextStyle(fontSize: 10, color: Colors.grey)),
                ],
              ),
'''
  );

  file.writeAsStringSync(contents);
}
