import 'dart:io';

void main() {
  var file = File('lib/ui/screens/tabs/adventure_map_tab.dart');
  var contents = file.readAsStringSync();

  contents = contents.replaceFirst(
    '''
                // Path of 3 stepping stones
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _SteppingStone(
                      icon: Icons.auto_stories,
                      label: "Písmo & Slabiky",
                      onTap: () => _launchGame(context, 0),
                      stoneColor: Colors.blue.shade400,
                    ),
                    _SteppingStone(
                      icon: Icons.explore,
                      label: "Slovíčka Hrou",
                      onTap: () => _launchGame(context, 1),
                      stoneColor: Colors.purple.shade400,
                      offsetY: 20, // winding effect
                    ),
                    _SteppingStone(
                      icon: Icons.forum,
                      label: "Rozhovor & Posluch",
                      onTap: () => _launchGame(context, 2),
                      stoneColor: Colors.teal.shade400,
                    ),
                  ],
                ),
''',
    '''
                // Path of 4 stepping stones
                Center(
                  child: Column(
                    children: [
                      _SteppingStone(
                        icon: Icons.menu_book_rounded,
                        label: "Nové slovíčka\\n& Výslovnosť",
                        onTap: () => _launchGame(context, 0),
                        stoneColor: Colors.blue.shade400,
                        offsetX: -40,
                      ),
                      const SizedBox(height: 20),
                      _SteppingStone(
                        icon: Icons.extension,
                        label: "Písmo\\n& Slabiky",
                        onTap: () => _launchGame(context, 1),
                        stoneColor: Colors.purple.shade400,
                        offsetX: 0,
                      ),
                      const SizedBox(height: 20),
                      _SteppingStone(
                        icon: Icons.edit_rounded,
                        label: "Písanie\\n& Stavba viet",
                        onTap: () => _launchGame(context, 2),
                        stoneColor: Colors.orange.shade400,
                        offsetX: 40,
                      ),
                      const SizedBox(height: 20),
                      _SteppingStone(
                        icon: Icons.headphones,
                        label: "Posluch\\n& Opakovanie",
                        onTap: () => _launchGame(context, 3),
                        stoneColor: Colors.teal.shade400,
                        offsetX: 0,
                      ),
                    ],
                  ),
                ),
'''
  );

  contents = contents.replaceFirst(
    '''
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final double offsetY;
  final Color stoneColor;

  const _SteppingStone({
    required this.icon,
    required this.label,
    required this.onTap,
    this.offsetY = 0,
    required this.stoneColor,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(0, offsetY),
      child: Column(
        children: [
''',
    '''
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final double offsetX;
  final Color stoneColor;

  const _SteppingStone({
    required this.icon,
    required this.label,
    required this.onTap,
    this.offsetX = 0,
    required this.stoneColor,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(offsetX, 0),
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.emoji_events, size: 16, color: Colors.amber.shade300),
              Icon(Icons.emoji_events, size: 20, color: Colors.grey.shade300),
              Icon(Icons.emoji_events, size: 16, color: Colors.grey.shade300),
            ],
          ),
          const SizedBox(height: 4),
'''
  );

  file.writeAsStringSync(contents);
}
