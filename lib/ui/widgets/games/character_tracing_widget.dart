import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/data/models/script_element.dart';

class CharacterTracingWidget extends ConsumerStatefulWidget {
  final Word? word;
  final ScriptConsonant? consonant;
  final List<Word>? chapterWords;
  final Function(bool) onAnswer;

  const CharacterTracingWidget({
    super.key,
    this.word,
    this.consonant,
    this.chapterWords,
    required this.onAnswer,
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
  String get phoneticString => widget.word != null ? (widget.word!.skph.isNotEmpty ? widget.word!.skph : widget.word!.czph) : (widget.consonant?.initial ?? '');

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Obkresľovanie znakov',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Column(
              children: [
                Text(
                  'Nakresli znak pre slovo: $targetString',
                  style: const TextStyle(fontSize: 18, color: Colors.grey),
                ),
                if (ref
                        .watch(appSettingsStateProvider)
                        .value
                        ?.showPhoneticsInGames ??
                    true) ...[
                  const SizedBox(height: 8),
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
            const SizedBox(width: 16),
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
        const SizedBox(height: 16),
        Center(
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey.shade800
                  : Colors.grey.shade100,
              border: Border.all(color: Colors.grey.withValues(alpha: 0.3), width: 2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: GestureDetector(
              onPanUpdate: (details) {
                setState(() {
                  final localPos = details.localPosition;
                  if (localPos.dx >= 0 &&
                      localPos.dx <= 300 &&
                      localPos.dy >= 0 &&
                      localPos.dy <= 300) {
                    _points.add(localPos);
                  }
                });
              },
              onPanEnd: (details) {
                _points.add(null);
              },
              child: CustomPaint(
                painter: _TracingPainter(
                    _points,
                    targetString.isNotEmpty &&
                            _currentCharIndex < targetString.length
                        ? targetString[_currentCharIndex]
                        : '?'),
                size: const Size(300, 300),
              ),
            ),
          ),
        ),
        const SizedBox(height: 32),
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
                  backgroundColor: Theme.of(context).brightness == Brightness.dark ? Colors.grey.shade700 : Colors.grey.shade200,
                  foregroundColor: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black),
              child: const Text('Zmazať'),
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
                  }
                  Future.delayed(const Duration(seconds: 1), () {
                    widget.onAnswer(true);
                  });
                }
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(140, 48),
                backgroundColor: _points.where((p) => p != null).length > 10 ? Colors.green : Colors.blue,
                foregroundColor: Colors.white,
              ),
              child: Text(_currentCharIndex < targetString.length - 1
                  ? 'Ďalší znak'
                  : (_points.where((p) => p != null).length > 10 ? 'Hotovo' : 'Pokračovať / Ďalej')),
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

  @override
  void paint(Canvas canvas, Size size) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: targetChar,
        style: TextStyle(
          fontSize: 200,
          color: Colors.grey.withValues(alpha: 0.2),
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

    // Draw a prominent starting point indicator
    // Approximate a starting position for the first stroke of a typical Thai character.
    // Realistically, without vector data, we just place it near the top-left or center-left of the drawn text bounding box.
    final startPaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;

    final startOffset = Offset(textOffset.dx + 40, textOffset.dy + 60);
    canvas.drawCircle(startOffset, 12, startPaint);

    final numberPainter = TextPainter(
      text: const TextSpan(
        text: '1 ➔',
        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    );
    numberPainter.layout();
    numberPainter.paint(
      canvas,
      Offset(startOffset.dx - numberPainter.width / 2, startOffset.dy - numberPainter.height / 2),
    );

    // Draw a dashed guiding line / arrows to show direction.
    // Again, approximating a general clockwise or downward swipe since we lack true path data.
    final dashPaint = Paint()
      ..color = Colors.red.withValues(alpha: 0.5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();
    path.moveTo(startOffset.dx + 15, startOffset.dy);
    path.quadraticBezierTo(startOffset.dx + 40, startOffset.dy - 20, startOffset.dx + 60, startOffset.dy + 20);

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
        final pathSegment = pathMetric.extractPath(distance, distance + dashWidth);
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
