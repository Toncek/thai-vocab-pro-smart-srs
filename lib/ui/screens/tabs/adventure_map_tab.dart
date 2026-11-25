import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:ui';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/chapter_with_stats.dart';
import 'package:thajcina/data/models/story_models.dart';
import 'package:thajcina/data/repositories/story_content_repository.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/chapter_access_service.dart';
import 'package:thajcina/services/engagement_service.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/story_service.dart';
import 'package:thajcina/ui/screens/about_screen.dart' hide MascotState;
import 'package:thajcina/ui/screens/game_lesson_screen.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';
import 'package:thajcina/ui/widgets/daily_momentum_card.dart';
import 'package:thajcina/ui/widgets/kamzik_mascot_widget.dart';
import 'package:thajcina/ui/widgets/memory_echo_sheet.dart';
import 'package:thajcina/ui/widgets/npc_rapport_sheet.dart';
import 'package:thajcina/ui/widgets/travel_journal_sheet.dart';
import 'package:thajcina/ui/widgets/world_scenery_painter.dart';
import 'package:thajcina/utils/language_helper.dart';

class AdventureMapTabWidget extends ConsumerStatefulWidget {
  const AdventureMapTabWidget({super.key});

  @override
  ConsumerState<AdventureMapTabWidget> createState() =>
      _AdventureMapTabWidgetState();
}

