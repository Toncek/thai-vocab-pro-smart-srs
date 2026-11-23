import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/story_content_repository.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/srs_service.dart';
import 'package:thajcina/services/story_service.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/utils/language_helper.dart';

/// Modal bottom sheet presenting a Memory Echo card with NPC/regional context.
///
/// Sends the review rating directly to canonical [SrsService.review] and persists
/// via [VocabRepository.updateCardProgress].
class MemoryEchoSheet extends ConsumerStatefulWidget {
  final Word word;
  final CardProgressData progress;

  const MemoryEchoSheet({
    super.key,
    required this.word,
    required this.progress,
  });

  static Future<void> show(
    BuildContext context, {
    required Word word,
    required CardProgressData progress,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MemoryEchoSheet(word: word, progress: progress),
    );
  }

  @override
  ConsumerState<MemoryEchoSheet> createState() => _MemoryEchoSheetState();
}

class _MemoryEchoSheetState extends ConsumerState<MemoryEchoSheet> {
  bool _revealed = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(ttsServiceProvider).speak(widget.word.th);
    });
  }

  Future<void> _handleRating(int rating) async {
    if (_submitting) return;
    setState(() => _submitting = true);

    final srsService = ref.read(srsServiceProvider);
    final repo = ref.read(vocabRepositoryProvider);

    final updated = srsService.review(widget.progress, rating);
    await repo.updateCardProgress(updated);

    // Optional mild affinity bonus with chapter NPC (never penalized)
    final storyRepo = ref.read(storyContentRepositoryProvider);
    final act = storyRepo.getActForChapter(widget.word.chapterId);
    if (act != null && act.npcIds.isNotEmpty) {
      final npcId = act.npcIds.first;
      await ref.read(storyServiceProvider).applyAffinityDelta(npcId, 1);
    }

    if (mounted) {
      final lang = ref.read(languageProvider);
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppTexts.memoryRefreshed(lang)),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final storyRepo = ref.watch(storyContentRepositoryProvider);
    final act = storyRepo.getActForChapter(widget.word.chapterId);
    final npc = (act != null && act.npcIds.isNotEmpty)
        ? storyRepo.getNpcById(act.npcIds.first)
        : null;

    final translation = AppTexts.primaryText(
      lang,
      widget.word.sk,
      widget.word.cz,
      widget.word.en,
    );
    final phonetic = AppTexts.wordPhonetic(lang, widget.word);

    return Container(
      decoration: BoxDecoration(
        color: context.themeSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.history_edu_rounded,
                    color: Colors.purple, size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    AppTexts.memoryEchoTitle(lang),
                    style: GoogleFonts.sarabun(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.purple,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border:
                        Border.all(color: Colors.red.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    AppTexts.lapsesCountLabel(lang, widget.progress.lapseCount),
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.red),
                  ),
                ),
              ],
            ),
            if (npc != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.purple.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.purple.shade200,
                      child: Text(
                        npc.displayName.sk.characters.first,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.purple),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        AppTexts.memoryEchoNpcPrompt(
                          lang,
                          npc.displayName.forLocale(lang),
                        ),
                        style: TextStyle(
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                          color: context.themeTextPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            Center(
              child: Column(
                children: [
                  Text(
                    widget.word.th,
                    style: GoogleFonts.sarabun(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.volume_up_rounded,
                        color: Colors.purple),
                    onPressed: () =>
                        ref.read(ttsServiceProvider).speak(widget.word.th),
                  ),
                ],
              ),
            ),
            if (!_revealed) ...[
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => setState(() => _revealed = true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(AppTexts.revealMeaning(lang),
                    style:
                        const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ] else ...[
              const SizedBox(height: 8),
              Center(
                child: Column(
                  children: [
                    Text(
                      phonetic,
                      style: TextStyle(
                          fontSize: 16,
                          color: Colors.purple.shade700,
                          fontStyle: FontStyle.italic),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      translation,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                AppTexts.howWellDidYouRemember(lang),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Colors.grey),
              ),
              const SizedBox(height: 10),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  _ratingButton(0, AppTexts.ratingAgain(lang), Colors.red),
                  _ratingButton(2, AppTexts.ratingHard(lang), Colors.orange),
                  _ratingButton(3, AppTexts.ratingOk(lang), Colors.blue),
                  _ratingButton(4, AppTexts.ratingEasy(lang), Colors.green),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _ratingButton(int rating, String label, Color color) {
    return ElevatedButton(
      onPressed: _submitting ? null : () => _handleRating(rating),
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.15),
        foregroundColor: color,
        elevation: 0,
        side: BorderSide(color: color.withValues(alpha: 0.5)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        minimumSize: const Size(0, 44),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}
