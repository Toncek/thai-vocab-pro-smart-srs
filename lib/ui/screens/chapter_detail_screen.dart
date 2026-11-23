import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/chapter_stats.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/ui/screens/study_screen.dart';
import 'package:thajcina/ui/screens/game_lesson_screen.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/ui/widgets/word_bottom_sheet.dart';
import 'package:thajcina/ui/widgets/srs_exercise_picker_dialog.dart';
import 'package:thajcina/data/models/script_element.dart';

class ChapterDetailScreen extends ConsumerStatefulWidget {
  const ChapterDetailScreen({
    required this.chapterId,
    required this.chapterName,
    super.key,
  });

  final int chapterId;
  final String chapterName;

  @override
  ConsumerState<ChapterDetailScreen> createState() =>
      _ChapterDetailScreenState();
}

class _ChapterDetailScreenState extends ConsumerState<ChapterDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final wordsAsync = ref.watch(chapterWordsProvider(widget.chapterId));
    final progressAsync = ref.watch(chapterProgressProvider(widget.chapterId));
    final statsAsync = ref.watch(chapterStatsProvider(widget.chapterId));
    final lang = ref.watch(languageProvider);
    final scriptModulesAsync = ref.watch(scriptModulesProvider);

    // Find matching script module
    ScriptModule? matchingModule;
    scriptModulesAsync.whenData((curriculum) {
      for (final m in curriculum.scriptModules) {
        if (m.chapterId == widget.chapterId) {
          matchingModule = m;
          break;
        }
      }
    });

    return Scaffold(
      backgroundColor: context.themeBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: context.themeTextPrimary,
        centerTitle: true,
      ),
      body: wordsAsync.when(
        data: (words) => progressAsync.when(
          data: (progressMap) => statsAsync.when(
            data: (stats) => _buildContent(
                context, words, progressMap, stats, lang, matchingModule),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    List<Word> words,
    Map<int, CardProgressData> progressMap,
    ChapterStats stats,
    String lang,
    ScriptModule? matchingModule,
  ) {
    final hasWordsToReview = stats.due > 0;
    final canPracticeAll = words.isNotEmpty;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppTexts.chapterTitle(
                      widget.chapterId, widget.chapterName, lang),
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontSize: 36,
                      ),
                ),
                const SizedBox(height: 24),
                // Primary Actions
                ElevatedButton(
                  onPressed: hasWordsToReview
                      ? () => _startReview(context, dueOnly: true)
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.themePrimary,
                  ),
                  child: Text(hasWordsToReview
                      ? AppTexts.startReviewCount(lang, stats.due)
                      : AppTexts.allReviewedMessage(lang)),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: canPracticeAll
                      ? () => _startReview(context, dueOnly: false)
                      : null,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.themePrimary,
                    side: BorderSide(color: context.themePrimary, width: 2),
                    minimumSize: const Size.fromHeight(56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    textStyle: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: Text(AppTexts.practiceWholeCategory(lang)),
                ),
                const SizedBox(height: 32),

                // Stats Grid
                Text(
                  AppTexts.statisticsHeader(lang),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 2.5,
                  children: [
                    _StatCard(
                        label: AppTexts.newCards(lang),
                        count: stats.newWords,
                        color: context.statusColors.newCards),
                    _StatCard(
                        label: AppTexts.dueCards(lang),
                        count: stats.due,
                        color: context.statusColors.reviewDue),
                    _StatCard(
                        label: AppTexts.chapterStatusLearning(lang),
                        count: stats.learning,
                        color: const Color(0xFF3B82F6)),
                    _StatCard(
                        label: AppTexts.learnedCards(lang),
                        count: stats.learned,
                        color: context.statusColors.learned),
                    GestureDetector(
                      onLongPress: stats.hidden > 0
                          ? () => _confirmResetHidden(context)
                          : null,
                      child: _StatCard(
                          label: AppTexts.hiddenLabel(lang),
                          count: stats.hidden,
                          color: context.statusColors.hidden),
                    ),
                  ],
                ),
                const SizedBox(height: 40),

                Text(
                  AppTexts.wordsLabel(lang),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),

        // Script Learning Section
        if (matchingModule != null && matchingModule.consonants.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => GameLessonScreen(
                          chapterId: widget.chapterId, nodeIndex: 0),
                    ),
                  );
                },
                icon: const Icon(Icons.draw),
                label: Text(AppTexts.scriptAndReading(lang)),
              ),
            ),
          ),

        // Vocabulary List
        if (words.isEmpty)
          SliverFillRemaining(
            child: Center(child: Text(AppTexts.noWordsInCategory(lang))),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.only(left: 24, right: 24, bottom: 40),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final word = words[index];
                  final progress = progressMap[word.id];
                  final isHidden = progress?.isHidden == true;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _WordRow(
                      word: word,
                      isHidden: isHidden,
                      onTap: () => WordBottomSheet.show(context, ref, word),
                    ),
                  );
                },
                childCount: words.length,
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _startReview(BuildContext context,
      {required bool dueOnly}) async {
    final selectedExercises = await SrsExercisePickerDialog.show(context, ref);
    if (selectedExercises == null || !context.mounted) return;

    final repo = ref.read(vocabRepositoryProvider);
    final words = dueOnly
        ? await repo.getAllDueWords()
        : await repo.getStudyWordsForChapter(widget.chapterId);

    if (!context.mounted) return;

    if (words.isEmpty) return;

    final contextWords = await repo.getWordsForChapter(widget.chapterId);
    if (!context.mounted) return;

    final lang = ref.read(languageProvider);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StudyScreen(
          words: words,
          chapterName:
              AppTexts.chapterTitle(widget.chapterId, widget.chapterName, lang),
          enabledExercises: selectedExercises,
          contextWords: contextWords.isNotEmpty ? contextWords : words,
        ),
      ),
    );

    ref.invalidate(chapterWordsProvider(widget.chapterId));
    ref.invalidate(chapterStatsProvider(widget.chapterId));
    ref.invalidate(homeChaptersProvider);
  }

  void _confirmResetHidden(BuildContext context) {
    final lang = ref.read(languageProvider);
    showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(AppTexts.restoreHiddenCardsTitle(lang)),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(AppTexts.restoreHiddenCardsBody(lang)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(AppTexts.cancel(lang),
                  style: TextStyle(color: context.themeTextSecondary)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 48), // Shorter for dialog
              ),
              child: Text(AppTexts.restore(lang)),
            ),
          ],
        );
      },
    ).then((confirmed) {
      if (confirmed == true) {
        ref
            .read(vocabRepositoryProvider)
            .resetHiddenWordsInChapter(widget.chapterId);
      }
    });
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: context.themeTextSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WordRow extends ConsumerWidget {
  const _WordRow({
    required this.word,
    required this.isHidden,
    required this.onTap,
  });

  final Word word;
  final bool isHidden;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final primaryText = AppTexts.primaryText(lang, word.sk, word.cz, word.en);
    final secondaryText =
        AppTexts.secondaryText(lang, word.sk, word.cz, word.en);
    final showSecondary =
        secondaryText != primaryText && secondaryText.isNotEmpty;
    return Card(
      elevation: 0,
      color: context.themeSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Opacity(
          opacity: isHidden ? 0.5 : 1.0,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        primaryText,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              decoration:
                                  isHidden ? TextDecoration.lineThrough : null,
                            ),
                      ),
                      if (showSecondary) ...[
                        const SizedBox(height: 2),
                        Text(
                          secondaryText,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: context.themeTextSecondary,
                                    fontStyle: FontStyle.italic,
                                  ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        AppTexts.wordPhonetic(lang, word),
                        style: TextStyle(
                          color: context.themePrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.right,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        word.th,
                        style: GoogleFonts.sarabun(
                          color: context.themeTextSecondary,
                          fontSize: 14,
                          height: 1.8,
                        ),
                        textAlign: TextAlign.right,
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
