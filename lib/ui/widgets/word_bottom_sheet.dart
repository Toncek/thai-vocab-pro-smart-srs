import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/ui/widgets/syllable_xray_widget.dart';

class WordBottomSheet {
  static void show(BuildContext context, WidgetRef ref, Word word) {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.themeSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final lang = ref.read(languageProvider);
        final primaryText =
            AppTexts.primaryText(lang, word.sk, word.cz, word.en);
        final secondaryText =
            AppTexts.secondaryText(lang, word.sk, word.cz, word.en);
        final showSecondary = (lang == 'cs' || lang == 'en') &&
            secondaryText != primaryText &&
            secondaryText.isNotEmpty;
        final phonetics =
            (lang == 'sk' && word.skph.isNotEmpty) ? word.skph : word.czph;

        return SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Text(
                      phonetics,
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
                  Divider(height: 1, color: Theme.of(context).dividerColor),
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
                  const SizedBox(height: 32),
                  SyllableXRayWidget(word: word),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