class _AdventureMapTabWidgetState extends ConsumerState<AdventureMapTabWidget> {
  final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _nodeKeys = {};
  String? _lockedNodeBannerMessage;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      if (!mounted) return;
      final storyRepo = ref.read(storyContentRepositoryProvider);
      if (!storyRepo.isLoaded) {
        await storyRepo.load();
        if (mounted) setState(() {});
      }
      if (!mounted) return;
      ref.read(storyServiceProvider).migrateLegacyCompletedNodes();
    });
  }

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final chaptersAsync = ref.watch(homeChaptersProvider);
    final streakAsync = ref.watch(streakProvider);
    final streak = streakAsync.value ?? 0;
    final completedNodes =
        ref.watch(appSettingsStateProvider).value?.completedAdventureNodes ??
            [];
    final storyRepo = ref.watch(storyContentRepositoryProvider);
    final lang = ref.watch(languageProvider);

    return chaptersAsync.when(
      data: (chapters) {
        if (chapters.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(AppTexts.noLessonsFound(lang)),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    ref.read(vocabRepositoryProvider).initializeFromAssets();
                  },
                  child: Text(AppTexts.tryAgain(lang)),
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

        final totalDue = chapters.fold<int>(0, (sum, c) => sum + c.dueCount);
        final totalLearned =
            chapters.fold<int>(0, (sum, c) => sum + c.learnedCount);
        final mascotState = totalDue > 0
            ? MascotState.thinking
            : (totalLearned > 0 ? MascotState.celebration : MascotState.idle);

        final acts = storyRepo.acts;
        final chaptersByAct = <String, List<ChapterWithStats>>{};
        if (acts.isNotEmpty) {
          for (final act in acts) {
            chaptersByAct[act.id] = chapters
                .where((c) => act.chapterIds.contains(c.chapter.id))
                .toList();
          }
        }

        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () async {
              final targetKey = firstUncompletedNodeKey;
              final targetChapter =
                  activeChapterId ?? chapters.first.chapter.id;
              final targetNode = nextNodeIndex ?? 0;
              if (targetKey != null) {
                _scrollToActiveNode(targetKey);
              }
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => GameLessonScreen(
                    chapterId: targetChapter,
                    nodeIndex: targetNode,
                  ),
                ),
              );
              ref.invalidate(homeChaptersProvider);
              ref.invalidate(streakProvider);
              ref.invalidate(engagementProvider);
            },
            label: Text(AppTexts.continueJourney(lang)),
            icon: const Icon(Icons.play_arrow),
          ),
          body: SafeArea(
            bottom: false,
            child: Column(
            children: [
              if (_lockedNodeBannerMessage != null)
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Dismissible(
                      key: ValueKey(_lockedNodeBannerMessage),
                      onDismissed: (_) {
                        setState(() {
                          _lockedNodeBannerMessage = null;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.amber.shade900.withValues(alpha: 0.35)
                              : Colors.amber.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: isDark
                                  ? Colors.amber.shade700
                                  : Colors.amber.shade400),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.lock_outline,
                                color: isDark
                                    ? Colors.amber.shade300
                                    : Colors.amber.shade800,
                                size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _lockedNodeBannerMessage!,
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.amber.shade100
                                      : Colors.amber.shade900,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 18),
                              color: isDark
                                  ? Colors.amber.shade300
                                  : Colors.amber.shade800,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              tooltip: AppTexts.close(lang),
                              onPressed: () {
                                setState(() {
                                  _lockedNodeBannerMessage = null;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: CustomScrollView(
                  controller: _scrollController,
                  slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12.0),
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                AppTexts.adventureMapTitle(lang),
                                style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                              const SizedBox(width: 4),
                              IconButton(
                                icon: const Icon(Icons.people_alt_rounded,
                                    color: Colors.teal, size: 20),
                                tooltip: AppTexts.charactersTooltip(lang),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                    minWidth: 32, minHeight: 32),
                                visualDensity: VisualDensity.compact,
                                onPressed: () => NpcRapportSheet.show(context),
                              ),
                              IconButton(
                                icon: const Icon(Icons.book_outlined,
                                    color: Colors.teal, size: 20),
                                tooltip: AppTexts.mapJournalTooltip(lang),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                    minWidth: 32, minHeight: 32),
                                visualDensity: VisualDensity.compact,
                                onPressed: () =>
                                    TravelJournalSheet.show(context),
                              ),
                              const SizedBox(width: 2),
                              const Icon(Icons.emoji_events,
                                  color: Colors.amber, size: 18),
                              const SizedBox(width: 1),
                              Text(
                                '${completedNodes.length}',
                                style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amber),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.local_fire_department,
                                  color: Colors.orange, size: 18),
                              const SizedBox(width: 1),
                              Text(
                                '$streak',
                                style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.orange),
                              ),
                              const SizedBox(width: 4),
                              IconButton(
                                icon: const Icon(Icons.settings,
                                    color: Colors.grey, size: 20),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                    minWidth: 32, minHeight: 32),
                                visualDensity: VisualDensity.compact,
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const AboutScreen()),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        IgnorePointer(
                          child: KamzikMascotWidget(
                            state: mascotState,
                            size: 64,
                            speechText: AppTexts.mapMascotGreeting(lang),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                          child: DailyMomentumCard(),
                        ),
                        FutureBuilder<List<Word>>(
                          future: ref
                              .read(vocabRepositoryProvider)
                              .getMemoryEchoWords(
                                accessibleChapterIds:
                                    chapters.map((c) => c.chapter.id).toList(),
                                lapseThreshold: 4,
                                limit: 1,
                              ),
                          builder: (context, snapshot) {
                            final echoWords = snapshot.data ?? [];
                            if (echoWords.isEmpty) return const SizedBox.shrink();
                            final echoWord = echoWords.first;
                            return Container(
                              margin: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.purple.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                    color: Colors.purple.withValues(alpha: 0.3)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.history_edu,
                                      color: Colors.purple),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          AppTexts.memoryEchoTitle(lang),
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.purple,
                                              fontSize: 13),
                                        ),
                                        Text(
                                          AppTexts.mapPracticeWordPrompt(
                                              lang, echoWord.th),
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                  ElevatedButton(
                                    onPressed: () async {
                                      final progMap = await ref
                                          .read(vocabRepositoryProvider)
                                          .getProgressForWords([echoWord.id]);
                                      final prog = progMap[echoWord.id];
                                      if (prog != null && context.mounted) {
                                        await MemoryEchoSheet.show(context,
                                            word: echoWord, progress: prog);
                                        ref.invalidate(homeChaptersProvider);
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.purple,
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size(0, 36),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 8),
                                    ),
                                    child: Text(AppTexts.reviveButton(lang),
                                        style: const TextStyle(fontSize: 12)),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              if (acts.isNotEmpty)
                ...acts.expand((act) {
                  final actChapters = chaptersByAct[act.id] ?? [];
                  if (actChapters.isEmpty) return <Widget>[];

                  return [
                    SliverToBoxAdapter(
                      child: _ActRegionBanner(
                        act: act,
                        lang: lang,
                        completedNodes: completedNodes,
                        actChapters: actChapters,
                        onStartAct: () async {
                          int? targetChapterId;
                          int? targetNodeIndex;
                          String? targetNodeKey;

                          for (final chapter in actChapters) {
                            for (int i = 0; i < 4; i++) {
                              final key =
                                  'chapter_${chapter.chapter.id}_node_$i';
                              if (!completedNodes.contains(key)) {
                                targetChapterId = chapter.chapter.id;
                                targetNodeIndex = i;
                                targetNodeKey = key;
                                break;
                              }
                            }
                            if (targetChapterId != null) break;
                          }

                          final finalChapterId =
                              targetChapterId ?? actChapters.first.chapter.id;
                          final finalNodeIndex = targetNodeIndex ?? 0;

                          if (targetNodeKey != null) {
                            _scrollToActiveNode(targetNodeKey);
                          }

                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => GameLessonScreen(
                                chapterId: finalChapterId,
                                nodeIndex: finalNodeIndex,
                              ),
                            ),
                          );
                          ref.invalidate(homeChaptersProvider);
                          ref.invalidate(streakProvider);
                          ref.invalidate(engagementProvider);
                        },
                      ),
                    ),
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final item = actChapters[index];
                          return _AdventureChapterNode(
                            item: item,
                            ref: ref,
                            completedNodes: completedNodes,
                            activeNodeKey: firstUncompletedNodeKey,
                            nodeKeys: _nodeKeys,
                            biomeId: act.biomeId,
                            onLockedNodeTap: (message) {
                              setState(() {
                                _lockedNodeBannerMessage = message;
                              });
                            },
                          );
                        },
                        childCount: actChapters.length,
                      ),
                    ),
                  ];
                })
              else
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
                        onLockedNodeTap: (message) {
                          setState(() {
                            _lockedNodeBannerMessage = message;
                          });
                        },
                      );
                    },
                    childCount: chapters.length,
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ],
    ),
  ),
  );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, st) => Center(child: Text(AppTexts.mapError(lang, err))),
    );
  }
}

