import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/models/chapter_with_stats.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/chapter_selection_service.dart';
import 'package:thajcina/ui/screens/about_screen.dart';
import 'package:thajcina/ui/screens/chapter_detail_screen.dart';
import 'package:thajcina/ui/screens/smart_study_screen.dart';
import 'package:thajcina/ui/screens/study_screen.dart';
import 'package:thajcina/ui/screens/game_lesson_screen.dart';
import 'package:thajcina/ui/screens/search_screen.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/utils/language_helper.dart';

import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/chapter_access_service.dart';

import 'package:thajcina/ui/widgets/study_workload_widget.dart';
import 'package:thajcina/ui/widgets/alphabet_overview_sheet.dart';
import 'package:thajcina/ui/widgets/srs_exercise_picker_dialog.dart';

import 'tabs/adventure_map_tab.dart';
import 'tabs/alphabet_studio_tab.dart';

class HomeTabIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setIndex(int index) => state = index;
}

final homeTabIndexProvider =
    NotifierProvider<HomeTabIndexNotifier, int>(HomeTabIndexNotifier.new);

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(homeTabIndexProvider);

    return Scaffold(
      backgroundColor: context.themeBackground,
      body: IndexedStack(
        index: currentIndex,
        children: const [
          AdventureMapTabWidget(),
          AlphabetStudioTabWidget(),
          _FlashcardsTabWidget(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) {
          ref.read(homeTabIndexProvider.notifier).setIndex(index);
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.map),
            label: AppTexts.tabAdventure(ref.watch(languageProvider)),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.sort_by_alpha),
            label: AppTexts.tabAlphabet(ref.watch(languageProvider)),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.style),
            label: AppTexts.tabFlashcards(ref.watch(languageProvider)),
          ),
        ],
      ),
    );
  }
}

class _FlashcardsTabWidget extends ConsumerWidget {
  const _FlashcardsTabWidget();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chaptersAsync = ref.watch(homeChaptersProvider);
    final selectedIds = ref.watch(selectedChapterIdsProvider);
    final streakAsync = ref.watch(streakProvider);
    final lang = ref.watch(languageProvider);
    final accessService = ref.watch(chapterAccessServiceProvider);
    final userTier = accessService.currentUserTier;

