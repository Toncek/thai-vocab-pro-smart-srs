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

  @override
  ConsumerState<CharacterTracingWidget> createState() =>
      _CharacterTracingWidgetState();
}

class _CharacterTracingWidgetState
    extends ConsumerState<CharacterTracingWidget> {
  bool _isSuccess = false;
  final List<Offset?> _points = [];
  int _currentCharIndex = 0;

  String get targetString => widget.word?.th ?? widget.consonant?.char ?? '';
  String get phoneticString => widget.word != null
      ? (widget.word!.skph.isNotEmpty ? widget.word!.skph : widget.word!.czph)
      : (widget.consonant?.initial ?? '');

  bool _isDependentVowel(String char) {
    if (char.isEmpty) return false;
    const dependent = {'ั', 'ิ', 'ี', 'ึ', 'ื', 'ุ', 'ู', 'ฺ', '็', '์', 'ํ'};
    return dependent.contains(char) ||
        (char.runes.isNotEmpty &&
            char.runes.first >= 0x0E31 &&
            char.runes.first <= 0x0E39);
  }

  String _getGuideInstructions(String char, String lang) {
    return lang == 'sk'
        ? 'Začni malým krúžkom (slučkou) v bode 1 a ťahaj plynulým ťahom v smere šípky.'
        : 'Začni malým kroužkem (smyčkou) v bodě 1 a táhni plynulým tahem ve směru šipky.';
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
            _isDependentVowel(targetString) ? 'อ$targetString' : targetString,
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
                behavior: HitTestBehavior.opaque,
                onPanStart: (details) {
                  final localPos = Offset(
                    details.localPosition.dx.clamp(0.0, 300.0),
                    details.localPosition.dy.clamp(0.0, 300.0),
                  );
                  setState(() {
                    _points.add(localPos);
                  });
                },
                onPanUpdate: (details) {
                  final localPos = Offset(
                    details.localPosition.dx.clamp(0.0, 300.0),
                    details.localPosition.dy.clamp(0.0, 300.0),
                  );
                  setState(() {
                    _points.add(localPos);
                  });
                },
                onPanEnd: (details) {
                  setState(() {
                    _points.add(null);
                  });
                },
                child: CustomPaint(
                  painter: _TracingPainter(_points, currentChar),
                  size: const Size(300, 300),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _points.clear();
                });
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(120, 48),
                backgroundColor: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey.shade700
                    : Colors.grey.shade200,
                foregroundColor: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : Colors.black,
              ),
              child: Text(AppTexts.clearCanvasButton(lang)),
            ),
            ElevatedButton(
              onPressed: () {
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
                    final char = widget.consonant?.char ??
                        (targetString.isNotEmpty ? targetString[0] : '');
                    if (char.isNotEmpty) {
                      ref
                          .read(vocabRepositoryProvider)
                          .recordScriptWritingPractice(
                            char,
                            isCorrect: true,
                          );
                    }
                  }
                  Future.delayed(const Duration(milliseconds: 600), () {
                    widget.onAnswer(true);
                  });
                }
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(140, 48),
                backgroundColor: _points.where((p) => p != null).length > 10
                    ? Colors.green
                    : Colors.blue,
                foregroundColor: Colors.white,
              ),
              child: Text(
                _currentCharIndex < targetString.length - 1
                    ? AppTexts.nextCharButton(lang)
                    : AppTexts.continueButton(lang),
              ),
            ),
          ],
        ),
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

  bool _isDepVowel(String c) {
    if (c.isEmpty) return false;
    const dependent = {'ั', 'ิ', 'ี', 'ึ', 'ื', 'ุ', 'ู', 'ฺ', '็', '์', 'ํ'};
    return dependent.contains(c) ||
        (c.runes.isNotEmpty &&
            c.runes.first >= 0x0E31 &&
            c.runes.first <= 0x0E39);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final bool isDep = _isDepVowel(targetChar);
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
    Offset startOffset;

    final bottomLeftLoop = {'ง', 'จ', 'ฉ', 'ว', 'อ', 'ฮ'};
    final topInnerLoop = {'ค', 'ฅ', 'ฆ', 'ด', 'ต', 'ท', 'น'};
    final loopless = {'ก', 'ธ'};

    if (isDep) {
      if (['ุ', 'ู', 'ฺ'].contains(targetChar)) {
        startOffset = Offset(
            size.width / 2 - 10, textOffset.dy + textPainter.height - 40);
      } else {
        startOffset = Offset(size.width / 2 + 10, textOffset.dy + 25);
      }
    } else if (loopless.contains(targetChar)) {
      startOffset =
          Offset(textOffset.dx + 40, textOffset.dy + textPainter.height - 35);
    } else if (bottomLeftLoop.contains(targetChar)) {
      startOffset =
          Offset(textOffset.dx + 65, textOffset.dy + textPainter.height - 50);
    } else if (topInnerLoop.contains(targetChar)) {
      startOffset = Offset(textOffset.dx + 70, textOffset.dy + 65);
    } else {
      // top-left loop default
      startOffset = Offset(textOffset.dx + 45, textOffset.dy + 50);
    }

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
