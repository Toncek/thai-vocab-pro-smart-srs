import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/services/script_curriculum_service.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/ui/widgets/games/character_tracing_widget.dart';

class AlphabetStudioTabWidget extends ConsumerStatefulWidget {
  const AlphabetStudioTabWidget({super.key});

  @override
  ConsumerState<AlphabetStudioTabWidget> createState() => _AlphabetStudioTabWidgetState();
}

class _AlphabetStudioTabWidgetState extends ConsumerState<AlphabetStudioTabWidget> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _playTTS(String text) {
    ref.read(ttsServiceProvider).speak(text);
  }

  void _showCharacterDetails(BuildContext context, dynamic charData) {
    _playTTS(charData.char);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _CharacterDetailSheet(
          charData: charData,
          onPlayTts: () => _playTTS(charData.char),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: _tabController,
          labelColor: Colors.blue.shade800,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.blue,
          tabs: const [
            Tab(text: 'Spoluhlásky (44)'),
            Tab(text: 'Samohlásky (32)'),
            Tab(text: 'Tréning Písania'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildConsonantsGrid(),
              _buildVowelsGrid(),
              _buildTracingStudio(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConsonantsGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.8,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: ScriptCurriculumService.consonants.length,
      itemBuilder: (context, index) {
        final c = ScriptCurriculumService.consonants[index];
        return InkWell(
          onTap: () => _showCharacterDetails(context, c),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(c.char, style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, height: 1.0)),
                const SizedBox(height: 8),
                Text('${c.initialSound} -> ${c.finalSound}', style: const TextStyle(fontSize: 14, color: Colors.grey)),
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getClassColor(c.consonantClass).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(c.consonantClass, style: TextStyle(fontSize: 10, color: _getClassColor(c.consonantClass))),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getClassColor(String cClass) {
    if (cClass == 'vysoká') return Colors.red;
    if (cClass == 'stredná') return Colors.green;
    return Colors.blue;
  }

  Widget _buildVowelsGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.8,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: ScriptCurriculumService.vowels.length,
      itemBuilder: (context, index) {
        final v = ScriptCurriculumService.vowels[index];
        return InkWell(
          onTap: () => _showCharacterDetails(context, v),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(v.char, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, height: 1.0)),
                const SizedBox(height: 12),
                Text(v.phonetic, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text(v.position, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTracingStudio() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Voľný tréning písania', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              final randomConsonant = ScriptCurriculumService.consonants[
                DateTime.now().millisecond % ScriptCurriculumService.consonants.length
              ];
              _showCharacterDetails(context, randomConsonant);
            },
            icon: const Icon(Icons.shuffle),
            label: const Text('Náhodný znak'),
          ),
        ],
      ),
    );
  }
}

class _CharacterDetailSheet extends StatelessWidget {
  final dynamic charData;
  final VoidCallback onPlayTts;

  const _CharacterDetailSheet({required this.charData, required this.onPlayTts});

  @override
  Widget build(BuildContext context) {
    final bool isConsonant = charData is ThaiConsonant;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: onPlayTts,
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        charData.char,
                        style: const TextStyle(fontSize: 80, fontWeight: FontWeight.bold, height: 1.0, color: Colors.blue),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isConsonant ? charData.name : charData.phonetic,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  if (isConsonant) ...[
                    Text('Trieda: ${charData.consonantClass}', style: const TextStyle(fontSize: 16, color: Colors.grey)),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStatBox('Začiatočná', charData.initialSound),
                        _buildStatBox('Koncová', charData.finalSound),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text('Pomôcka: ${charData.tip}', style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic)),
                  ] else ...[
                    Text('Dĺžka: ${charData.length}', style: const TextStyle(fontSize: 16, color: Colors.grey)),
                    Text('Pozícia: ${charData.position}', style: const TextStyle(fontSize: 16, color: Colors.grey)),
                  ],
                  const SizedBox(height: 32),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Tracing Widget
                  SizedBox(
                    height: 400,
                    child: CharacterTracingWidget(
                      word: Word(id: 0, chapterId: 0, cz: '', sk: '', th: charData.char, czph: '', skph: '', syllablesJson: null),
                      onAnswer: (_) {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
