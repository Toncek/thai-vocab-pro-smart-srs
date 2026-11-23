import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/models/thai_stroke_guide.dart';
import 'package:thajcina/data/models/word_extension.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/data/models/script_element.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/utils/language_helper.dart';

class CharacterTracingWidget extends ConsumerStatefulWidget {
  final Word? word;
  final ScriptConsonant? consonant;
  final List<Word>? chapterWords;
  final Function(bool) onAnswer;
  final ValueChanged<bool>? onDrawingStateChanged;
  final bool showSkipButton;
  final bool showHeaderPrompt;

  const CharacterTracingWidget({
    super.key,
    this.word,
    this.consonant,
    this.chapterWords,
    required this.onAnswer,
    this.onDrawingStateChanged,
    this.showSkipButton = true,
    this.showHeaderPrompt = true,
  });

  static bool isDependentVowel(String char) {
    return ThaiStrokeGuides.isDependentMark(char);
  }

  static Offset calculateStartPoint(String targetChar,
      [Size size = const Size(300, 300)]) {
    return ThaiStrokeGuides.resolveStartPoint(targetChar, size);
  }

  static String getGuideInstructions(String char, String lang) {
    final guide = ThaiStrokeGuides.forChar(char);
    final practical = guide.practicalGuide(lang);
    if (practical != null && practical.trim().isNotEmpty) {
      return practical;
    }
    switch (guide.category) {
      case StrokeGuideCategory.looplessBeak:
        return AppTexts.strokeGuideKoKaiInstructions(lang);
      case StrokeGuideCategory.topLeftLoop:
        return AppTexts.strokeGuideInstructions(lang);
      case StrokeGuideCategory.topInnerLoop:
        return AppTexts.strokeGuideTopInnerLoopInstructions(lang);
      case StrokeGuideCategory.topRightLoop:
        return AppTexts.strokeGuideTopRightLoopInstructions(lang);
      case StrokeGuideCategory.bottomLeftLoop:
        return AppTexts.strokeGuideBottomLeftLoopInstructions(lang);
      case StrokeGuideCategory.dependentVowel:
      case StrokeGuideCategory.independentVowel:
        return AppTexts.strokeGuideVowelInstructions(lang);
    }
  }

  @override
  ConsumerState<CharacterTracingWidget> createState() =>
      _CharacterTracingWidgetState();
}

class StrokeAssessment {
  final bool isValid;
  final int strokeCount;
  final double startDistance;
  final double boundingWidth;
  final double boundingHeight;

  const StrokeAssessment({
    required this.isValid,
    this.strokeCount = 0,
    this.startDistance = double.infinity,
    this.boundingWidth = 0.0,
    this.boundingHeight = 0.0,
  });

  static StrokeAssessment evaluate({
    required List<Offset?> points,
    Offset? expectedStart,
    String? targetChar,
    Size size = const Size(300, 300),
  }) {
    final nonNullPoints = points.whereType<Offset>().toList();
    if (nonNullPoints.isEmpty) {
      return const StrokeAssessment(
        isValid: false,
        strokeCount: 0,
        startDistance: double.infinity,
        boundingWidth: 0,
        boundingHeight: 0,
      );
    }

    final targetOffset = expectedStart ??
        (targetChar != null
            ? CharacterTracingWidget.calculateStartPoint(targetChar, size)
            : Offset.zero);

    final firstPoint = nonNullPoints.first;
    final startDistance = (firstPoint - targetOffset).distance;

    double minX = firstPoint.dx;
    double maxX = firstPoint.dx;
    double minY = firstPoint.dy;
    double maxY = firstPoint.dy;

    for (final p in nonNullPoints) {
      if (p.dx < minX) minX = p.dx;
      if (p.dx > maxX) maxX = p.dx;
      if (p.dy < minY) minY = p.dy;
      if (p.dy > maxY) maxY = p.dy;
    }

    final boundingWidth = maxX - minX;
    final boundingHeight = maxY - minY;
    final strokeCount = nonNullPoints.length;

    final bool hasEnoughStrokes = strokeCount >= 6;
    final bool isStartNear = startDistance <= 65.0;
    final bool isDependent =
        targetChar != null && ThaiStrokeGuides.isDependentMark(targetChar);
    final bool hasCoverage = isDependent
        ? (max(boundingWidth, boundingHeight) >= 24.0)
        : (boundingWidth >= 25.0 && boundingHeight >= 30.0);

    final isValid = hasEnoughStrokes && isStartNear && hasCoverage;

    return StrokeAssessment(
      isValid: isValid,
      strokeCount: strokeCount,
      startDistance: startDistance,
      boundingWidth: boundingWidth,
      boundingHeight: boundingHeight,
    );
  }
}

