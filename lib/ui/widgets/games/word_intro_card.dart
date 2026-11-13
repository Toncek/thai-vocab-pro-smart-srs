import 'package:thajcina/ui/widgets/syllable_xray_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/word_extension.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/data/models/script_element.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/script_mastery_service.dart';
import 'package:thajcina/ui/theme/app_theme.dart';

class WordIntroCard extends ConsumerStatefulWidget {
  final Word word;
  final VoidCallback onContinue;

  const WordIntroCard(
      {super.key, required this.word, required this.onContinue});

  @override
  ConsumerState<WordIntroCard> createState() => _WordIntroCardState();
}

class _WordIntroCardState extends ConsumerState<WordIntroCard> {
  bool _audioPlayed = false;
  bool _manuallyRevealed = false;

  @override
  void didUpdateWidget(covariant WordIntroCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.word.id != widget.word.id) {
      _audioPlayed = false;
      _manuallyRevealed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsStateProvider).value;
    final showPhonetics = settings?.showPhoneticsInGames ?? true;
    final autoPlay = settings?.autoPlayThaiOnReveal ?? true;

    if (!_audioPlayed && autoPlay) {
      _audioPlayed = true;
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) ref.read(ttsServiceProvider).speak(widget.word.th);
      });
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: IntrinsicHeight(
        child: Column(
          children: [
            const SizedBox(height: 8),
            Text(
              AppTexts.newWordHeader(ref.read(languageProvider)),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.blue.withValues(alpha: 0.1)
                      : Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: Colors.blue.withValues(alpha: 0.3), width: 2),
                  boxShadow: const [
                    BoxShadow(
                        color: Colors.black12,
                        blurRadius: 6,
                        offset: Offset(0, 3))
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.school, size: 40, color: Colors.blue),
                    const SizedBox(height: 8),
                    Text(
                      widget.word.th,
                      style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                          height: 1.3),
                      textAlign: TextAlign.center,
                    ),
                    if (showPhonetics || _manuallyRevealed) ...[
                      const SizedBox(height: 6),
                      Text(
                        widget.word.skph.isNotEmpty
                            ? widget.word.skph
                            : widget.word.czph,
                        style: TextStyle(
                            fontSize: 18,
                            color: context.themeTextSecondary,
                            fontStyle: FontStyle.italic),
                        textAlign: TextAlign.center,
                      ),
                    ] else ...[
                      FutureBuilder<PhoneticSupportLevel>(
                        future: ref
                            .read(scriptMasteryServiceProvider)
                            .getSupportLevelForWord(widget.word),
                        builder: (context, snapshot) {
                          final level =
                              snapshot.data ?? PhoneticSupportLevel.full;
                          if (level == PhoneticSupportLevel.full) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                widget.word.skph.isNotEmpty
                                    ? widget.word.skph
                                    : widget.word.czph,
                                style: TextStyle(
                                    fontSize: 18,
                                    color: context.themeTextSecondary,
                                    fontStyle: FontStyle.italic),
                                textAlign: TextAlign.center,
                              ),
                            );
                          } else if (level == PhoneticSupportLevel.reduced) {
                            return TextButton(
                              onPressed: () =>
                                  setState(() => _manuallyRevealed = true),
                              child: const Text('Zobraziť fonetiku',
                                  style: TextStyle(fontSize: 12)),
                            );
                          } else {
                            return TextButton.icon(
                              onPressed: () =>
                                  setState(() => _manuallyRevealed = true),
                              icon: const Icon(Icons.check_circle_outline,
                                  size: 14, color: Colors.green),
                              label: const Text(
                                  'Znaky ovládaš • Zobraziť fonetiku',
                                  style: TextStyle(
                                      fontSize: 12, color: Colors.green)),
                            );
                          }
                        },
                      ),
                    ],
                    const SizedBox(height: 10),
                    Text(
                      AppTexts.primaryText(ref.read(languageProvider),
                          widget.word.sk, widget.word.cz, widget.word.en),
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center,
                    ),
                    if (widget.word.th.length == 1)
                      FutureBuilder<ScriptCurriculum>(
                        future: ref
                            .read(vocabRepositoryProvider)
                            .getScriptCurriculum(),
                        builder: (context, snapshot) {
                          if (snapshot.hasData) {
                            final cons = snapshot.data!.consonants
                                .where((c) => c.char == widget.word.th)
                                .firstOrNull;
                            if (cons != null) {
                              final lang = ref.read(languageProvider);
                              final clsStr = cons.localizedClass(lang);
                              Color clsColor = context.thaiColors.midClass;
                              final lower = clsStr.toLowerCase();
                              if (lower.contains('stredná') ||
                                  lower.contains('střední')) {
                                clsColor = context.thaiColors.midClass;
                              }
                              if (lower.contains('vysoká')) {
                                clsColor = context.thaiColors.highClass;
                              }
                              if (lower.contains('nízka') ||
                                  lower.contains('nízká')) {
                                clsColor = context.thaiColors.lowClass;
                              }

                              return Column(
                                children: [
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: clsColor.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                          color:
                                              clsColor.withValues(alpha: 0.5)),
                                    ),
                                    child: Text(
                                      clsStr,
                                      style: TextStyle(
                                          color: clsColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12),
                                    ),
                                  ),
                                  if (AppTexts.kLookAlikePairs
                                      .containsKey(cons.char)) ...[
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: context.thaiColors.lowClass
                                            .withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                            color: context.thaiColors.lowClass
                                                .withValues(alpha: 0.5)),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                              Icons.warning_amber_rounded,
                                              size: 16,
                                              color: context.thaiColors.lowClass),
                                          const SizedBox(width: 6),
                                          Text(
                                            AppTexts.lookAlikeAlert(lang),
                                            style: TextStyle(
                                                color: context.thaiColors.lowClass,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            '${cons.char} vs ${AppTexts.kLookAlikePairs[cons.char]!.join(', ')}',
                                            style: const TextStyle(
                                                fontSize: 18, height: 1.8),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              );
                            }
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    const SizedBox(height: 12),
                    if (widget.word.parsedSyllables.isNotEmpty) ...[
                      const Divider(),
                      const SizedBox(height: 8),
                      SyllableXRayWidget(word: widget.word),
                      const SizedBox(height: 12),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          iconSize: 40,
                          icon: const Icon(Icons.volume_up, color: Colors.blue),
                          onPressed: () => ref
                              .read(ttsServiceProvider)
                              .speak(widget.word.th),
                        ),
                        const SizedBox(width: 24),
                        IconButton(
                          iconSize: 40,
                          icon: const Icon(Icons.pets, color: Colors.green),
                          onPressed: () => ref
                              .read(ttsServiceProvider)
                              .speak(widget.word.th, rate: 0.6), // slower rate
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: widget.onContinue,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(AppTexts.continueButton(ref.read(languageProvider)),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
