import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/services/script_curriculum_service.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/data/models/script_element.dart';
import 'package:thajcina/ui/widgets/character_tracing_widget.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'dart:math';

final scriptCurriculumProvider = Provider((ref) => ScriptCurriculumService());

class AlphabetStudioTabWidget extends ConsumerStatefulWidget {
  const AlphabetStudioTabWidget({super.key});

  @override
  ConsumerState<AlphabetStudioTabWidget> createState() =>
      _AlphabetStudioTabWidgetState();
}

class _AlphabetStudioTabWidgetState extends ConsumerState<AlphabetStudioTabWidget>
    with SingleTickerProviderStateMixin {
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

  ScriptConsonant _mapToConsonant(Map<String, String> data) {
    return ScriptConsonant(
      char: data['char'] ?? '',
      name: data['name'] ?? '',
      meaning: '',
      consonantClass: data['class'] ?? '',
      initial: data['initialSound'] ?? '',
      finalSound: data['finalSound'] ?? '',
      hint: data['tip'] ?? '',
      explanation: data['tip'] ?? '',
      freq: 0,
    );
  }

  void _showConsonantBottomSheet(Map<String, String> data) {
    ref.read(ttsServiceProvider).speak(data['char'] ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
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
              Text(
                data['name'] ?? '',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _InfoChip(label: 'Trieda', value: data['class'] ?? ''),
                  _InfoChip(label: 'Začiatok', value: data['initialSound'] ?? ''),
                  _InfoChip(label: 'Koniec', value: data['finalSound'] ?? ''),
                ],
              ),
              const SizedBox(height: 16),
              Text(data['tip'] ?? '', style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 32),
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
          ),
        );
      },
    );
  }

  void _showVowelBottomSheet(Map<String, String> data) {
    ref.read(ttsServiceProvider).speak(data['char'] ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.6,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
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
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _InfoChip(label: 'Výslovnosť', value: data['phonetic'] ?? ''),
                  _InfoChip(label: 'Dĺžka', value: data['length'] ?? ''),
                  _InfoChip(label: 'Pozícia', value: data['position'] ?? ''),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final curriculum = ref.watch(scriptCurriculumProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Abeceda & Písanie'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: context.themePrimary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: context.themePrimary,
          tabs: const [
            Tab(text: 'Spoluhlásky (44)'),
            Tab(text: 'Samohlásky (32)'),
            Tab(text: 'Tréning'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Consonants Tab
          GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.8,
            ),
            itemCount: curriculum.consonants.length,
            itemBuilder: (context, index) {
              final cons = curriculum.consonants[index];
              return InkWell(
                onTap: () => _showConsonantBottomSheet(cons),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 2))],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(cons['char']!, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('${cons['initialSound']} \u2192 ${cons['finalSound']}', style: const TextStyle(fontSize: 12)),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(
                          color: _getClassColor(cons['class']!),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          cons['class']!,
                          style: const TextStyle(fontSize: 10, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // Vowels Tab
          GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: curriculum.vowels.length,
            itemBuilder: (context, index) {
              final vow = curriculum.vowels[index];
              return InkWell(
                onTap: () => _showVowelBottomSheet(vow),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 2))],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(vow['char']!, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(vow['phonetic']!, style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              );
            },
          ),

          // Tracing Training Tab
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Vyber si náhodný znak na precvičenie', style: TextStyle(fontSize: 16)),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  icon: const Icon(Icons.shuffle),
                  label: const Text('Náhodný znak'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    textStyle: const TextStyle(fontSize: 18),
                  ),
                  onPressed: () {
                    final random = Random();
                    final cons = curriculum.consonants[random.nextInt(curriculum.consonants.length)];
                    _showConsonantBottomSheet(cons);
                  },
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Color _getClassColor(String c) {
    if (c == 'stredná') return Colors.green;
    if (c == 'vysoká') return Colors.red;
    return Colors.blue;
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final String value;

  const _InfoChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
