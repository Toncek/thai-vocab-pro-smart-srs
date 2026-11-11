import 'package:flutter/material.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/widgets/syllable_xray_widget.dart';

/// Tap to flip between Czech/Slovak (front) and phonetics + Thai (back).
class FlashcardWidget extends ConsumerStatefulWidget {
  const FlashcardWidget(
      {required this.word, this.onFlip, this.stage, super.key});
  final int? stage;

  final Word word;
  final void Function(bool isFlipped)? onFlip;

  @override
  ConsumerState<FlashcardWidget> createState() => _FlashcardWidgetState();
}

class _FlashcardWidgetState extends ConsumerState<FlashcardWidget> {
  bool _isFlipped = false;
  bool _showHint = false;

  Word get w => widget.word;

  @override
  Widget build(BuildContext context) {
    final showPhonetics =
        ref.watch(appSettingsStateProvider).value?.showPhoneticsInGames ?? true;
    final shouldHidePhonetics = !showPhonetics || (widget.stage ?? 0) >= 3;
    return Material(
      elevation: 4,
      borderRadius: BorderRadius.circular(16),
      color: context.themeSurface,
      child: InkWell(
        onTap: () {
          setState(() => _isFlipped = !_isFlipped);
          widget.onFlip?.call(_isFlipped);
          if (_isFlipped) {
            ref.read(ttsServiceProvider).speak(w.th);
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 250),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: SizedBox(
              width: double.infinity,
              child: _isFlipped
                  ? _BackFace(
                      word: w,
                      czphColor: context.themePrimary,
                      thaiTextStyle: GoogleFonts.sarabun(
                        fontSize: 24,
                        color: context.themeTextSecondary,
                        height: 1.8,
                      ),
                      onPlayAudio: () =>
                          ref.read(ttsServiceProvider).speak(w.th),
                      shouldHidePhonetics: shouldHidePhonetics,
                      showHint: _showHint,
                      onShowHint: () => setState(() => _showHint = true),
                    )
                  : Center(child: Consumer(builder: (context, ref, _) {
                      final lang = ref.watch(languageProvider);
                      final primaryText =
                          AppTexts.primaryText(lang, w.sk, w.cz, w.en);
                      final secondaryText =
                          AppTexts.secondaryText(lang, w.sk, w.cz, w.en);
                      return _FrontFace(
                          primaryText: primaryText,
                          secondaryText: secondaryText);
                    })),
            ),
          ),
        ),
      ),
    );
  }
}

class _FrontFace extends StatelessWidget {
  const _FrontFace({required this.primaryText, required this.secondaryText});

  final String primaryText;
  final String secondaryText;

  @override
  Widget build(BuildContext context) {
    final showSecondary =
        secondaryText.isNotEmpty && secondaryText != primaryText;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          primaryText,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: context.themeTextPrimary,
            height: 1.2,
          ),
        ),
        if (showSecondary) ...[
          const SizedBox(height: 12),
          Text(
            secondaryText,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontStyle: FontStyle.italic,
              color: context.themeTextSecondary,
              height: 1.25,
            ),
          ),
        ],
      ],
    );
  }
}

class _BackFace extends ConsumerWidget {
  const _BackFace({
    required this.word,
    required this.czphColor,
    required this.thaiTextStyle,
    required this.onPlayAudio,
    required this.shouldHidePhonetics,
    required this.showHint,
    required this.onShowHint,
  });

  final Word word;
  final Color czphColor;
  final TextStyle thaiTextStyle;
  final VoidCallback onPlayAudio;
  final bool shouldHidePhonetics;
  final bool showHint;
  final VoidCallback onShowHint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showSkph = word.skph != word.czph;
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          top: 0,
          right: 0,
          child: IconButton(
            icon: const Icon(Icons.volume_up),
            onPressed: onPlayAudio,
            color: context.themeTextSecondary,
          ),
        ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (shouldHidePhonetics && !showHint)
                InkWell(
                  onTap: onShowHint,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border:
                          Border.all(color: Colors.blue.withValues(alpha: 0.3)),
                    ),
                    child: Text(AppTexts.showHint(ref.watch(languageProvider)),
                        style: const TextStyle(
                            color: Colors.blue, fontWeight: FontWeight.bold)),
                  ),
                )
              else
                Text(
                  word.czph,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: czphColor,
                    height: 1.15,
                  ),
                ),
              const SizedBox(height: 14),
              Text(
                word.th,
                textAlign: TextAlign.center,
                style: thaiTextStyle,
              ),
              const SizedBox(height: 16),
              SyllableXRayWidget(word: word),
            ],
          ),
        ),
        if (showSkph && (!shouldHidePhonetics || showHint))
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Text(
              word.skph,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontStyle: FontStyle.italic,
                color: context.themeTextSecondary,
                height: 1.2,
              ),
            ),
          ),
      ],
    );
  }
}
