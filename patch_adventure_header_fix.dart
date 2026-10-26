import 'dart:io';

void main() {
  var file = File('lib/ui/screens/tabs/adventure_map_tab.dart');
  var contents = file.readAsStringSync();

  if (!contents.contains('about_screen.dart')) {
    contents = contents.replaceFirst('import \'package:thajcina/ui/widgets/world_scenery_painter.dart\';', 'import \'package:thajcina/ui/widgets/world_scenery_painter.dart\';\nimport \'package:thajcina/ui/screens/about_screen.dart\';');
  }

  contents = contents.replaceFirst(
    '''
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
''',
    '''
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
'''
  );

  contents = contents.replaceFirst(
    '''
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
                              Text(
                                '\$streak',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange,
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: const Icon(Icons.settings, color: Colors.grey),
                                onPressed: () {
                                  Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen()));
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
'''
  );

  file.writeAsStringSync(contents);
}
