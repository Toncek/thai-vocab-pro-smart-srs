import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';
import 'package:thajcina/data/models/chapter_with_stats.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/ui/screens/game_lesson_screen.dart';
import 'package:thajcina/ui/widgets/kamzik_mascot_widget.dart';
import 'package:thajcina/ui/widgets/world_scenery_painter.dart';
import 'package:thajcina/ui/screens/about_screen.dart' hide MascotState;
import 'package:thajcina/services/app_settings_service.dart';
import 'dart:ui';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/utils/language_helper.dart';

class AdventureMapTabWidget extends ConsumerStatefulWidget {
  const AdventureMapTabWidget({super.key});

  @override
  ConsumerState<AdventureMapTabWidget> createState() => _AdventureMapTabWidgetState();
}

class _AdventureMapTabWidgetState extends ConsumerState<AdventureMapTabWidget> {
  final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _nodeKeys = {};

  void _scrollToActiveNode(String activeNodeKey) {
    final key = _nodeKeys[activeNodeKey];
    if (key != null && key.currentContext != null) {
      Scrollable.ensureVisible(
        key.currentContext!,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
        alignment: 0.5,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chaptersAsync = ref.watch(homeChaptersProvider);
    final streakAsync = ref.watch(streakProvider);
    final streak = streakAsync.value ?? 0;
    final completedNodes = ref.watch(appSettingsStateProvider).value?.completedAdventureNodes ?? [];

    return chaptersAsync.when(
      data: (chapters) {
        if (chapters.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(AppTexts.noLessonsFound(ref.watch(languageProvider))),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    ref.read(vocabRepositoryProvider).initializeFromAssets();
                  },
                  child: Text(AppTexts.tryAgain(ref.watch(languageProvider))),
                ),
              ],
            ),
          );
        }

        String? firstUncompletedNodeKey;
        int? activeChapterId;
        int? nextNodeIndex;
        for (final chapter in chapters) {
          for (int i = 0; i < 4; i++) {
            final key = 'chapter_${chapter.chapter.id}_node_$i';
            if (!completedNodes.contains(key)) {
              firstUncompletedNodeKey = key;
              activeChapterId = chapter.chapter.id;
              nextNodeIndex = i;
              break;
            }
          }
          if (firstUncompletedNodeKey != null) break;
        }

        final lang = ref.watch(languageProvider);

