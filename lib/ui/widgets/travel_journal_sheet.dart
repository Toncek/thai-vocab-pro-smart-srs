import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/story_content_repository.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/story_service.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/utils/language_helper.dart';

class TravelJournalSheet extends ConsumerWidget {
  const TravelJournalSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const TravelJournalSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storyRepo = ref.watch(storyContentRepositoryProvider);
    final storyService = ref.watch(storyServiceProvider);
    final lang = ref.watch(languageProvider);
    final artifacts = storyRepo.curriculum?.journalArtifacts ?? [];

    return FutureBuilder<List<StoryJournalEntry>>(
      future: storyService.getUnlockedJournalEntries(),
      builder: (context, snapshot) {
        final unlockedSet = {
          for (final entry in snapshot.data ?? <StoryJournalEntry>[])
            entry.artifactId
        };

        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 12, bottom: 8),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.book_outlined, color: Colors.teal),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            AppTexts.travelJournalTitle(lang),
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${unlockedSet.length} / ${artifacts.length}',
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.teal),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: artifacts.isEmpty
                        ? Center(child: Text(AppTexts.noJournalEntries(lang)))
                        : ListView.separated(
                            controller: scrollController,
                            padding: const EdgeInsets.all(16),
                            itemCount: artifacts.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final artifact = artifacts[index];
                              final isUnlocked =
                                  unlockedSet.contains(artifact.id);

                              return Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).cardColor,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isUnlocked
                                        ? Colors.teal.withValues(alpha: 0.3)
                                        : Colors.grey.withValues(alpha: 0.2),
                                    width: isUnlocked ? 1.5 : 1,
                                  ),
                                ),
                                child: isUnlocked
                                    ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(Icons.verified,
                                                  size: 18, color: Colors.teal),
                                              const SizedBox(width: 6),
                                              Expanded(
                                                child: Text(
                                                  artifact.title
                                                      .forLocale(lang),
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 16),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                AppTexts.chapterShort(
                                                    lang, artifact.chapterId),
                                                style: TextStyle(
                                                    fontSize: 12,
                                                    color: context
                                                        .themeTextSecondary),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            artifact.description
                                                .forLocale(lang),
                                            style: TextStyle(
                                                fontSize: 13,
                                                color:
                                                    context.themeTextSecondary),
                                          ),
                                          if (artifact
                                              .thaiContent.isNotEmpty) ...[
                                            const SizedBox(height: 10),
                                            Wrap(
                                              spacing: 8,
                                              runSpacing: 6,
                                              children: artifact.thaiContent
                                                  .map((th) {
                                                return ActionChip(
                                                  avatar: const Icon(
                                                      Icons.volume_up,
                                                      size: 14,
                                                      color: Colors.teal),
                                                  label: Text(th,
                                                      style:
                                                          GoogleFonts.sarabun(
                                                              fontSize: 14)),
                                                  onPressed: () {
                                                    ref
                                                        .read(
                                                            ttsServiceProvider)
                                                        .speak(th);
                                                  },
                                                );
                                              }).toList(),
                                            ),
                                          ],
                                        ],
                                      )
                                    : Row(
                                        children: [
                                          Icon(Icons.lock_outline,
                                              size: 22,
                                              color: Colors.grey.shade400),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  artifact.title
                                                      .forLocale(lang),
                                                  style: TextStyle(
                                                      color:
                                                          Colors.grey.shade500,
                                                      fontWeight:
                                                          FontWeight.w600),
                                                ),
                                                Text(
                                                  AppTexts.unlocksAfterChapter(
                                                      lang, artifact.chapterId),
                                                  style: TextStyle(
                                                      fontSize: 12,
                                                      color:
                                                          Colors.grey.shade400),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
