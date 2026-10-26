import 'dart:io';

void main() {
  var file = File('lib/ui/screens/tabs/alphabet_studio_tab.dart');
  var contents = file.readAsStringSync();

  contents = contents.replaceFirst(
    '''
              Text(
                data['char'] ?? '',
                style: const TextStyle(fontSize: 80, fontWeight: FontWeight.bold),
              ),
''',
    '''
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    data['char'] ?? '',
                    style: const TextStyle(fontSize: 80, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.volume_up, size: 40, color: Colors.blue),
                    onPressed: () {
                      ref.read(ttsServiceProvider).speak(data['char'] ?? '');
                    },
                  ),
                ],
              ),
'''
  );

  contents = contents.replaceFirst(
    '''
              Expanded(
                child: CharacterTracingWidget(
                  consonant: _mapToConsonant(data),
                  isGuided: true,
                  onComplete: () {},
                ),
              ),
            ],
''',
    '''
              Expanded(
                child: CharacterTracingWidget(
                  consonant: _mapToConsonant(data),
                  isGuided: true,
                  onComplete: () {},
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                child: const Text('Hotovo'),
              ),
            ],
'''
  );

  // Apply to vowel bottom sheet too
  // Wait, let's target the exact text logic for vowel bottom sheet by searching from the second match.

  var parts = contents.split('void _showVowelBottomSheet');
  if (parts.length > 1) {
    var vowelPart = parts[1];
    vowelPart = vowelPart.replaceFirst(
      '''
              Text(
                data['char'] ?? '',
                style: const TextStyle(fontSize: 80, fontWeight: FontWeight.bold),
              ),
''',
      '''
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    data['char'] ?? '',
                    style: const TextStyle(fontSize: 80, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.volume_up, size: 40, color: Colors.blue),
                    onPressed: () {
                      ref.read(ttsServiceProvider).speak(data['char'] ?? '');
                    },
                  ),
                ],
              ),
'''
    );

    vowelPart = vowelPart.replaceFirst(
      '''
                ],
              ),
            ],
          ),
        );
      },
''',
      '''
                ],
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                child: const Text('Hotovo'),
              ),
            ],
          ),
        );
      },
'''
    );
    contents = parts[0] + 'void _showVowelBottomSheet' + vowelPart;
  }

  file.writeAsStringSync(contents);
}
