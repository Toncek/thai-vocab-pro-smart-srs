import 'dart:io';

void main() {
  var file = File('lib/ui/screens/tabs/adventure_map_tab.dart');
  var contents = file.readAsStringSync();

  contents = contents.replaceFirst(
    '''
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 16.0),
                          child: Row(
                            children: [
                              const Icon(Icons.local_fire_department, color: Colors.orange),
                              const SizedBox(width: 4),
                              Text(
                                '\$streak',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
''',
    '''
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(left: 16.0),
                          child: Text(
                            '🇹🇭 Thajčina',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 16.0),
                          child: Row(
                            children: [
                              const Icon(Icons.emoji_events, color: Colors.amber),
                              const SizedBox(width: 4),
                              const Text(
                                '0',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber,
                                ),
                              ),
                              const SizedBox(width: 16),
                              const Icon(Icons.local_fire_department, color: Colors.orange),
                              const SizedBox(width: 4),
                              Text(
                                '\$streak',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
'''
  );

  file.writeAsStringSync(contents);
}
