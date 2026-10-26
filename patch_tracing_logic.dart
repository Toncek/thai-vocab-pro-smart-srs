import 'dart:io';

void main() {
  var file = File('lib/ui/widgets/games/character_tracing_widget.dart');
  var contents = file.readAsStringSync();

  // Add tts import if missing
  if (!contents.contains('tts_service.dart')) {
    contents = contents.replaceFirst(
      'import \'package:thajcina/services/app_settings_service.dart\';',
      'import \'package:thajcina/services/app_settings_service.dart\';\nimport \'package:thajcina/services/tts_service.dart\';'
    );
  }

  // Local position change
  contents = contents.replaceFirst(
    '''
              onPanUpdate: (details) {
                setState(() {
                  RenderBox renderBox = context.findRenderObject() as RenderBox;
                  _points.add(renderBox.globalToLocal(details.globalPosition));
                });
              },
''',
    '''
              onPanUpdate: (details) {
                setState(() {
                  final localPos = details.localPosition;
                  if (localPos.dx >= 0 && localPos.dx <= 300 && localPos.dy >= 0 && localPos.dy <= 300) {
                    _points.add(localPos);
                  }
                });
              },
'''
  );

  // Top UI for speaker, success state
  contents = contents.replaceFirst(
    'class _CharacterTracingWidgetState extends ConsumerState<CharacterTracingWidget> {',
    'class _CharacterTracingWidgetState extends ConsumerState<CharacterTracingWidget> {\n  bool _isSuccess = false;'
  );

  contents = contents.replaceFirst(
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
''',
    '''
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Column(
              children: [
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
              ],
            ),
            const SizedBox(width: 16),
            IconButton(
              icon: const Icon(Icons.volume_up, color: Colors.blue),
              onPressed: () {
                ref.read(ttsServiceProvider).speak(widget.word.th);
              },
            ),
          ],
        ),
'''
  );

  contents = contents.replaceFirst(
    '''
            ElevatedButton(
              onPressed: () {
                if (widget.word.th.isNotEmpty && _currentCharIndex < widget.word.th.length - 1) {
                  setState(() {
                    _currentCharIndex++;
                    _points.clear();
                  });
                } else {
                  widget.onAnswer(_points.where((p) => p != null).length > 10);
                }
              },
              child: Text(_currentCharIndex < widget.word.th.length - 1 ? 'Ďalší znak' : 'Hotovo'),
            ),
''',
    '''
            ElevatedButton(
              onPressed: () {
                if (_points.where((p) => p != null).length <= 10) {
                  widget.onAnswer(false);
                  return;
                }
                if (widget.word.th.isNotEmpty && _currentCharIndex < widget.word.th.length - 1) {
                  setState(() {
                    _currentCharIndex++;
                    _points.clear();
                  });
                } else {
                  setState(() => _isSuccess = true);
                  ref.read(ttsServiceProvider).speak(widget.word.th);
                  Future.delayed(const Duration(seconds: 1), () {
                    widget.onAnswer(true);
                  });
                }
              },
              child: Text(_currentCharIndex < widget.word.th.length - 1 ? 'Ďalší znak' : 'Hotovo'),
            ),
          ],
        ),
        if (_isSuccess) ...[
          const SizedBox(height: 16),
          const Icon(Icons.check_circle, color: Colors.green, size: 48),
        ],
'''
  );

  file.writeAsStringSync(contents);
}
