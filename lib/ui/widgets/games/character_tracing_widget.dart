import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/data/models/script_element.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/utils/language_helper.dart';

class CharacterTracingWidget extends ConsumerStatefulWidget {
  final Word? word;
  final ScriptConsonant? consonant;
  final List<Word>? chapterWords;
  final Function(bool) onAnswer;
  final ValueChanged<bool>? onDrawingStateChanged;

  const CharacterTracingWidget({
    super.key,
    this.word,
    this.consonant,
    this.chapterWords,
    required this.onAnswer,
    this.onDrawingStateChanged,
  });

  static bool isDependentVowel(String char) {
    if (char.isEmpty) return false;
    const dependent = {'ั', 'ิ', 'ี', 'ึ', 'ื', 'ุ', 'ู', 'ฺ', '็', '์', 'ํ'};
    return dependent.contains(char) ||
        (char.runes.isNotEmpty &&
            char.runes.first >= 0x0E31 &&
            char.runes.first <= 0x0E39);
  }

  static Offset calculateStartPoint(String targetChar,
      [Size size = const Size(300, 300)]) {
    final bool isDep = isDependentVowel(targetChar);
    final String glyphToRender = isDep ? 'อ$targetChar' : targetChar;

    final textPainter = TextPainter(
      text: TextSpan(
        text: glyphToRender,
        style: TextStyle(
          fontSize: isDep ? 160 : 200,
          color: Colors.grey.withValues(alpha: 0.25),
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();

    final textOffset = Offset(
      (size.width - textPainter.width) / 2,
      (size.height - textPainter.height) / 2,
    );

    final bottomLeftLoop = {'ง', 'จ', 'ฉ', 'ว', 'อ', 'ฮ'};
    final topInnerLoop = {'ค', 'ฅ', 'ฆ', 'ด', 'ต', 'ท', 'น'};
    final loopless = {'ก', 'ธ'};

    if (isDep) {
      if (['ุ', 'ู', 'ฺ'].contains(targetChar)) {
        return Offset(
            size.width / 2 - 10, textOffset.dy + textPainter.height - 40);
      } else {
        return Offset(size.width / 2 + 10, textOffset.dy + 25);
      }
    } else if (loopless.contains(targetChar)) {
      return Offset(
          textOffset.dx + 40, textOffset.dy + textPainter.height - 35);
    } else if (bottomLeftLoop.contains(targetChar)) {
      return Offset(
          textOffset.dx + 65, textOffset.dy + textPainter.height - 50);
    } else if (topInnerLoop.contains(targetChar)) {
      return Offset(textOffset.dx + 70, textOffset.dy + 65);
    } else {
      // top-left loop default
      return Offset(textOffset.dx + 45, textOffset.dy + 50);
    }
  }

  static String getGuideInstructions(String char, String lang) {
    final bottomLeftLoop = {'ง', 'จ', 'ฉ', 'ว', 'อ', 'ฮ'};
    final topInnerLoop = {'ค', 'ฅ', 'ฆ', 'ด', 'ต', 'ท', 'น'};
    final loopless = {'ก', 'ธ'};

    if (isDependentVowel(char)) {
      return AppTexts.strokeGuideVowelInstructions(lang);
    }
    if (loopless.contains(char)) {
      return AppTexts.strokeGuideKoKaiInstructions(lang);
    }
    if (bottomLeftLoop.contains(char)) {
      return lang == 'sk'
          ? 'Začni slučkou vľavo dole v bode 1 a ťahaj plynulým ťahom v smere šípky.'
          : 'Začni smyčkou vlevo dole v bodě 1 a táhni plynulým tahem ve směru šipky.';
    }
    if (topInnerLoop.contains(char)) {
      return lang == 'sk'
          ? 'Začni vnútornou slučkou v bode 1 a ťahaj plynulým ťahom v smere šípky.'
          : 'Začni vnitřní smyčkou v bodě 1 a táhni plynulým tahem ve směru šipky.';
    }
    return AppTexts.strokeGuideInstructions(lang);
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
    final bool hasCoverage = boundingWidth >= 25.0 && boundingHeight >= 30.0;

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

  String get targetString => widget.word?.th ?? widget.consonant?.char ?? '';
  String get phoneticString => widget.word != null
      ? (widget.word!.skph.isNotEmpty ? widget.word!.skph : widget.word!.czph)
      : (widget.consonant?.initial ?? '');

  String _getGuideInstructions(String char, String lang) {
    return CharacterTracingWidget.getGuideInstructions(char, lang);
  }

  void _onPanStart(DragStartDetails details) {
    final localPos = Offset(
      details.localPosition.dx.clamp(0.0, 300.0),
      details.localPosition.dy.clamp(0.0, 300.0),
    );
    setState(() {
      _hasError = false;
      _points.add(localPos);
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    final localPos = Offset(
      details.localPosition.dx.clamp(0.0, 300.0),
      details.localPosition.dy.clamp(0.0, 300.0),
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
      size: const Size(300, 300),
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
      if (targetString.isNotEmpty) {
        ref.read(ttsServiceProvider).speak(targetString);
      }
      Future.delayed(const Duration(milliseconds: 600), () {
        widget.onAnswer(true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final currentChar =
        targetString.isNotEmpty && _currentCharIndex < targetString.length
            ? targetString[_currentCharIndex]
            : targetString;

    final displayPrompt = widget.word != null
        ? AppTexts.drawWordCharPrompt(lang, targetString)
        : AppTexts.drawCharPrompt(
            lang,
            CharacterTracingWidget.isDependentVowel(targetString)
                ? 'อ$targetString'
                : targetString,
          );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          lang == 'sk' ? 'Obkresľovanie znakov' : 'Obkreslování znaků',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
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
                    style: const TextStyle(
                        fontSize: 18,
                        color: Colors.grey,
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
                      style: const TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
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
                if (targetString.isNotEmpty) {
                  ref.read(ttsServiceProvider).speak(targetString);
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Stroke writing guide
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color:
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color:
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.edit_note,
                      size: 18, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 6),
                  Text(
                    AppTexts.strokeGuideTitle(lang),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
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
        const SizedBox(height: 16),
        Center(
          child: Container(
            width: 300,
            height: 300,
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
                  painter: _TracingPainter(_points, currentChar),
                  size: const Size(300, 300),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: _clearCanvas,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(90, 48),
                  backgroundColor:
                      Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey.shade700
                          : Colors.grey.shade200,
                  foregroundColor:
                      Theme.of(context).brightness == Brightness.dark
                          ? Colors.white
                          : Colors.black,
                ),
                child: Text(AppTexts.clearCanvasButton(lang)),
              ),
              ElevatedButton(
                onPressed: _skip,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(90, 48),
                  backgroundColor:
                      Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey.shade700
                          : Colors.grey.shade200,
                  foregroundColor:
                      Theme.of(context).brightness == Brightness.dark
                          ? Colors.white
                          : Colors.black,
                ),
                child: Text(AppTexts.skipButton(lang)),
              ),
              ElevatedButton(
                onPressed: _checkDrawing,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(100, 48),
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: Text(AppTexts.checkButton(lang)),
              ),
            ],
          ),
        ),
        if (_hasError) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.orange, size: 20),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  lang == 'sk'
                      ? 'Skús to znova. Začni v bode 1 a obkresli celý znak.'
                      : 'Zkus to znovu. Začni v bodě 1 a obkresli celý znak.',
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
        ],
        if (_isSuccess) ...[
          const SizedBox(height: 16),
          const Icon(Icons.check_circle, color: Colors.green, size: 48),
        ],
        const SizedBox(height: 16),
      ],
    );
  }
}

class _TracingPainter extends CustomPainter {
  final List<Offset?> points;
  final String targetChar;

  _TracingPainter(this.points, this.targetChar);

  @override
  void paint(Canvas canvas, Size size) {
    final bool isDep = CharacterTracingWidget.isDependentVowel(targetChar);
    final String glyphToRender = isDep ? 'อ$targetChar' : targetChar;

    final textPainter = TextPainter(
      text: TextSpan(
        text: glyphToRender,
        style: TextStyle(
          fontSize: isDep ? 160 : 200,
          color: Colors.grey.withValues(alpha: 0.25),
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

    // Indicator positioning
    final startOffset = CharacterTracingWidget.calculateStartPoint(targetChar, size);

    final bottomLeftLoop = {'ง', 'จ', 'ฉ', 'ว', 'อ', 'ฮ'};
    final topInnerLoop = {'ค', 'ฅ', 'ฆ', 'ด', 'ต', 'ท', 'น'};
    final loopless = {'ก', 'ธ'};

    final startPaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;

    canvas.drawCircle(startOffset, 12, startPaint);

    final numberPainter = TextPainter(
      text: const TextSpan(
        text: '1 ➔',
        style: TextStyle(
          color: Colors.white,
          fontSize: 16,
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

    final dashPaint = Paint()
      ..color = Colors.red.withValues(alpha: 0.6)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final path = Path();
    if (isDep && ['ุ', 'ู', 'ฺ'].contains(targetChar)) {
      path.moveTo(startOffset.dx + 12, startOffset.dy);
      path.quadraticBezierTo(
        startOffset.dx + 25,
        startOffset.dy + 15,
        startOffset.dx + 40,
        startOffset.dy,
      );
    } else if (isDep) {
      path.moveTo(startOffset.dx + 12, startOffset.dy);
      path.quadraticBezierTo(
        startOffset.dx + 25,
        startOffset.dy - 15,
        startOffset.dx + 40,
        startOffset.dy + 10,
      );
    } else if (loopless.contains(targetChar)) {
      path.moveTo(startOffset.dx + 5, startOffset.dy - 10);
      path.quadraticBezierTo(
        startOffset.dx + 10,
        startOffset.dy - 50,
        startOffset.dx + 20,
        startOffset.dy - 80,
      );
    } else if (bottomLeftLoop.contains(targetChar)) {
      path.moveTo(startOffset.dx - 10, startOffset.dy - 10);
      path.quadraticBezierTo(
        startOffset.dx - 20,
        startOffset.dy - 30,
        startOffset.dx - 10,
        startOffset.dy - 50,
      );
    } else if (topInnerLoop.contains(targetChar)) {
      path.moveTo(startOffset.dx, startOffset.dy - 12);
      path.quadraticBezierTo(
        startOffset.dx + 10,
        startOffset.dy - 30,
        startOffset.dx - 10,
        startOffset.dy - 20,
      );
    } else {
      path.moveTo(startOffset.dx + 12, startOffset.dy);
      path.quadraticBezierTo(
        startOffset.dx + 35,
        startOffset.dy - 20,
        startOffset.dx + 55,
        startOffset.dy + 20,
      );
    }

    _drawDashedPath(canvas, path, dashPaint);

    // Draw user's tracing line
    final paint = Paint()
      ..color = Colors.blue
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 10.0;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      }
    }
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    const dashWidth = 5.0;
    const dashSpace = 5.0;
    double distance = 0.0;

    for (PathMetric pathMetric in path.computeMetrics()) {
      while (distance < pathMetric.length) {
        final pathSegment =
            pathMetric.extractPath(distance, distance + dashWidth);
        canvas.drawPath(pathSegment, paint);
        distance += dashWidth + dashSpace;
      }
      distance = 0.0;
    }
  }

  @override
  bool shouldRepaint(covariant _TracingPainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.targetChar != targetChar;
  }
}
