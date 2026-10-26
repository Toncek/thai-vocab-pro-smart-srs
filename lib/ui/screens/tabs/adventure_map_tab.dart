import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';
import 'package:thajcina/ui/widgets/kamzik_mascot_widget.dart';
import 'package:thajcina/ui/screens/game_lesson_screen.dart';

class AdventureMapTabWidget extends ConsumerWidget {
  const AdventureMapTabWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chaptersAsync = ref.watch(homeChaptersProvider);
    final streakAsync = ref.watch(streakProvider);

    return chaptersAsync.when(
      data: (chapters) {
        if (chapters.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Žiadne kapitoly na zobrazenie.'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    ref.read(vocabRepositoryProvider).initializeFromAssets();
                  },
                  child: const Text('Znova načítať'),
                ),
              ],
            ),
          );
        }

        final streak = streakAsync.value ?? 0;

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    const KamzikMascotWidget(
                      state: MascotState.idle,
                      speechText: 'Kam skočíme dnes? Vyber si políčko!',
                    ),
                    const Spacer(),
                    if (streak > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade100,
                          borderRadius: BorderRadius.circular(16),
                        ),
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
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final item = chapters[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
                    child: CustomPaint(
                      painter: WorldSceneryPainter(chapterId: item.chapter.id),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                )
                              ],
                            ),
                            child: Column(
                              children: [
                                Text(
                                  '${item.chapter.id}. ${item.chapter.name}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${item.learnedCount}/${item.totalCount} naučené',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Stepping Stones
                          _buildSteppingStone(
                            context: context,
                            ref: ref,
                            chapterId: item.chapter.id,
                            nodeIndex: 0,
                            icon: Icons.auto_stories,
                            label: "Písmo & Slabiky",
                            alignment: Alignment.centerLeft,
                          ),
                          const SizedBox(height: 16),
                          _buildSteppingStone(
                            context: context,
                            ref: ref,
                            chapterId: item.chapter.id,
                            nodeIndex: 1,
                            icon: Icons.explore,
                            label: "Slovíčka Hrou",
                            alignment: Alignment.center,
                          ),
                          const SizedBox(height: 16),
                          _buildSteppingStone(
                            context: context,
                            ref: ref,
                            chapterId: item.chapter.id,
                            nodeIndex: 2,
                            icon: Icons.forum,
                            label: "Rozhovor & Posluch",
                            alignment: Alignment.centerRight,
                          ),
                        ],
                      ),
                    ),
                  );
                },
                childCount: chapters.length,
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildSteppingStone({
    required BuildContext context,
    required WidgetRef ref,
    required int chapterId,
    required int nodeIndex,
    required IconData icon,
    required String label,
    required Alignment alignment,
  }) {
    return Align(
      alignment: alignment,
      child: GestureDetector(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => GameLessonScreen(
                chapterId: chapterId,
                nodeIndex: nodeIndex,
              ),
            ),
          );
          ref.invalidate(homeChaptersProvider);
        },
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blue.shade100,
                border: Border.all(color: Colors.blue.shade400, width: 4),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: Offset(0, 4),
                  )
                ],
              ),
              child: Icon(icon, size: 40, color: Colors.blue.shade700),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class WorldSceneryPainter extends CustomPainter {
  final int chapterId;

  WorldSceneryPainter({required this.chapterId});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.green.shade200.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    // Just a simple decorative background
    final path = Path();
    path.moveTo(0, size.height * 0.2);
    path.quadraticBezierTo(size.width * 0.5, 0, size.width, size.height * 0.2);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
