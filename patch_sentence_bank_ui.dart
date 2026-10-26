import 'dart:io';

void main() {
  var file = File('lib/ui/widgets/games/sentence_word_bank_game.dart');
  var contents = file.readAsStringSync();

  if (!contents.contains('tts_service.dart')) {
    contents = contents.replaceFirst('import \'package:thajcina/services/app_settings_service.dart\';', 'import \'package:thajcina/services/app_settings_service.dart\';\nimport \'package:thajcina/services/tts_service.dart\';');
  }

  contents = contents.replaceFirst(
    '''
          child: Row(
            children: [
              const Icon(Icons.person, size: 40, color: Colors.blue),
              const SizedBox(width: 16),
              Expanded(child: Text(localText, style: const TextStyle(fontSize: 18))),
            ],
          ),
''',
    '''
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.person, size: 40, color: Colors.blue),
                  const SizedBox(width: 16),
                  Expanded(child: Text(localText, style: const TextStyle(fontSize: 18))),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.volume_up, color: Colors.blue),
                    onPressed: () => ref.read(ttsServiceProvider).speak(widget.word.th),
                  ),
                  const SizedBox(width: 16),
                  IconButton(
                    icon: const Icon(Icons.pest_control_rodent, color: Colors.green),
                    onPressed: () => ref.read(ttsServiceProvider).speak(widget.word.th, rate: 0.2),
                  ),
                ],
              ),
            ],
          ),
'''
  );

  contents = contents.replaceFirst(
    '''
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 80),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.grey.shade400, width: 2)),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _selectedWords.map((word) {
''',
    '''
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 80),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid, width: 2),
          ),
          child: _selectedWords.isEmpty
              ? const Center(child: Text('_ _ _', style: TextStyle(fontSize: 24, color: Colors.grey, fontWeight: FontWeight.bold)))
              : Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: _selectedWords.map((word) {
'''
  );

  file.writeAsStringSync(contents);
}
