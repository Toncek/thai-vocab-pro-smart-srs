import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/widgets/syllable_xray_widget.dart';
import 'package:thajcina/utils/language_helper.dart';

/// 3D animated flip card supporting both controlled (`isFlipped`, `onTap`)
/// and uncontrolled (`onFlip`, internal flip state) modes, syllable breakdown,
/// phonetic hinting stages, and reverse card direction.
class FlashcardWidget extends ConsumerStatefulWidget {
  const FlashcardWidget({
    required this.word,
    this.isFlipped,
    this.onTap,
    this.onFlip,
    this.stage,
    super.key,
  });

  final Word word;
  final bool? isFlipped;
  final VoidCallback? onTap;
  final void Function(bool isFlipped)? onFlip;
  final int? stage;

  @override
  ConsumerState<FlashcardWidget> createState() => _FlashcardWidgetState();
}

class _FlashcardWidgetState extends ConsumerState<FlashcardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _internalFlipped = false;
  bool _showHint = false;

  bool get _isCurrentlyFlipped => widget.isFlipped ?? _internalFlipped;

  @override
  void initState() {
    super.initState();
    _internalFlipped = widget.isFlipped ?? false;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
      value: _internalFlipped ? 1.0 : 0.0,
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
  }

  @override
  void didUpdateWidget(FlashcardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.word.id != oldWidget.word.id) {
      _showHint = false;
      if (widget.isFlipped == null) {
        _internalFlipped = false;
        _controller.value = 0.0;
      } else if (!widget.isFlipped!) {
        _controller.value = 0.0;
      }
    }

    if (widget.isFlipped != null) {
      final oldFlipped = oldWidget.isFlipped ?? false;
      if (widget.isFlipped! && !oldFlipped) {
        _controller.forward();
        _handleAutoPlay(true);
        widget.onFlip?.call(true);
      } else if (!widget.isFlipped! && oldFlipped) {
        _controller.reverse();
        widget.onFlip?.call(false);
      }
    }
  }

  void _handleTap() {
    widget.onTap?.call();
    if (widget.isFlipped == null) {
      // Uncontrolled mode
      setState(() {
        _internalFlipped = !_internalFlipped;
      });
      if (_internalFlipped) {
        _controller.forward();
        _handleAutoPlay(true);
      } else {
        _controller.reverse();
      }
      widget.onFlip?.call(_internalFlipped);
    }
  }

  void _handleAutoPlay([bool? flipped]) {
    final flippedState = flipped ?? _isCurrentlyFlipped;
    final settings = ref.read(appSettingsStateProvider).value;
    final autoPlay = settings?.autoPlayThaiOnReveal ?? true;
    final isReverse = settings?.reverseCardDirection ?? false;
    if (autoPlay) {
      if (isReverse && !flippedState) {
        ref.read(ttsServiceProvider).speak(widget.word.th);
      } else if (!isReverse && flippedState) {
        ref.read(ttsServiceProvider).speak(widget.word.th);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final angle = _animation.value * math.pi;
          final isUnder = angle > math.pi / 2;

          return Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateX(angle),
            alignment: Alignment.center,
            child: Container(
              height: double.infinity,
              width: double.infinity,
              decoration: BoxDecoration(
                color: context.themeSurface,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: context.themeTextPrimary.withValues(alpha: 0.05),
                    blurRadius: 30,
                    offset: const Offset(0, 15),
                  ),
                ],
              ),
              child: isUnder
                  ? Transform(
                      transform: Matrix4.identity()..rotateX(math.pi),
                      alignment: Alignment.center,
                      child: _buildBack(),
                    )
                  : _buildFront(),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFront() {
    final lang = ref.watch(languageProvider);
    final String skText = widget.word.sk;
    final String czText = widget.word.cz;
    final primaryText =
        AppTexts.primaryText(lang, skText, czText, widget.word.en);
    final secondaryText =
        AppTexts.secondaryText(lang, skText, czText, widget.word.en);
    final showSecondary =
        secondaryText != primaryText && secondaryText.isNotEmpty;
    final settings = ref.watch(appSettingsStateProvider).value;
    final isReverse = settings?.reverseCardDirection ?? false;
    final showPhonetics = settings?.showPhoneticsInGames ?? true;
    final shouldHidePhonetics = !showPhonetics || (widget.stage ?? 0) >= 3;

    if (isReverse) {
      return Stack(
        children: [
          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.word.th,
                      style: GoogleFonts.sarabun(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: context.themePrimary,
                        height: 1.2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    if (shouldHidePhonetics && !_showHint)
                      InkWell(
                        onTap: () => setState(() => _showHint = true),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: context.themePrimary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: context.themePrimary.withValues(alpha: 0.3)),
                          ),
                          child: Text(
                            AppTexts.showHint(ref.watch(languageProvider)),
                            style: TextStyle(
                                color: context.themePrimary,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      )
                    else ...[
                      Text(
                        widget.word.czph,
                        style: TextStyle(
                          fontSize: 28,
                          color: context.themeTextSecondary,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (widget.word.skph.isNotEmpty &&
                          widget.word.skph != widget.word.czph) ...[
                        const SizedBox(height: 8),
                        Text(
                          widget.word.skph,
                          style: TextStyle(
                            fontSize: 18,
                            fontStyle: FontStyle.italic,
                            color: context.themeTextSecondary,
                            height: 1.2,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                    const SizedBox(height: 24),
                    SyllableXRayWidget(word: widget.word),
                    const SizedBox(height: 48),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: context.themeBackground,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.touch_app,
                              size: 16, color: context.themeTextSecondary),
                          const SizedBox(width: 8),
                          Text(AppTexts.flipCard(ref.watch(languageProvider)),
                              style: TextStyle(
                                  color: context.themeTextSecondary,
                                  fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 16,
            right: 16,
            child: IconButton(
              icon: const Icon(Icons.volume_up),
              iconSize: 32,
              color: context.themeTextSecondary,
              onPressed: () {
                ref.read(ttsServiceProvider).speak(widget.word.th);
              },
            ),
          ),
        ],
      );
    }

    // Normal mode - Front
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                primaryText,
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: context.themeTextPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              if (showSecondary) ...[
                const SizedBox(height: 16),
                Text(
                  secondaryText,
                  style: TextStyle(
                    fontSize: 20,
                    fontStyle: FontStyle.italic,
                    color: context.themeTextSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 48),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: context.themeBackground,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.touch_app,
                        size: 16, color: context.themeTextSecondary),
                    const SizedBox(width: 8),
                    Text(AppTexts.flipCard(ref.watch(languageProvider)),
                        style: TextStyle(
                            color: context.themeTextSecondary, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBack() {
    final settings = ref.watch(appSettingsStateProvider).value;
    final isReverse = settings?.reverseCardDirection ?? false;
    final showPhonetics = settings?.showPhoneticsInGames ?? true;
    final shouldHidePhonetics = !showPhonetics || (widget.stage ?? 0) >= 3;

    if (isReverse) {
      final lang = ref.watch(languageProvider);
      final String skText = widget.word.sk;
      final String czText = widget.word.cz;
      final primaryText =
          AppTexts.primaryText(lang, skText, czText, widget.word.en);
      final secondaryText =
          AppTexts.secondaryText(lang, skText, czText, widget.word.en);
      final showSecondary =
          secondaryText != primaryText && secondaryText.isNotEmpty;

      return Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  primaryText,
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: context.themeTextPrimary,
                    height: 1.2,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (showSecondary) ...[
                  const SizedBox(height: 24),
                  Text(
                    secondaryText,
                    style: TextStyle(
                      fontSize: 28,
                      fontStyle: FontStyle.italic,
                      color: context.themeTextSecondary,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    // Normal mode - Back
    return Stack(
      children: [
        Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (shouldHidePhonetics && !_showHint)
                    InkWell(
                      onTap: () => setState(() => _showHint = true),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: context.themePrimary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: context.themePrimary.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          AppTexts.showHint(ref.watch(languageProvider)),
                          style: TextStyle(
                              color: context.themePrimary, fontWeight: FontWeight.bold),
                        ),
                      ),
                    )
                  else ...[
                    Text(
                      widget.word.czph,
                      style: TextStyle(
                        fontSize: 48,
                        height: 1.2,
                        fontWeight: FontWeight.bold,
                        color: context.themePrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (widget.word.skph.isNotEmpty &&
                        widget.word.skph != widget.word.czph) ...[
                      const SizedBox(height: 8),
                      Text(
                        widget.word.skph,
                        style: TextStyle(
                          fontSize: 20,
                          fontStyle: FontStyle.italic,
                          color: context.themeTextSecondary,
                          height: 1.2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                  const SizedBox(height: 24),
                  Text(
                    widget.word.th,
                    style: GoogleFonts.sarabun(
                      fontSize: 28,
                      color: context.themeTextSecondary,
                      height: 1.8,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  SyllableXRayWidget(word: widget.word),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: 16,
          right: 16,
          child: IconButton(
            icon: const Icon(Icons.volume_up),
            iconSize: 32,
            color: context.themeTextSecondary,
            onPressed: () {
              ref.read(ttsServiceProvider).speak(widget.word.th);
            },
          ),
        ),
      ],
    );
  }
}