class _ActRegionBanner extends StatelessWidget {
  final StoryAct act;
  final String lang;
  final List<String> completedNodes;
  final List<ChapterWithStats> actChapters;
  final VoidCallback? onStartAct;

  const _ActRegionBanner({
    required this.act,
    required this.lang,
    required this.completedNodes,
    required this.actChapters,
    this.onStartAct,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    int actCompletedNodes = 0;
    final totalNodes = actChapters.length * 4;
    for (final c in actChapters) {
      for (int i = 0; i < 4; i++) {
        if (completedNodes.contains('chapter_${c.chapter.id}_node_$i')) {
          actCompletedNodes++;
        }
      }
    }

    final hasProgress = actCompletedNodes > 0 && actCompletedNodes < totalNodes;
    final isCompleted = totalNodes > 0 && actCompletedNodes >= totalNodes;
    final String buttonLabel;
    if (isCompleted) {
      switch (lang) {
        case 'th':
          buttonLabel = 'เล่นซ้ำ';
          break;
        case 'cs':
        case 'cz':
        case 'czph':
          buttonLabel = 'Znovu';
          break;
        case 'en':
        case 'enph':
          buttonLabel = 'Replay';
          break;
        case 'sk':
        case 'skph':
        default:
          buttonLabel = 'Znova';
          break;
      }
    } else if (hasProgress) {
      buttonLabel = AppTexts.continueButton(lang);
    } else {
      buttonLabel = AppTexts.startButton(lang);
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 6),
      decoration: BoxDecoration(
        color: context.themeSurface,
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: Colors.teal.withValues(alpha: 0.3), width: 1.5),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onStartAct,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark
                            ? context.themePrimary.withValues(alpha: 0.2)
                            : Colors.teal.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        AppTexts.actLabel(lang, act.order),
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: isDark
                                ? context.themePrimary
                                : Colors.teal.shade800),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        act.title.forLocale(lang),
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                    Text(
                      '$actCompletedNodes / $totalNodes',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Colors.teal),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  act.summary.forLocale(lang),
                  style: TextStyle(fontSize: 13, color: context.themeTextSecondary),
                ),
                if (onStartAct != null) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      key: Key('act_start_${act.id}'),
                      onPressed: onStartAct,
                      icon: const Icon(Icons.play_arrow_rounded, size: 20),
                      label: Text(
                        buttonLabel,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AdventureChapterNode extends StatelessWidget {
  final ChapterWithStats item;
  final WidgetRef ref;
  final List<String> completedNodes;
  final String? activeNodeKey;
  final Map<String, GlobalKey> nodeKeys;
  final String? biomeId;
  final void Function(String message)? onLockedNodeTap;

  const _AdventureChapterNode({
    required this.item,
    required this.ref,
    required this.completedNodes,
    required this.activeNodeKey,
    required this.nodeKeys,
    this.biomeId,
    this.onLockedNodeTap,
  });

  void _onNodeTap(BuildContext context, int nodeIndex) async {
    final prevKey = nodeIndex > 0
        ? 'chapter_${item.chapter.id}_node_${nodeIndex - 1}'
        : null;
    final isLocked = prevKey != null && !completedNodes.contains(prevKey);

    if (isLocked) {
      final lang = ref.read(languageProvider);
      onLockedNodeTap?.call(AppTexts.completeNodeToUnlock(lang, nodeIndex));
      return;
    }

    final access = ref.read(chapterAccessServiceProvider);
    if (!access.canAccess(item.chapter.id, access.currentUserTier)) {
      final lang = ref.read(languageProvider);
      onLockedNodeTap?.call(AppTexts.chapterLockedMessage(lang));
      return;
    }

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
    ref.invalidate(engagementProvider);
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final storyRepo = ref.watch(storyContentRepositoryProvider);
    final biome = biomeId != null ? storyRepo.getBiomeById(biomeId!) : null;
    final hasAssetBackdrop = biome != null &&
        biome.renderMode == 'asset' &&
        biome.backgroundAsset.isNotEmpty;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    RepaintBoundary(
                      child: CustomPaint(
                        painter: WorldSceneryPainter(
                          chapterId: item.chapter.id,
                          biomeId: biomeId,
                          isDark: isDark,
                        ),
                      ),
                    ),
                    if (hasAssetBackdrop)
                      Image.asset(
                        biome.backgroundAsset,
                        fit: BoxFit.cover,
                        opacity: AlwaysStoppedAnimation(isDark ? 0.28 : 0.34),
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () {
                      int firstUncompleted = 0;
                      for (int i = 0; i < 4; i++) {
                        if (!completedNodes.contains(
                            'chapter_${item.chapter.id}_node_$i')) {
                          firstUncompleted = i;
                          break;
                        }
                      }
                      _onNodeTap(context, firstUncompleted);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${item.chapter.id}. ${AppTexts.chapterTitle(item.chapter.id, item.chapter.name, lang)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.play_circle_fill,
                              color: Colors.tealAccent, size: 16),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.black54 : Colors.white70,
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
                  const SizedBox(height: 12),
                  Builder(builder: (context) {
                    bool isCompleted(int nodeIndex) {
                      return completedNodes.contains(
                          'chapter_${item.chapter.id}_node_$nodeIndex');
                    }

                    String nodeKey(int nodeIndex) =>
                        'chapter_${item.chapter.id}_node_$nodeIndex';

                    Widget buildStone(int index, IconData icon, String label,
                        Color stoneColor, double offsetX) {
                      final keyStr = nodeKey(index);
                      final key =
                          nodeKeys.putIfAbsent(keyStr, () => GlobalKey());
                      final prevKey = index > 0 ? nodeKey(index - 1) : null;
                      final isLocked =
                          prevKey != null && !completedNodes.contains(prevKey);

                      return _SteppingStone(
                        key: key,
                        nodeIndex: index,
                        icon: isLocked ? Icons.lock_outline : icon,
                        label: label,
                        onTap: () => _onNodeTap(context, index),
                        stoneColor:
                            isLocked ? Colors.grey.shade400 : stoneColor,
                        offsetX: offsetX,
                        isCompleted: isCompleted(index),
                        isActive: activeNodeKey == keyStr,
                        isLocked: isLocked,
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
                            buildStone(
                                0,
                                Icons.menu_book_rounded,
                                AppTexts.node1(lang),
                                Colors.blue.shade400,
                                -40),
                            const SizedBox(height: 20),
                            buildStone(1, Icons.extension, AppTexts.node2(lang),
                                Colors.purple.shade400, 0),
                            const SizedBox(height: 20),
                            buildStone(
                                2,
                                Icons.forum_rounded,
                                AppTexts.node3(lang),
                                Colors.orange.shade400,
                                40),
                            const SizedBox(height: 20),
                            buildStone(3, Icons.headphones,
                                AppTexts.node4(lang), Colors.teal.shade400, 0),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 8),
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

    final double stoneHeight = 88.0 + 36.0;
    final double spacing = 20.0;
    final double midX = size.width / 2;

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
          final double length = (distance + dashWidth < metric.length)
              ? dashWidth
              : metric.length - distance;
          canvas.drawPath(
              metric.extractPath(distance, distance + length), paint);
          distance += dashWidth + dashSpace;
        }
      }
    }

    for (int i = 0; i < centers.length - 1; i++) {
      final p1 = centers[i];
      final p2 = centers[i + 1];

      final path = Path();
      path.moveTo(p1.dx, p1.dy);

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
      if (oldDelegate.completedStates.length <= i ||
          oldDelegate.completedStates[i] != completedStates[i]) {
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
  final bool isLocked;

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
    this.isLocked = false,
  });

  @override
  Widget build(BuildContext context) {
    final int goldCrowns = isCompleted ? 3 : 0;

    return SizedBox(
      width: double.infinity,
      child: Center(
        child: Transform.translate(
          offset: Offset(offsetX, 0),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 96, minHeight: 96),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.emoji_events,
                          size: 16,
                          color: goldCrowns >= 2
                              ? Colors.amber.shade300
                              : Colors.grey.shade300),
                      Icon(Icons.emoji_events,
                          size: 20,
                          color: goldCrowns >= 1
                              ? Colors.amber.shade500
                              : Colors.grey.shade300),
                      Icon(Icons.emoji_events,
                          size: 16,
                          color: goldCrowns >= 3
                              ? Colors.amber.shade300
                              : Colors.grey.shade300),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: isActive ? 68 : 60,
                    height: isActive ? 68 : 60,
                    decoration: BoxDecoration(
                      color: stoneColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isActive
                            ? Colors.yellowAccent
                            : (isLocked ? Colors.grey.shade300 : Colors.white),
                        width: isActive ? 4 : 3,
                      ),
                      boxShadow: [
                        if (isActive)
                          BoxShadow(
                              color: Colors.yellowAccent.withValues(alpha: 0.6),
                              blurRadius: 12,
                              spreadRadius: 4),
                        const BoxShadow(
                            color: Colors.black26,
                            blurRadius: 4,
                            offset: Offset(0, 4))
                      ],
                    ),
                    child:
                        Icon(icon, color: Colors.white, size: isActive ? 34 : 30),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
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
        ),
      ),
    );
  }
}
