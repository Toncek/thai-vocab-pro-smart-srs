import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/chapter_stats.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/ui/screens/study_screen.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/utils/language_helper.dart';

class ChapterDetailScreen extends ConsumerStatefulWidget {
  const ChapterDetailScreen({
    required this.chapterId,
    required this.chapterName,
    super.key,
  });

  final int chapterId;
  final String chapterName;

  @override
  ConsumerState<ChapterDetailScreen> createState() => _ChapterDetailScreenState();
}

class _ChapterDetailScreenState extends ConsumerState<ChapterDetailScreen> {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageNotifierProvider);
    final primaryText = AppTexts.primaryText(lang, word.sk, word.cz);
    final secondaryText = AppTexts.secondaryText(lang, secondaryText, word.cz);
    final showSecondary = secondaryText != primaryText && secondaryText.isNotEmpty;
    final wordsAsync = ref.watch(chapterWordsProvider(widget.chapterId));
    final progressAsync = ref.watch(chapterProgressProvider(widget.chapterId));
    final statsAsync = ref.watch(chapterStatsProvider(widget.chapterId));
    final lang = ref.watch(languageNotifierProvider);
    final lang = ref.watch(languageNotifierProvider);
    final lang = ref.watch(languageNotifierProvider);
    final lang = ref.watch(languageNotifierProvider);
    final lang = ref.watch(languageNotifierProvider);
    final lang = ref.watch(languageNotifierProvider);
    final lang = ref.watch(languageNotifierProvider);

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
            data: (stats) => _buildContent(context, words, progressMap, stats),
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
  ) {
    final hasWordsToReview = stats.due > 0;
    final canPracticeAll = words.isNotEmpty;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.chapterName,
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontSize: 36,
                      ),
                ),
                const SizedBox(height: 24),
                // Primary Actions
                ElevatedButton(
                  onPressed: hasWordsToReview ? () => _startReview(context, dueOnly: true) : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.themePrimary,
                  ),
                  child: Text(hasWordsToReview ? 'Spustiť opakovanie (${stats.due})' : 'Všetko zopakované 🎉'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: canPracticeAll ? () => _startReview(context, dueOnly: false) : null,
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
                  child: Text('Precvičiť celú kategóriu'),
                ),
                const SizedBox(height: 32),

                // Stats Grid
                Text(
                  'Štatistiky',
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
                    _StatCard(label: AppTexts.newCards(lang), count: stats.newWords, color: context.statusColors.newCards),
                    _StatCard(label: AppTexts.dueCards(lang), count: stats.due, color: context.statusColors.reviewDue),
                    _StatCard(label: 'Učím sa', count: stats.learning, color: const Color(0xFF3B82F6)),
                    _StatCard(label: AppTexts.learnedCards(lang), count: stats.learned, color: context.statusColors.learned),
                    GestureDetector(
                      onLongPress: stats.hidden > 0 ? () => _confirmResetHidden(context) : null,
                      child: _StatCard(label: 'Skryté', count: stats.hidden, color: context.statusColors.hidden),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                
                Text(
                  'Slovíčka',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        
        // Vocabulary List
        if (words.isEmpty)
          const SliverFillRemaining(
            child: Center(child: Text('Žiadne slová v tejto kategórii.')),
          )
        else
          SliverPadding(
            padding: EdgeInsets.only(left: 24, right: 24, bottom: 40),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final word = words[index];
                  final progress = progressMap[word.id];
                  final isHidden = progress?.isHidden == true;
                  
                  return Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: _WordRow(
                      word: word,
                      isHidden: isHidden,
                      onTap: () => _showWordBottomSheet(context, word),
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

  Future<void> _startReview(BuildContext context, {required bool dueOnly}) async {
    final words = dueOnly
        ? await ref.read(vocabRepositoryProvider).getAllDueWords()
        : await ref.read(vocabRepositoryProvider).getStudyWordsForChapter(widget.chapterId);

    if (!context.mounted) return;

    if (words.isEmpty) return;

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StudyScreen(
          words: words,
          chapterName: widget.chapterName,
        ),
      ),
    );

    ref.invalidate(chapterWordsProvider(widget.chapterId));
    ref.invalidate(chapterStatsProvider(widget.chapterId));
    ref.invalidate(homeChaptersProvider);
  }

  void _confirmResetHidden(BuildContext context) {
    showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Obnoviť skryté karty?'),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text('Tieto kartičky sa znovu zobrazia pri opakovaní.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Zrušiť', style: TextStyle(color: context.themeTextSecondary)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 48), // Shorter for dialog
              ),
              child: Text('Obnoviť'),
            ),
          ],
        );
      },
    ).then((confirmed) {
      if (confirmed == true) {
        ref.read(vocabRepositoryProvider).resetHiddenWordsInChapter(widget.chapterId);
      }
    });
  }

  void _showWordBottomSheet(BuildContext context, Word word) {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.themeSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final lang = ref.read(languageNotifierProvider);
        final primaryText = AppTexts.primaryText(lang, word.sk, word.cz);
        final secondaryText = AppTexts.secondaryText(lang, secondaryText, word.cz);
        final showSecondary = secondaryText != primaryText && secondaryText.isNotEmpty;
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(24, 32, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Text(
                    word.czph,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: context.themePrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                if (word.th.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      word.th,
                      style: GoogleFonts.sarabun(
                        fontSize: 24,
                        color: context.themeTextSecondary,
                        fontWeight: FontWeight.w500,
                        height: 1.8,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                Divider(height: 1, color: Color(0xFFE2E8F0)),
                const SizedBox(height: 32),
                Center(
                  child: Text(
                    primaryText,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: context.themeTextPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                if (showSecondary) ...[
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      secondaryText,
                      style: TextStyle(
                        fontSize: 16,
                        fontStyle: FontStyle.italic,
                        color: context.themeTextSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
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
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageNotifierProvider);
    final primaryText = AppTexts.primaryText(lang, word.sk, word.cz);
    final secondaryText = AppTexts.secondaryText(lang, secondaryText, word.cz);
    final showSecondary = secondaryText != primaryText && secondaryText.isNotEmpty;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
    final lang = ref.watch(languageNotifierProvider);
    final primaryText = AppTexts.primaryText(lang, word.sk, word.cz);
    final secondaryText = AppTexts.secondaryText(lang, secondaryText, word.cz);
    final showSecondary = secondaryText != primaryText && secondaryText.isNotEmpty;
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
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
                              decoration: isHidden ? TextDecoration.lineThrough : null,
                            ),
                      ),
                      if (showSecondary) ...[
                        const SizedBox(height: 2),
                        Text(
                          secondaryText,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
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
                        word.czph,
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