        return Scaffold(
          floatingActionButton: firstUncompletedNodeKey != null && activeChapterId != null && nextNodeIndex != null
              ? FloatingActionButton.extended(
                  onPressed: () async {
                    _scrollToActiveNode(firstUncompletedNodeKey!);
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GameLessonScreen(
                          chapterId: activeChapterId!,
                          nodeIndex: nextNodeIndex!,
                        ),
                      ),
                    );
                    ref.invalidate(homeChaptersProvider);
                    ref.invalidate(streakProvider);
                  },
                  label: Text(AppTexts.continueJourney(lang)),
                  icon: const Icon(Icons.play_arrow),
                )
              : null,
          body: CustomScrollView(
            controller: _scrollController,
            slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 48, bottom: 16),
                child: Column(
                  children: [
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
                              Text(
                                '${completedNodes.length}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber,
                                ),
                              ),
                              const SizedBox(width: 16),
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
                    const SizedBox(height: 16),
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
                    return _AdventureChapterNode(
                      item: item,
                      ref: ref,
                      completedNodes: completedNodes,
                      activeNodeKey: firstUncompletedNodeKey,
                      nodeKeys: _nodeKeys,
                    );
                  },
                  childCount: chapters.length,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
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
  final List<String> completedNodes;
  final String? activeNodeKey;
  final Map<String, GlobalKey> nodeKeys;

  const _AdventureChapterNode({
    required this.item,
    required this.ref,
    required this.completedNodes,
    required this.activeNodeKey,
    required this.nodeKeys,
  });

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
    ref.invalidate(streakProvider);
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: context.themeSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                ignoring: true,
                child: CustomPaint(
                  painter: WorldSceneryPainter(chapterId: item.chapter.id),
                ),
              ),
            ),
            Padding(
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
                      color: Theme.of(context).brightness == Brightness.dark
                             ? Colors.black54
                             : Colors.white70,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      AppTexts.practicedWordsCount(
                        lang,
                        item.learnedCount + item.learningCount,
                        item.totalCount,
                      ),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: context.themeTextPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Path of 4 stepping stones
                  Builder(builder: (context) {
                    bool isCompleted(int nodeIndex) {
                      return completedNodes.contains('chapter_${item.chapter.id}_node_$nodeIndex');
                    }
                    
                    String nodeKey(int nodeIndex) => 'chapter_${item.chapter.id}_node_$nodeIndex';
                    
                    Widget buildStone(int index, IconData icon, String label, Color stoneColor, double offsetX) {
                      final keyStr = nodeKey(index);
                      final key = nodeKeys.putIfAbsent(keyStr, () => GlobalKey());
                      return _SteppingStone(
                        key: key,
                        nodeIndex: index,
                        icon: icon,
                        label: label,
                        onTap: () => _launchGame(context, index),
                        stoneColor: stoneColor,
                        offsetX: offsetX,
                        isCompleted: isCompleted(index),
                        isActive: activeNodeKey == keyStr,
                      );
                    }

                    return Center(
                      child: CustomPaint(
                        painter: _WindingPathPainter(
                          completedStates: [
                            isCompleted(0),
                            isCompleted(1),
                            isCompleted(2),
                            isCompleted(3),
                          ],
                        ),
                        child: Column(
                          children: [
                            buildStone(0, Icons.menu_book_rounded, AppTexts.node1(ref.watch(languageProvider)), Colors.blue.shade400, -40),
                            const SizedBox(height: 20),
                            buildStone(1, Icons.extension, AppTexts.node2(ref.watch(languageProvider)), Colors.purple.shade400, 0),
                            const SizedBox(height: 20),
                            buildStone(2, Icons.edit_rounded, AppTexts.node3(ref.watch(languageProvider)), Colors.orange.shade400, 40),
                            const SizedBox(height: 20),
                            buildStone(3, Icons.headphones, AppTexts.node4(ref.watch(languageProvider)), Colors.teal.shade400, 0),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WindingPathPainter extends CustomPainter {
  final List<bool> completedStates;

  _WindingPathPainter({required this.completedStates});

  @override
  void paint(Canvas canvas, Size size) {
    if (completedStates.length != 4) return;

    final Paint dashedPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.5)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final Paint solidPaint = Paint()
      ..color = const Color(0xFFF59E0B)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Approximate positions based on layout
    final double stoneHeight = 88.0 + 36.0; // Button + text
    final double spacing = 20.0;
    
    // We adjust exact centers manually for visual fit with the column items
    final double midX = size.width / 2;
    
    // Y-centers for each of the 4 nodes
    final List<Offset> centers = [
      Offset(midX - 40, stoneHeight / 2),
      Offset(midX, stoneHeight + spacing + (stoneHeight / 2)),
      Offset(midX + 40, (stoneHeight * 2) + (spacing * 2) + (stoneHeight / 2)),
      Offset(midX, (stoneHeight * 3) + (spacing * 3) + (stoneHeight / 2)),
    ];

    void drawDashedPath(Path path, Canvas canvas, Paint paint) {
      final double dashWidth = 8.0;
      final double dashSpace = 6.0;
      
      for (final PathMetric metric in path.computeMetrics()) {
        double distance = 0;
        while (distance < metric.length) {
          final double length = (distance + dashWidth < metric.length) ? dashWidth : metric.length - distance;
          canvas.drawPath(metric.extractPath(distance, distance + length), paint);
          distance += dashWidth + dashSpace;
        }
      }
    }

    for (int i = 0; i < centers.length - 1; i++) {
      final p1 = centers[i];
      final p2 = centers[i + 1];

      final path = Path();
      path.moveTo(p1.dx, p1.dy);

      // Create a smooth cubic curve between points
      final double controlYOffset = (p2.dy - p1.dy) / 2;
      path.cubicTo(
        p1.dx,
        p1.dy + controlYOffset,
        p2.dx,
        p2.dy - controlYOffset,
        p2.dx,
        p2.dy,
      );

      final isCompleted = completedStates[i] && completedStates[i + 1];
      drawDashedPath(path, canvas, isCompleted ? solidPaint : dashedPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _WindingPathPainter oldDelegate) {
    for (int i = 0; i < completedStates.length; i++) {
      if (oldDelegate.completedStates.length <= i || oldDelegate.completedStates[i] != completedStates[i]) {
        return true;
      }
    }
    return false;
  }
}

class _SteppingStone extends StatelessWidget {
  final int nodeIndex;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final double offsetX;
  final Color stoneColor;
  final bool isCompleted;
  final bool isActive;

  const _SteppingStone({
    super.key,
    required this.nodeIndex,
    required this.icon,
    required this.label,
    required this.onTap,
    this.offsetX = 0,
    required this.stoneColor,
    this.isCompleted = false,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final int goldCrowns = isCompleted ? 3 : 0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 88, minHeight: 88),
        child: Transform.translate(
          offset: Offset(offsetX, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.emoji_events, size: 16, color: goldCrowns >= 2 ? Colors.amber.shade300 : Colors.grey.shade300),
                  Icon(Icons.emoji_events, size: 20, color: goldCrowns >= 1 ? Colors.amber.shade500 : Colors.grey.shade300),
                  Icon(Icons.emoji_events, size: 16, color: goldCrowns >= 3 ? Colors.amber.shade300 : Colors.grey.shade300),
                ],
              ),
              const SizedBox(height: 4),
              Container(
                width: isActive ? 68 : 60,
                height: isActive ? 68 : 60,
                decoration: BoxDecoration(
                  color: stoneColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: isActive ? Colors.yellowAccent : Colors.white, width: isActive ? 4 : 3),
                  boxShadow: [
                    if (isActive)
                      BoxShadow(color: Colors.yellowAccent.withValues(alpha: 0.6), blurRadius: 12, spreadRadius: 4),
                    const BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 4))
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: isActive ? 34 : 30),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                         ? Colors.black54
                         : Colors.white70,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: context.themeTextPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
