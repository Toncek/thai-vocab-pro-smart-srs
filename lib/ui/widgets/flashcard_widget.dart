import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thai_vocab_pro/data/database/app_database.dart';
import 'package:thai_vocab_pro/services/tts_service.dart';
import 'package:thai_vocab_pro/ui/theme/app_theme.dart';

/// Tap to flip between Czech/Slovak (front) and phonetics + Thai (back).
class FlashcardWidget extends ConsumerStatefulWidget {
  const FlashcardWidget({required this.word, this.onFlip, super.key});

  final Word word;
  final void Function(bool isFlipped)? onFlip;

  @override
  ConsumerState<FlashcardWidget> createState() => _FlashcardWidgetState();
}

class _FlashcardWidgetState extends ConsumerState<FlashcardWidget> {
  bool _isFlipped = false;

  Word get w => widget.word;

  @override
  Widget build(BuildContext context) {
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
                      czph: w.czph,
                      th: w.th,
                      skph: w.skph,
                      czphColor: context.themePrimary,
                      thaiTextStyle: GoogleFonts.sarabun(
                        fontSize: 24,
                        color: context.themeTextSecondary,
                        height: 1.8,
                      ),
                      onPlayAudio: () =>
                          ref.read(ttsServiceProvider).speak(w.th),
                    )
                  : Center(child: _FrontFace(cz: w.cz, sk: w.sk)),
            ),
          ),
        ),
      ),
    );
  }
}

class _FrontFace extends StatelessWidget {
  const _FrontFace({required this.cz, required this.sk});

  final String cz;
  final String sk;

  @override
  Widget build(BuildContext context) {
    final showSk = sk != cz;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          cz,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: context.themeTextPrimary,
            height: 1.2,
          ),
        ),
        if (showSk) ...[
          const SizedBox(height: 12),
          Text(
            sk,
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

class _BackFace extends StatelessWidget {
  const _BackFace({
    required this.czph,
    required this.th,
    required this.skph,
    required this.czphColor,
    required this.thaiTextStyle,
    required this.onPlayAudio,
  });

  final String czph;
  final String th;
  final String skph;
  final Color czphColor;
  final TextStyle thaiTextStyle;
  final VoidCallback onPlayAudio;

  @override
  Widget build(BuildContext context) {
    final showSkph = skph != czph;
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
              Text(
                czph,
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
                th,
                textAlign: TextAlign.center,
                style: thaiTextStyle,
              ),
            ],
          ),
        ),
        if (showSkph)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Text(
              skph,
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
