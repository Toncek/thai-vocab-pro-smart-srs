import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/word_extension.dart';
import 'package:thajcina/data/models/syllable_breakdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/ui/theme/app_theme.dart';

class SyllableXRayWidget extends ConsumerWidget {
  final Word word;

  const SyllableXRayWidget({required this.word, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syllables = word.parsedSyllables;
    if (syllables.isEmpty) {
      return const SizedBox.shrink();
    }
    final lang = ref.watch(languageProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          AppTexts.syllableBreakdownTitle(lang),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: context.themeTextSecondary,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: syllables
              .map((s) => _buildSyllableCard(context, ref, s))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildSyllableCard(
      BuildContext context, WidgetRef ref, SyllableBreakdown s) {
    bool isLive = true;
    if (s.finalConsonantChar.isNotEmpty) {
      isLive = const {'ม', 'น', 'ง', 'ย', 'ว', 'ณ', 'ญ', 'ร', 'ล', 'ฬ'}
          .contains(s.finalConsonantChar);
    } else {
      final bool isShort = s.isImplicitVowel ||
          const {'ะ', 'ิ', 'ึ', 'ุ', '็', 'ั'}
              .any((c) => s.vowelPatternChar.contains(c));
      isLive = !isShort;
    }
    final lang = ref.watch(languageProvider);
    final pillColor =
        isLive ? context.thaiColors.liveSyllable : context.thaiColors.deadSyllable;
    final pillText =
        isLive ? AppTexts.liveSyllable(lang) : AppTexts.deadSyllable(lang);
    final pillTooltip = isLive
        ? AppTexts.liveSyllableTooltip(lang)
        : AppTexts.deadSyllableTooltip(lang);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          RichText(
            text: TextSpan(
              style: GoogleFonts.sarabun(fontSize: 22, height: 1.7),
              children: _buildSyllableSpans(context, s),
            ),
          ),
          Tooltip(
            message: pillTooltip,
            child: Container(
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: pillColor.withValues(alpha: 0.15),
                border: Border.all(color: pillColor.withValues(alpha: 0.5)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(pillText,
                  style: TextStyle(
                      fontSize: 10,
                      color: pillColor,
                      fontWeight: FontWeight.bold)),
            ),
          ),
          if (s.isImplicitVowel) ...[
            const SizedBox(height: 2),
            Text(s.localizedVowelExplanation(lang),
                style: TextStyle(
                    fontSize: 12,
                    color: context.thaiColors.implicitNote,
                    fontStyle: FontStyle.italic)),
          ],
          const SizedBox(height: 4),
          Text(
            s.transcribedFor(lang),
            style: TextStyle(fontSize: 14, color: context.themeTextSecondary),
          ),
        ],
      ),
    );
  }

  List<TextSpan> _buildSyllableSpans(BuildContext context, SyllableBreakdown s) {
    final spans = <TextSpan>[];

    final initialList = s.initialConsonantChar.split('');
    final vowelList = s.vowelPatternChar.split('');
    final finalList = s.finalConsonantChar.split('');
    final toneList = s.toneMark.split('');

    for (var i = 0; i < s.rawSyllable.length; i++) {
      final char = s.rawSyllable[i];

      Color color = context.themeTextSecondary;

      if (toneList.contains(char)) {
        color = Colors.purple;
        toneList.remove(char);
      } else if (vowelList.contains(char)) {
        color = context.thaiColors.implicitNote;
        vowelList.remove(char);
      } else if (initialList.contains(char)) {
        color = Colors.blue;
        initialList.remove(char);
      } else if (finalList.contains(char)) {
        color = Colors.green;
        finalList.remove(char);
      }

      spans.add(TextSpan(text: char, style: TextStyle(color: color)));
    }

    return spans;
  }
}