class _CharacterTracingWidgetState
    extends ConsumerState<CharacterTracingWidget> {
  bool _isSuccess = false;
  bool _hasError = false;
  final List<Offset?> _points = [];
  int _currentCharIndex = 0;
  double _currentCanvasDimension = 300.0;

  String get displayWordString {
    final raw = widget.word?.th ?? widget.consonant?.char ?? '';
    return raw.replaceAll(RegExp(r'[\uF700-\uF71F]'), '');
  }

  String get targetString {
    if (widget.word != null) {
      final ordered = ThaiStrokeGuides.orderTracingCharacters(
        widget.word!.th,
        syllables: widget.word!.parsedSyllables,
      );
      if (ordered.isNotEmpty) {
        return ordered;
      }
      return displayWordString.trim();
    }
    if (widget.consonant != null) {
      final char = widget.consonant!.char;
      if (char.length > 1) {
        final ordered = ThaiStrokeGuides.orderTracingCharacters(char);
        if (ordered.isNotEmpty) {
          return ordered;
        }
      }
      return char;
    }
    return '';
  }
  String get phoneticString {
    final lang = ref.watch(languageProvider);
    if (widget.word != null) {
      return widget.word!.phoneticFor(lang);
    }
    final initial = widget.consonant?.initial ?? '';
    return AppTexts.isEnglish(lang)
        ? AppTexts.toEnglishPhonetic(initial)
        : initial;
  }

  String _getGuideInstructions(String char, String lang) {
    return CharacterTracingWidget.getGuideInstructions(char, lang);
  }

  void _onPanStart(DragStartDetails details) {
    final localPos = Offset(
      details.localPosition.dx.clamp(0.0, _currentCanvasDimension),
      details.localPosition.dy.clamp(0.0, _currentCanvasDimension),
    );
    setState(() {
      _hasError = false;
      _points.add(localPos);
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    final localPos = Offset(
      details.localPosition.dx.clamp(0.0, _currentCanvasDimension),
      details.localPosition.dy.clamp(0.0, _currentCanvasDimension),
    );
    setState(() {
      _points.add(localPos);
    });
  }

  void _onPanEnd(DragEndDetails details) {
    setState(() {
      _points.add(null);
    });
  }

  void _clearCanvas() {
    setState(() {
      _points.clear();
      _hasError = false;
    });
  }

  void _skip() {
    widget.onAnswer(false);
  }

  void _checkDrawing() {
    final currentChar =
        targetString.isNotEmpty && _currentCharIndex < targetString.length
            ? targetString[_currentCharIndex]
            : targetString;

    final assessment = StrokeAssessment.evaluate(
      points: _points,
      targetChar: currentChar,
      size: Size(_currentCanvasDimension, _currentCanvasDimension),
    );

    if (!assessment.isValid) {
      setState(() {
        _hasError = true;
      });
      return;
    }

    setState(() {
      _hasError = false;
    });

    if (currentChar.isNotEmpty) {
      ref.read(vocabRepositoryProvider).recordScriptWritingPractice(
            currentChar,
            isCorrect: true,
          );
    }

    if (targetString.isNotEmpty &&
        _currentCharIndex < targetString.length - 1) {
      setState(() {
        _currentCharIndex++;
        _points.clear();
      });
    } else {
      setState(() => _isSuccess = true);
      final ttsText =
          displayWordString.isNotEmpty ? displayWordString : targetString;
      if (ttsText.isNotEmpty) {
        ref.read(ttsServiceProvider).speak(ttsText);
      }
      Future.delayed(const Duration(milliseconds: 600), () {
        if (!mounted) return;
        widget.onAnswer(true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lang = ref.watch(languageProvider);
    final currentChar =
        targetString.isNotEmpty && _currentCharIndex < targetString.length
            ? targetString[_currentCharIndex]
            : targetString;

    final displayPrompt = widget.word != null
        ? AppTexts.drawWordCharPrompt(lang, displayWordString)
        : AppTexts.drawCharPrompt(
            lang,
            CharacterTracingWidget.isDependentVowel(targetString)
                ? 'อ$targetString'
                : targetString,
          );

    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxAvailableWidth =
            constraints.maxWidth.isFinite ? constraints.maxWidth : 300.0;
        double canvasDimension =
            maxAvailableWidth < 300.0 ? maxAvailableWidth : 300.0;
        final Size screenSize = MediaQuery.sizeOf(context);
        if (constraints.maxHeight.isFinite) {
          final double chromeReserve =
              widget.showHeaderPrompt ? 285.0 : 185.0;
          final double maxByHeight =
              (constraints.maxHeight - chromeReserve).clamp(160.0, 300.0);
          if (maxByHeight < canvasDimension) {
            canvasDimension = maxByHeight;
          }
        } else if (screenSize.width < 400.0 &&
            screenSize.height <= 680.0 &&
            widget.showHeaderPrompt) {
          final double maxByScreen =
              (screenSize.height - 445.0).clamp(160.0, 230.0);
          if (maxByScreen < canvasDimension) {
            canvasDimension = maxByScreen;
          }
        }
        _currentCanvasDimension = canvasDimension;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.showHeaderPrompt) ...[
              Text(
                AppTexts.characterTracingTitle(lang),
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Column(
                      children: [
                        Text(
                          displayPrompt,
                          style: TextStyle(
                              fontSize: 18,
                              color: context.themeTextSecondary,
                              fontWeight: FontWeight.w500),
                          textAlign: TextAlign.center,
                        ),
                        if (ref
                                .watch(appSettingsStateProvider)
                                .value
                                ?.showPhoneticsInGames ??
                            true) ...[
                          const SizedBox(height: 4),
                          Text(
                            phoneticString,
                            style: TextStyle(
                                fontSize: 16,
                                color: context.themeTextSecondary,
                                fontStyle: FontStyle.italic),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.volume_up, color: Colors.blue),
                    onPressed: () {
                      final ttsText = displayWordString.isNotEmpty
                          ? displayWordString
                          : targetString;
                      if (ttsText.isNotEmpty) {
                        ref.read(ttsServiceProvider).speak(ttsText);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            // Stroke writing guide
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.edit_note,
                          size: 18,
                          color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          AppTexts.strokeGuideTitle(lang),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                      if (targetString.length > 1) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${_currentCharIndex + 1}/${targetString.length}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _getGuideInstructions(currentChar, lang),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.color
                          ?.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Container(
                width: canvasDimension,
                height: canvasDimension,
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey.shade800
                      : Colors.grey.shade100,
                  border: Border.all(
                      color: Colors.grey.withValues(alpha: 0.3), width: 2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: (_) {
                    widget.onDrawingStateChanged?.call(true);
                  },
                  onPointerUp: (_) {
                    widget.onDrawingStateChanged?.call(false);
                  },
                  onPointerCancel: (_) {
                    widget.onDrawingStateChanged?.call(false);
                  },
                  child: GestureDetector(
                    key: const Key('tracing_canvas'),
                    behavior: HitTestBehavior.opaque,
                    onPanStart: _onPanStart,
                    onPanUpdate: _onPanUpdate,
                    onPanEnd: _onPanEnd,
                    child: CustomPaint(
                      painter:
                          _TracingPainter(_points, currentChar, isDark: isDark),
                      size: Size(canvasDimension, canvasDimension),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Expanded(
                    flex: widget.showSkipButton ? 3 : 1,
                    child: ElevatedButton(
                      onPressed: _clearCanvas,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 10),
                        backgroundColor:
                            Theme.of(context).brightness == Brightness.dark
                                ? Colors.grey.shade700
                                : Colors.grey.shade200,
                        foregroundColor:
                            Theme.of(context).brightness == Brightness.dark
                                ? Colors.white
                                : Colors.black,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          AppTexts.clearCanvasButton(lang),
                          maxLines: 1,
                        ),
                      ),
                    ),
                  ),
                  if (widget.showSkipButton) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 3,
                      child: ElevatedButton(
                        onPressed: _skip,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 10),
                          backgroundColor:
                              Theme.of(context).brightness == Brightness.dark
                                  ? Colors.grey.shade700
                                  : Colors.grey.shade200,
                          foregroundColor:
                              Theme.of(context).brightness == Brightness.dark
                                  ? Colors.white
                                  : Colors.black,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            AppTexts.skipButton(lang),
                            maxLines: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(width: 8),
                  Expanded(
                    flex: widget.showSkipButton ? 4 : 1,
                    child: ElevatedButton(
                      onPressed: _isSuccess ? null : _checkDrawing,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 10),
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          AppTexts.checkButton(lang),
                          maxLines: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_hasError) ...[
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        color: Colors.orange, size: 20),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        AppTexts.strokeGuideRetryHint(lang),
                        style: const TextStyle(
                          color: Colors.orange,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (_isSuccess) ...[
              const SizedBox(height: 12),
              const Icon(Icons.check_circle, color: Colors.green, size: 40),
            ],
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }
}

class _TracingPainter extends CustomPainter {
  final List<Offset?> points;
  final String targetChar;
  final bool isDark;

  _TracingPainter(this.points, this.targetChar, {this.isDark = false});

  @override
  void paint(Canvas canvas, Size size) {
    final bool isDep = ThaiStrokeGuides.isDependentMark(targetChar);
    final String glyphToRender = isDep ? 'อ$targetChar' : targetChar;

    final textPainter = TextPainter(
      text: TextSpan(
        text: glyphToRender,
        style: TextStyle(
          fontSize: isDep ? 160 : 200,
          color: isDark
              ? Colors.white.withValues(alpha: 0.24)
              : Colors.grey.withValues(alpha: 0.25),
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();

    final textOffset = Offset(
      (size.width - textPainter.width) / 2,
      (size.height - textPainter.height) / 2,
    );
    textPainter.paint(canvas, textOffset);

    // Curated stroke guides from ThaiStrokeGuides
    final strokes = ThaiStrokeGuides.resolveWaypoints(targetChar, size);

    final dashPaint = Paint()
      ..color = Colors.red.withValues(alpha: 0.65)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final startPaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;

    // 1. Draw curated dashed paths
    for (final stroke in strokes) {
      if (stroke.length >= 2) {
        final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
        for (int i = 1; i < stroke.length; i++) {
          path.lineTo(stroke[i].dx, stroke[i].dy);
        }
        _drawDashedPath(canvas, path, dashPaint);
      }
    }

    // 2. Draw directional arrows along all stroke segments and endpoints
    final arrowMarkers = ThaiStrokeGuides.computeArrowMarkers(strokes);
    for (final marker in arrowMarkers) {
      _drawRotatedArrow(
        canvas,
        marker.position,
        marker.angle,
        Colors.red.shade700,
        size: marker.size,
      );
    }

    // 3. Draw numbered start circles for each stroke (1, 2, ...)
    for (int strokeIndex = 0; strokeIndex < strokes.length; strokeIndex++) {
      final stroke = strokes[strokeIndex];
      if (stroke.isEmpty) continue;

      // Draw numbered start circle (1, 2, ...)
      final startOffset = stroke.first;
      canvas.drawCircle(startOffset, 11, startPaint);

      final numberPainter = TextPainter(
        text: TextSpan(
          text: '${strokeIndex + 1}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      numberPainter.layout();
      numberPainter.paint(
        canvas,
        Offset(
          startOffset.dx - numberPainter.width / 2,
          startOffset.dy - numberPainter.height / 2,
        ),
      );
    }

    // 4. Draw user's tracing line
    final userPaint = Paint()
      ..color = Colors.blue
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 10.0;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, userPaint);
      }
    }
  }

  void _drawRotatedArrow(
    Canvas canvas,
    Offset position,
    double angle,
    Color color, {
    double size = 9.0,
  }) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.save();
    canvas.translate(position.dx, position.dy);
    canvas.rotate(angle);

    final path = Path()
      ..moveTo(size, 0)
      ..lineTo(-size * 0.7, -size * 0.55)
      ..lineTo(-size * 0.25, 0)
      ..lineTo(-size * 0.7, size * 0.55)
      ..close();

    canvas.drawPath(path, paint);
    canvas.restore();
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    const dashWidth = 5.0;
    const dashSpace = 4.0;
    for (final PathMetric pathMetric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < pathMetric.length) {
        final len = min(dashWidth, pathMetric.length - distance);
        final pathSegment =
            pathMetric.extractPath(distance, distance + len);
        canvas.drawPath(pathSegment, paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TracingPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.targetChar != targetChar ||
        oldDelegate.isDark != isDark;
  }
}
