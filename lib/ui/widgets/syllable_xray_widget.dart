import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/word_extension.dart';
import 'package:thajcina/data/models/syllable_breakdown.dart';

class SyllableXRayWidget extends StatelessWidget {
  final Word word;

  const SyllableXRayWidget({required this.word, super.key});

  @override
  Widget build(BuildContext context) {
    final syllables = word.parsedSyllables;
    if (syllables.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text(
          'Rozklad slova',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: syllables.map((s) => _buildSyllableCard(context, s)).toList(),
        ),
      ],
    );
  }

  Widget _buildSyllableCard(BuildContext context, SyllableBreakdown s) {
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
              style: GoogleFonts.sarabun(fontSize: 22, height: 1.5),
              children: [
                if (s.initialConsonantChar.isNotEmpty)
                  TextSpan(text: s.initialConsonantChar, style: const TextStyle(color: Colors.blue)),
                if (s.vowelPatternChar.isNotEmpty)
                  TextSpan(text: s.vowelPatternChar, style: const TextStyle(color: Colors.orange)),
                if (s.finalConsonantChar.isNotEmpty)
                  TextSpan(text: s.finalConsonantChar, style: const TextStyle(color: Colors.green)),
                if (s.toneMark.isNotEmpty)
                  TextSpan(text: s.toneMark, style: const TextStyle(color: Colors.purple)),
              ],
            ),
          ),
          if (s.isImplicitVowel) ...[
            const SizedBox(height: 2),
            Text(s.vowelExplanation, style: const TextStyle(fontSize: 12, color: Colors.orange, fontStyle: FontStyle.italic)),
          ],
          const SizedBox(height: 4),
          Text(
            s.transcribedSyllable,
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }


}