    return SafeArea(
      bottom: false,
      child: chaptersAsync.when(
        data: (chapters) {
          final totalDue = chapters.fold<int>(0, (sum, c) => sum + c.dueCount);
          final totalNew = chapters.fold<int>(0, (sum, c) => sum + c.newCount);

          // Compute selected chapter word count for sticky button
          final selectedChapters =
              chapters.where((c) => selectedIds.contains(c.chapter.id));
          final selectedWordCount = selectedChapters.fold<int>(
              0, (sum, c) => sum + c.newCount + c.dueCount);

          return Stack(
            children: [
              CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header row with streak
                          Row(
                            children: [
                              Expanded(
                                child: const _GreetingText(),
                              ),
                              // Streak badge
                              streakAsync.when(
                                data: (streak) => _StreakBadge(streak: streak),
                                loading: () => const SizedBox.shrink(),
                                error: (_, __) => const SizedBox.shrink(),
                              ),
                              IconButton(
                                icon: const Icon(Icons.search),
                                color: context.themeTextSecondary,
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const SearchScreen(),
                                    ),
                                  );
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.settings_outlined),
                                color: context.themeTextSecondary,
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const AboutScreen(),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AppTexts.dueAndNewWordsSummary(
                                lang, totalDue, totalNew),
                            style:
                                Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      color: context.themeTextSecondary,
                                    ),
                          ),
                          const SizedBox(height: 20),
                          InkWell(
                            onTap: () {
                              ref
                                  .read(homeTabIndexProvider.notifier)
                                  .setIndex(0);
                              final completed = ref
                                      .read(appSettingsStateProvider)
                                      .value
                                      ?.completedAdventureNodes ??
                                  [];
                              int targetChapterId = 1;
                              int targetNodeIndex = 0;
                              bool found = false;
                              for (final chapter in chapters) {
                                for (int i = 0; i < 4; i++) {
                                  if (!completed.contains(
                                      'chapter_${chapter.chapter.id}_node_$i')) {
                                    targetChapterId = chapter.chapter.id;
                                    targetNodeIndex = i;
                                    found = true;
                                    break;
                                  }
                                }
                                if (found) break;
                              }
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => GameLessonScreen(
                                    chapterId: targetChapterId,
                                    nodeIndex: targetNodeIndex,
                                  ),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.teal.shade700,
                                    Colors.teal.shade500,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.teal.withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  const Text('🏔️',
                                      style: TextStyle(fontSize: 32)),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          AppTexts.odysseyBannerTitle(lang),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          AppTexts.odysseyBannerSubtitle(lang),
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.arrow_forward_ios,
                                      color: Colors.white, size: 16),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const StudyWorkloadWidget(),
                          // Compact Quick Actions
                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 2.5,
                            children: [
                              if (totalNew > 0)
                                _QuickActionChip(
                                  title: AppTexts.newCards(lang),
                                  count: totalNew,
                                  color: context.statusColors.newCards,
                                  icon: Icons.auto_awesome,
                                  onTap: () => _openNewWords(context, ref),
                                ),
                              if (totalDue > 0)
                                _QuickActionChip(
                                  title: AppTexts.dueCards(lang),
                                  count: totalDue,
                                  color: context.statusColors.reviewDue,
                                  icon: Icons.repeat_rounded,
                                  onTap: () => _openDueWords(context, ref),
                                ),
                              _QuickActionChip(
                                title: AppTexts.practiceTitle(lang),
                                count: totalDue,
                                countText: '∞',
                                color: context.statusColors.learned,
                                icon: Icons.school_rounded,
                                showBadge: totalDue > 0,
                                onTap: () => _openPracticeWords(context, ref),
                              ),
                            ],
                          ),
                          const SizedBox(height: 32),

                          // Categories header with Select All toggle
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  AppTexts.categoriesHeader(lang),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  final accessibleIds = chapters
                                      .where((c) => accessService.canAccess(
                                          c.chapter.id, userTier))
                                      .map((c) => c.chapter.id)
                                      .toList();
                                  final notifier = ref.read(
                                      selectedChapterIdsProvider.notifier);

                                  // If all accessible are already selected, deselect all.
                                  // Otherwise, select all accessible.
                                  final allAccessibleSelected = accessibleIds
                                      .every((id) => selectedIds.contains(id));

                                  if (allAccessibleSelected &&
                                      selectedIds.isNotEmpty) {
                                    notifier.deselectAll();
                                  } else {
                                    notifier.selectAll(accessibleIds);
                                  }
                                },
                                child: Text(
                                  selectedIds.length == chapters.length
                                      ? AppTexts.deselectAll(lang)
                                      : AppTexts.selectAll(lang),
                                  style: TextStyle(
                                    color: context.themePrimary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (chapters.isEmpty)
                    SliverToBoxAdapter(
                      child: Center(
                          child: Text(AppTexts.noCategoriesYet(
                              ref.watch(languageProvider)))),
                    )
                  else ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24.0, vertical: 8.0),
                        child: OutlinedButton.icon(
                          onPressed: () => AlphabetOverviewSheet.show(context),
                          icon: const Icon(Icons.sort_by_alpha),
                          label: Text(AppTexts.thaiAlphabet(
                              ref.watch(languageProvider))),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                          24,
                          0,
                          24,
                          selectedIds.isNotEmpty
                              ? 120
                              : 32), // extra padding for sticky bar
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final item = chapters[index];
                            final isSelected =
                                selectedIds.contains(item.chapter.id);

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _SelectableChapterTile(
                                item: item,
                                isSelected: isSelected,
                                onCheckboxChanged: () {
                                  ref
                                      .read(selectedChapterIdsProvider.notifier)
                                      .toggle(item.chapter.id);
                                },
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => ChapterDetailScreen(
                                        chapterId: item.chapter.id,
                                        chapterName: item.chapter.name,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                          childCount: chapters.length,
                        ),
                      ),
                    ),
                  ]
                ],
              ),

              // Sticky bottom bar
              if (selectedIds.isNotEmpty)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: _StickyBottomBar(
                    wordCount: selectedWordCount,
                    onTap: () async {
                      final selectedExercises =
                          await SrsExercisePickerDialog.show(context, ref);
                      if (selectedExercises == null || !context.mounted) return;
                      final result = await Navigator.of(context).push<bool>(
                        MaterialPageRoute<bool>(
                          builder: (_) => SmartStudyScreen(
                            selectedChapterIds: selectedIds,
                            enabledExercises: selectedExercises,
                          ),
                        ),
                      );
                      if (result == true) {
                        ref.invalidate(homeChaptersProvider);
                        ref.invalidate(selectedChaptersStatsProvider);
                      }
                    },
                    onPracticeTap: () => _openPracticeSelectedWords(
                        context, ref, selectedIds.toList()),
                  ),
                ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 48,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  AppTexts.errorLoadingCategories(ref.watch(languageProvider)),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openNewWords(BuildContext context, WidgetRef ref) async {
    final selectedExercises = await SrsExercisePickerDialog.show(context, ref);
    if (selectedExercises == null || !context.mounted) return;

    final lang = ref.read(languageProvider);
    final repo = ref.read(vocabRepositoryProvider);
    final words = await repo.getAllNewWords(limit: 20);
    if (!context.mounted) return;
    if (words.isEmpty) return;

    final chapterIds = words.map((w) => w.chapterId).toSet().toList();
    final contextWords = await repo.getWordsForChapters(chapterIds);
    if (!context.mounted) return;

    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => StudyScreen(
          words: words,
          chapterName: AppTexts.newWords(lang),
          enabledExercises: selectedExercises,
          contextWords: contextWords.isNotEmpty ? contextWords : words,
        ),
      ),
    );
    if (result == true) {
      ref.invalidate(homeChaptersProvider);
      ref.invalidate(selectedChaptersStatsProvider);
    }
  }

  Future<void> _openDueWords(BuildContext context, WidgetRef ref) async {
    final selectedExercises = await SrsExercisePickerDialog.show(context, ref);
    if (selectedExercises == null || !context.mounted) return;

    final lang = ref.read(languageProvider);
    final repo = ref.read(vocabRepositoryProvider);
    final words = await repo.getAllDueWords();
    if (!context.mounted) return;
    if (words.isEmpty) return;

    final chapterIds = words.map((w) => w.chapterId).toSet().toList();
    final contextWords = await repo.getWordsForChapters(chapterIds);
    if (!context.mounted) return;

    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => StudyScreen(
          words: words,
          chapterName: AppTexts.dueCards(lang),
          enabledExercises: selectedExercises,
          contextWords: contextWords.isNotEmpty ? contextWords : words,
        ),
      ),
    );
    if (result == true) {
      ref.invalidate(homeChaptersProvider);
      ref.invalidate(selectedChaptersStatsProvider);
    }
  }

  Future<void> _openPracticeWords(BuildContext context, WidgetRef ref) async {
    final selectedExercises = await SrsExercisePickerDialog.show(context, ref);
    if (selectedExercises == null || !context.mounted) return;

    final lang = ref.read(languageProvider);
    final repo = ref.read(vocabRepositoryProvider);
    final words = await repo.getAllSeenWords(limit: 50);
    if (!context.mounted) return;
    if (words.isEmpty) return;

    final chapterIds = words.map((w) => w.chapterId).toSet().toList();
    final contextWords = await repo.getWordsForChapters(chapterIds);
    if (!context.mounted) return;

    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => StudyScreen(
          words: words,
          chapterName: AppTexts.practiceTitle(lang),
          enabledExercises: selectedExercises,
          contextWords: contextWords.isNotEmpty ? contextWords : words,
        ),
      ),
    );
    if (result == true) {
      ref.invalidate(homeChaptersProvider);
      ref.invalidate(selectedChaptersStatsProvider);
    }
  }

  Future<void> _openPracticeSelectedWords(
      BuildContext context, WidgetRef ref, List<int> selectedIds) async {
    if (selectedIds.isEmpty) return;
    final selectedExercises = await SrsExercisePickerDialog.show(context, ref);
    if (selectedExercises == null || !context.mounted) return;

    final lang = ref.read(languageProvider);
    final repo = ref.read(vocabRepositoryProvider);
    final words = await repo.getSeenWordsForChapters(selectedIds, limit: 50);
    if (!context.mounted) return;
    if (words.isEmpty) return;

    final contextWords = await repo.getWordsForChapters(selectedIds);
    if (!context.mounted) return;

    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => StudyScreen(
          words: words,
          chapterName: AppTexts.practiceTitle(lang),
          enabledExercises: selectedExercises,
          contextWords: contextWords.isNotEmpty ? contextWords : words,
        ),
      ),
    );
    if (result == true) {
      ref.invalidate(homeChaptersProvider);
      ref.invalidate(selectedChaptersStatsProvider);
    }
  }
}

