import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thajcina/data/models/script_element.dart';
import 'package:thajcina/ui/theme/app_theme.dart';

class TraiyangConsonantCard extends StatelessWidget {
  final ScriptConsonant consonant;

  const TraiyangConsonantCard({super.key, required this.consonant});

  Color _getClassColor(BuildContext context, String toneClass) {
    final tc = toneClass.toLowerCase();
    if (tc == 'mid' || tc == 'stredná' || tc == 'střední') {
      return Colors.green.shade600;
    } else if (tc == 'high' || tc == 'vysoká') {
      return Colors.orange.shade600;
    } else if (tc == 'low' || tc == 'nízka' || tc == 'nízká') {
      return Colors.blue.shade600;
    }
    return context.themePrimary;
  }

  @override
  Widget build(BuildContext context) {
    final classColor = _getClassColor(
        context,
        consonant.toneClass.isNotEmpty
            ? consonant.toneClass
            : consonant.consonantClass);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: classColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: classColor.withValues(alpha: 0.5)),
                  ),
                  child: Text(
                    consonant.consonantClass,
                    style: TextStyle(
                      color: classColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                if (consonant.traiyangMnemonicHint.isNotEmpty)
                  Icon(
                    Icons.lightbulb_outline,
                    color: Colors.amber.shade600,
                    size: 20,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              consonant.char,
              style: GoogleFonts.sarabun(
                fontSize: 64,
                height: 1.2,
                color: context.themeTextPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              consonant.name,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: context.themeTextPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            if (consonant.initial.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  consonant.initial,
                  style: TextStyle(
                    fontSize: 14,
                    color: context.themeTextSecondary,
                  ),
                ),
              ),
            if (consonant.traiyangMnemonicHint.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 16),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  consonant.traiyangMnemonicHint,
                  style: TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: context.themeTextSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
