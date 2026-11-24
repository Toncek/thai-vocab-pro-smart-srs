import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/story_content_repository.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/story_service.dart';
import 'package:thajcina/utils/language_helper.dart';

class NpcRapportSheet extends ConsumerWidget {
  const NpcRapportSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const NpcRapportSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storyRepo = ref.watch(storyContentRepositoryProvider);
    final storyService = ref.watch(storyServiceProvider);
    final lang = ref.watch(languageProvider);
    final npcs = storyRepo.npcs;

    return FutureBuilder<List<NpcAffinityData>>(
      future: storyService.getAllNpcAffinities(),
      builder: (context, snapshot) {
        final affinityMap = {
          for (final a in snapshot.data ?? <NpcAffinityData>[]) a.npcId: a
        };

        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.4,
          maxChildSize: 0.9,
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
                        const Icon(Icons.people_alt_rounded,
                            color: Colors.teal),
                        const SizedBox(width: 8),
                        Text(
                          AppTexts.npcRapportTitle(lang),
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: npcs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final npc = npcs[index];
                        final aff = affinityMap[npc.id];
                        final score = aff?.score ?? 0;
                        final stage = aff?.relationshipStage ?? 'stranger';
                        final fallbackAvatar = CircleAvatar(
                          radius: 24,
                          backgroundColor: Colors.teal.shade100,
                          child: Text(
                            npc.nameTh.isNotEmpty
                                ? npc.nameTh.characters.first
                                : '?',
                            style: GoogleFonts.sarabun(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        );

                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: Colors.grey.withValues(alpha: 0.2)),
                          ),
                          child: Row(
                            children: [
                              npc.portraitAsset.isNotEmpty
                                  ? ClipOval(
                                      child: Image.asset(
                                        npc.portraitAsset,
                                        width: 48,
                                        height: 48,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            fallbackAvatar,
                                      ),
                                    )
                                  : fallbackAvatar,
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          npc.displayName.forLocale(lang),
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          npc.nameTh,
                                          style: GoogleFonts.sarabun(
                                              fontSize: 12,
                                              color: Colors.grey.shade600),
                                        ),
                                        const Spacer(),
                                        _buildStageBadge(stage, lang),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      npc.role,
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600),
                                    ),
                                    const SizedBox(height: 8),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        value: (score / 100).clamp(0.0, 1.0),
                                        minHeight: 6,
                                        backgroundColor: Colors.grey.shade200,
                                        valueColor:
                                            const AlwaysStoppedAnimation<Color>(
                                                Colors.teal),
                                      ),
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

  Widget _buildStageBadge(String stage, String lang) {
    Color bg;
    Color fg;
    final String label = AppTexts.relationshipStageLabel(lang, stage);

    switch (stage) {
      case 'confidant':
        bg = Colors.amber.shade100;
        fg = Colors.amber.shade900;
        break;
      case 'friend':
        bg = Colors.teal.shade100;
        fg = Colors.teal.shade900;
        break;
      case 'acquaintance':
        bg = Colors.blue.shade100;
        fg = Colors.blue.shade900;
        break;
      default:
        bg = Colors.grey.shade200;
        fg = Colors.grey.shade700;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Text(label,
          style:
              TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: fg)),
    );
  }
}