// ─── Streak Badge ────────────────────────────────────────────────

class _StreakBadge extends ConsumerWidget {
  const _StreakBadge({required this.streak});

  final int streak;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final isActive = streak > 0;
    final color =
        isActive ? const Color(0xFFF97316) : context.themeTextSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.local_fire_department, size: 18, color: color),
          const SizedBox(width: 4),
          Text(
            AppTexts.streakDaysLabel(lang, streak),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Quick Action Chip ───────────────────────────────────────────

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
    required this.title,
    required this.count,
    this.countText,
    required this.color,
    required this.icon,
    this.showBadge = false,
    required this.onTap,
  });

  final String title;
  final int count;
  final String? countText;
  final Color color;
  final IconData icon;
  final bool showBadge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    Icon(icon, color: color, size: 18),
                    if (showBadge)
                      Positioned(
                        top: -4,
                        right: -4,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        countText ?? '$count',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: color,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      Text(
                        title,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: context.themeTextPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Greeting Text Easter Egg ────────────────────────────────────

class _GreetingText extends ConsumerStatefulWidget {
  const _GreetingText();

  @override
  ConsumerState<_GreetingText> createState() => _GreetingTextState();
}

class _GreetingTextState extends ConsumerState<_GreetingText> {
  int _tapCount = 0;

  void _handleTap() {
    setState(() {
      _tapCount++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final alternates = AppTexts.alternateGreetings(lang);
    String greeting = AppTexts.greetingText(lang);
    if (_tapCount >= 4 && alternates.isNotEmpty) {
      greeting = alternates[(_tapCount - 4) % alternates.length];
    }

    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: Text(
        greeting,
        style: Theme.of(context).textTheme.displayLarge?.copyWith(
              color: context.themeTextPrimary,
            ),
      ),
    );
  }
}

// ─── Selectable Chapter Tile ─────────────────────────────────────

class _SelectableChapterTile extends ConsumerWidget {
  const _SelectableChapterTile({
    required this.item,
    required this.isSelected,
    required this.onCheckboxChanged,
    required this.onTap,
  });

  final ChapterWithStats item;
  final bool isSelected;
  final VoidCallback onCheckboxChanged;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final wordCount = item.newCount + item.dueCount;

    return Card(
      elevation: 0,
      color: isSelected
          ? context.themePrimary.withValues(alpha: 0.05)
          : context.themeSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: isSelected
            ? BorderSide(
                color: context.themePrimary.withValues(alpha: 0.3), width: 1.5)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Opacity(
          opacity: 1.0,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Row(
              children: [
                // Checkbox
                SizedBox(
                  width: 40,
                  height: 40,
                  child: Checkbox(
                    value: isSelected,
                    onChanged: (_) => onCheckboxChanged(),
                    activeColor: context.themePrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                // Chapter icon
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: context.themePrimary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.folder_outlined,
                    color: context.themePrimary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                // Chapter name
                Expanded(
                  child: Text(
                    AppTexts.chapterTitle(
                        item.chapter.id, item.chapter.name, lang),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 16,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),

                IconButton(
                  icon: const Icon(Icons.videogame_asset, color: Colors.green),
                  tooltip: 'Minigame',
                  onPressed: () {
                    final completed = ref
                            .read(appSettingsStateProvider)
                            .value
                            ?.completedAdventureNodes ??
                        [];
                    int node = 0;
                    for (int i = 0; i < 4; i++) {
                      if (!completed.contains(
                          'chapter_${item.chapter.id}_node_$i')) {
                        node = i;
                        break;
                      }
                    }
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GameLessonScreen(
                          chapterId: item.chapter.id,
                          nodeIndex: node,
                        ),
                      ),
                    );
                  },
                ),
                if (wordCount > 0)
                  // Word count badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: context.themePrimary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$wordCount',
                      style: TextStyle(
                        color: context.themePrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  )
                else
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color:
                          context.statusColors.learned.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check,
                            size: 14, color: context.statusColors.learned),
                        const SizedBox(width: 2),
                        Text(
                          '0',
                          style: TextStyle(
                            color: context.statusColors.learned,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Sticky Bottom Bar ───────────────────────────────────────────

class _StickyBottomBar extends ConsumerWidget {
  const _StickyBottomBar({
    required this.wordCount,
    required this.onTap,
    required this.onPracticeTap,
  });

  final int wordCount;
  final VoidCallback onTap;
  final VoidCallback onPracticeTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    return Container(
      decoration: BoxDecoration(
        color: context.themeSurface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton(
                onPressed: onTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.themePrimary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  AppTexts.startLearningCount(lang, wordCount),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: onPracticeTap,
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.themePrimary,
                  minimumSize: const Size.fromHeight(56),
                  side: BorderSide(color: context.themePrimary, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: Text(
                  AppTexts.practiceSelected(lang),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
