import 'dart:io';

void main() {
  var file = File('lib/ui/widgets/games/character_tracing_widget.dart');
  var contents = file.readAsStringSync();

  contents = contents.replaceFirst(
    '''
        if (_isSuccess) ...[
          const SizedBox(height: 16),
          const Icon(Icons.check_circle, color: Colors.green, size: 48),
        ],
          ],
        ),
        const Spacer(),
      ],
    );
  }
}
''',
    '''
        if (_isSuccess) ...[
          const SizedBox(height: 16),
          const Icon(Icons.check_circle, color: Colors.green, size: 48),
        ],
        const Spacer(),
      ],
    );
  }
}
'''
  );

  file.writeAsStringSync(contents);
}
