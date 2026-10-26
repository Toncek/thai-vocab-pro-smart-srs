import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';
import 'package:thajcina/data/models/chapter_with_stats.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/ui/screens/game_lesson_screen.dart';
import 'package:thajcina/ui/widgets/kamzik_mascot_widget.dart';
import 'package:thajcina/ui/widgets/world_scenery_painter.dart';

class AdventureMapTabWidget extends ConsumerWidget {
  const AdventureMapTabWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chaptersAsync = ref.watch(homeChaptersProvider);
    final streakAsync = ref.watch(streakProvider);
    final streak = streakAsync.value ?? 0;

    return chaptersAsync.when(
      data: (chapters) {
        if (chapters.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Nenašli sa žiadne lekcie.'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    ref.read(vocabRepositoryProvider).initializeFromAssets();
                  },
                  child: const Text('Skúsiť znova'),
                ),
              ],
            ),
          );
        }

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 48, bottom: 16),
                child: Column(
                  children: [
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
                                '$streak',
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
                    const KamzikMascotWidget(
                      state: MascotState.idle,
                      speechText: 'Kam skočíme dnes? Vyber si políčko!',
                    ),
                  ],
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final item = chapters[index];
                  return _AdventureChapterNode(item: item, ref: ref);
                },
                childCount: chapters.length,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, st) => Center(child: Text('Chyba: $err')),
    );
  }
}

class _AdventureChapterNode extends StatelessWidget {
  final ChapterWithStats item;
  final WidgetRef ref;

  const _AdventureChapterNode({required this.item, required this.ref});

  void _launchGame(BuildContext context, int nodeIndex) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameLessonScreen(
          chapterId: item.chapter.id,
          nodeIndex: nodeIndex,
        ),
      ),
    );
    ref.invalidate(homeChaptersProvider);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: CustomPaint(
          painter: WorldSceneryPainter(chapterId: item.chapter.id),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black45,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${item.chapter.id}. ${item.chapter.name}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white70,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${item.learnedCount}/${item.totalCount} naučené',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 24),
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
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SteppingStone extends StatelessWidget {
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
          GestureDetector(
            onTap: onTap,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: stoneColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 4))
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 30),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white70,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              label,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
