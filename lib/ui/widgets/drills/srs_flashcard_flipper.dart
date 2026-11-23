import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/word_extension.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/script_curriculum_service.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/utils/language_helper.dart';

enum ReviewRating { again, hard, good, easy }

class SrsFlashcardFlipper extends ConsumerStatefulWidget {
  final Word word;
  final void Function(ReviewRating) onRate;

  const SrsFlashcardFlipper({
    super.key,
    required this.word,
    required this.onRate,
  });

  @override
  ConsumerState<SrsFlashcardFlipper> createState() =>
      _SrsFlashcardFlipperState();
}

class _SrsFlashcardFlipperState extends ConsumerState<SrsFlashcardFlipper>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isFlipped = false;

  late Widget _frontFace;
  late Widget _backFace;
  String? _lastLang;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(_controller);
    _buildFaces();
  }

  @override
  void didUpdateWidget(SrsFlashcardFlipper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.word.id != widget.word.id) {
      _isFlipped = false;
      _controller.value = 0;
      _buildFaces();
    }
  }

  void _buildFaces() {
    _frontFace = Builder(builder: _buildFrontFace);
    _backFace = Builder(builder: _buildBackFace);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _flipCard() {
    if (_controller.isAnimating) return;
    setState(() {
      _isFlipped = !_isFlipped;
    });
    if (_isFlipped) {
      _controller.forward();
      ref.read(ttsServiceProvider).speak(widget.word.th);
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    if (_lastLang != null && _lastLang != lang) {
      _buildFaces();
    }
    _lastLang = lang;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: _flipCard,
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              final angle = _animation.value * pi;
              final isUnder = angle > pi / 2;
              return Transform(
                transform: Matrix4.rotationY(angle)..setEntry(3, 2, 0.001),
                alignment: Alignment.center,
                child: isUnder
                    ? Transform(
                        transform: Matrix4.rotationY(pi),
                        alignment: Alignment.center,
                        child: _backFace,
                      )
                    : _frontFace,
              );
            },
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          child: _isFlipped
              ? Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: _buildRatingBar())
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }

  Widget _buildFrontFace(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final syllables = widget.word.parsedSyllables;
    final service = ScriptCurriculumService();
    final consonantMap = {
      for (var c in service.consonants)
        c['char'] as String: c['class'] as String
    };

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: context.themeSurface,
      child: Container(
        constraints: const BoxConstraints(minHeight: 250),
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              widget.word.th,
              textAlign: TextAlign.center,
              style: GoogleFonts.sarabun(
                fontSize: 64,
                fontWeight: FontWeight.bold,
                color: context.themeTextPrimary,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: syllables.map((s) {
                final initChar = s.initialConsonantChar;
                if (initChar.isEmpty) return const SizedBox.shrink();

                final toneClass = consonantMap[initChar] ?? '';
                if (toneClass.isEmpty) return const SizedBox.shrink();

                return _buildClassBadge(context, toneClass, lang);
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClassBadge(
      BuildContext context, String toneClass, String lang) {
    Color classColor;
    final tc = toneClass.toLowerCase();
    String label = toneClass;
    if (tc == 'mid' || tc == 'stredná' || tc == 'střední') {
      classColor = Colors.green.shade600;
      if (AppTexts.isEnglish(lang) || lang == 'th') {
        label = AppTexts.toneClassMid(lang);
      } else if (lang == 'cs' || lang == 'cz' || lang == 'czph') {
        label = 'střední';
      }
    } else if (tc == 'high' || tc == 'vysoká') {
      classColor = Colors.orange.shade600;
      if (AppTexts.isEnglish(lang) || lang == 'th') {
        label = AppTexts.toneClassHigh(lang);
      }
    } else if (tc == 'low' || tc == 'nízka' || tc == 'nízká') {
      classColor = Colors.blue.shade600;
      if (AppTexts.isEnglish(lang) || lang == 'th') {
        label = AppTexts.toneClassLow(lang);
      } else if (lang == 'cs' || lang == 'cz' || lang == 'czph') {
        label = 'nízká';
      }
    } else {
      classColor = context.themePrimary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: classColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: classColor.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: classColor,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildBackFace(BuildContext context) {
    final lang = ref.watch(languageProvider);
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: context.themeSurface,
      child: Container(
        constraints: const BoxConstraints(minHeight: 250),
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              right: 0,
              child: IconButton(
                icon: const Icon(Icons.volume_up),
                onPressed: () =>
                    ref.read(ttsServiceProvider).speak(widget.word.th),
                color: context.themeTextSecondary,
              ),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    AppTexts.wordPhonetic(lang, widget.word),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: context.themePrimary,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (AppTexts.isEnglish(lang) || lang == 'th')
                    Text(
                      AppTexts.primaryText(
                        lang,
                        widget.word.sk,
                        widget.word.cz,
                        widget.word.en,
                      ),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        color: context.themeTextPrimary,
                      ),
                    )
                  else ...[
                    Text(
                      widget.word.sk,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        color: context.themeTextPrimary,
                      ),
                    ),
                    if (widget.word.en.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        widget.word.en,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontStyle: FontStyle.italic,
                          color: context.themeTextSecondary,
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _RatingButton(
          label: 'Again',
          color: Colors.red,
          onPressed: () => widget.onRate(ReviewRating.again),
        ),
        _RatingButton(
          label: 'Hard',
          color: Colors.orange,
          onPressed: () => widget.onRate(ReviewRating.hard),
        ),
        _RatingButton(
          label: 'Good',
          color: Colors.green,
          onPressed: () => widget.onRate(ReviewRating.good),
        ),
        _RatingButton(
          label: 'Easy',
          color: Colors.blue,
          onPressed: () => widget.onRate(ReviewRating.easy),
        ),
      ],
    );
  }
}

class _RatingButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onPressed;

  const _RatingButton({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: color.withValues(alpha: 0.1),
            foregroundColor: color,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: color.withValues(alpha: 0.5)),
            ),
          ),
          onPressed: onPressed,
          child:
              Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}
