import 'package:flutter/material.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/tts_service.dart';

class CharacterTracingWidget extends ConsumerStatefulWidget {
  final Word word;
  final List<Word> chapterWords;
  final Function(bool) onAnswer;

  const CharacterTracingWidget({
    super.key,
    required this.word,
    required this.chapterWords,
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

  @override
  Widget build(BuildContext context) {
    return Column(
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
                  'Nakresli znak pre slovo: ${widget.word.th}',
                  style: const TextStyle(fontSize: 18, color: Colors.grey),
                ),
                if (ref
                        .watch(appSettingsStateProvider)
                        .value
                        ?.showPhoneticsInGames ??
                    true) ...[
                  const SizedBox(height: 8),
                  Text(
                    widget.word.skph.isNotEmpty
                        ? widget.word.skph
                        : widget.word.czph,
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
                ref.read(ttsServiceProvider).speak(widget.word.th);
              },
            ),
          ],
        ),
        const Spacer(),
        Center(
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              border: Border.all(color: Colors.grey.shade300, width: 2),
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
                    widget.word.th.isNotEmpty &&
                            _currentCharIndex < widget.word.th.length
                        ? widget.word.th[_currentCharIndex]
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
                  backgroundColor: Colors.grey.shade200,
                  foregroundColor: Colors.black),
              child: const Text('Vymazať'),
            ),
            ElevatedButton(
              onPressed: () {
                if (_points.where((p) => p != null).length <= 10) {
                  widget.onAnswer(false);
                  return;
                }
                if (widget.word.th.isNotEmpty &&
                    _currentCharIndex < widget.word.th.length - 1) {
                  setState(() {
                    _currentCharIndex++;
                    _points.clear();
                  });
                } else {
                  setState(() => _isSuccess = true);
                  ref.read(ttsServiceProvider).speak(widget.word.th);
                  Future.delayed(const Duration(seconds: 1), () {
                    widget.onAnswer(true);
                  });
                }
              },
              child: Text(_currentCharIndex < widget.word.th.length - 1
                  ? 'Ďalší znak'
                  : 'Hotovo'),
            ),
          ],
        ),
        if (_isSuccess) ...[
          const SizedBox(height: 16),
          const Icon(Icons.check_circle, color: Colors.green, size: 48),
        ],
        const Spacer(),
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
    textPainter.paint(
      canvas,
      Offset(
        (size.width - textPainter.width) / 2,
        (size.height - textPainter.height) / 2,
      ),
    );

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

  @override
  bool shouldRepaint(covariant _TracingPainter oldDelegate) {
    return oldDelegate.points != points;
  }
}
