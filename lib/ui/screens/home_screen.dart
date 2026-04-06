import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thai_vocab_pro/data/models/chapter_with_stats.dart';
import 'package:thai_vocab_pro/data/repositories/vocab_repository.dart';
import 'package:thai_vocab_pro/ui/screens/chapter_detail_screen.dart';
import 'package:thai_vocab_pro/ui/screens/study_screen.dart';
import 'package:thai_vocab_pro/ui/view_models/home_view_model.dart';

const Color _kTeal = Color(0xFF00897B);
const Color _kBlue = Color(0xFF2196F3);
const Color _kOrange = Color(0xFFFB8C00);

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chaptersAsync = ref.watch(homeChaptersProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: _kTeal,
        foregroundColor: Colors.white,
        title: const Text('Thai Vocab'),
      ),
      body: chaptersAsync.when(
        data: (chapters) {
          final totalDue = chapters.fold<int>(0, (sum, c) => sum + c.dueCount);
          final totalNew = chapters.fold<int>(0, (sum, c) => sum + c.newCount);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: _HomeActionCard(
                        color: _kBlue,
                        icon: Icons.fiber_new,
                        title: 'Nové slovíčka',
                        count: totalNew,
                        subtitle: 'Ešte nenaštudované',
                        onTap: totalNew > 0
                            ? () => _openNewWords(context, ref)
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _HomeActionCard(
                        color: _kOrange,
                        icon: Icons.replay,
                        title: 'Na opakovanie',
                        count: totalDue,
                        subtitle: 'Čaká na opakovanie',
                        onTap: totalDue > 0
                            ? () => _openDueWords(context, ref)
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: chapters.isEmpty
                    ? const Center(child: Text('No chapters yet.'))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: chapters.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = chapters[index];
                          return _ChapterTile(
                            item: item,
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
                          );
                        },
                      ),
              ),
            ],
          );
        },
        loading: () => const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: SizedBox(
                height: 120,
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
            Expanded(child: Center(child: CircularProgressIndicator())),
          ],
        ),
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
                  'Could not load chapters',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  '$error',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openNewWords(BuildContext context, WidgetRef ref) async {
    final words = await ref.read(vocabRepositoryProvider).getAllNewWords(limit: 20);
    if (!context.mounted) return;
    if (words.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Žiadne nové slovíčka.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StudyScreen(words: words, chapterName: 'Nové slovíčka'),
      ),
    );
  }

  Future<void> _openDueWords(BuildContext context, WidgetRef ref) async {
    final words = await ref.read(vocabRepositoryProvider).getAllDueWords();
    if (!context.mounted) return;
    if (words.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Žiadne karty na opakovanie.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StudyScreen(words: words, chapterName: 'Na opakovanie'),
      ),
    );
  }
}

class _HomeActionCard extends StatelessWidget {
  const _HomeActionCard({
    required this.color,
    required this.icon,
    required this.title,
    required this.count,
    required this.subtitle,
    required this.onTap,
  });

  final Color color;
  final IconData icon;
  final String title;
  final int count;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: enabled ? color : color.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: Colors.white, size: 28),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '$count',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChapterTile extends StatelessWidget {
  const _ChapterTile({required this.item, required this.onTap});

  final ChapterWithStats item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final due = item.dueCount;
    final badgeColor = due > 0 ? Colors.orange : Colors.green;
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  item.chapter.name,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: badgeColor.withValues(alpha: 0.5)),
                ),
                child: Text(
                  '${item.learnedCount}/${item.totalCount}',
                  style: TextStyle(
                    color: due > 0 ? Colors.orange.shade900 : Colors.green.shade900,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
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
