import 'package:flutter/material.dart';
import 'package:thajcina/data/database/app_database.dart';

class CharacterTracingWidget extends StatefulWidget {
  final Word word;
  final List<Word> chapterWords;
  final Function(bool) onAnswer;

  const CharacterTracingWidget({
    super.key,
    required this.word, required this.chapterWords,
    required this.onAnswer,
  });

  @override
  State<CharacterTracingWidget> createState() => _CharacterTracingWidgetState();
}

class _CharacterTracingWidgetState extends State<CharacterTracingWidget> {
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
        Text(
          'Nakresli znak pre slovo: ${widget.word.th}',
          style: const TextStyle(fontSize: 18, color: Colors.grey),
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
                  RenderBox renderBox = context.findRenderObject() as RenderBox;
                  _points.add(renderBox.globalToLocal(details.globalPosition));
                });
              },
              onPanEnd: (details) {
                _points.add(null);
              },
              child: CustomPaint(
                painter: _TracingPainter(_points, widget.word.th.isNotEmpty && _currentCharIndex < widget.word.th.length ? widget.word.th[_currentCharIndex] : '?'),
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
              style: ElevatedButton.styleFrom(backgroundColor: Colors.grey.shade200, foregroundColor: Colors.black),
              child: const Text('Vymazať'),
            ),
            ElevatedButton(
              onPressed: () {
                if (widget.word.th.isNotEmpty && _currentCharIndex < widget.word.th.length - 1) {
                  setState(() {
                    _currentCharIndex++;
                    _points.clear();
                  });
                } else {
                  widget.onAnswer(_points.where((p) => p != null).length > 10);
                }
              },
              child: Text(_currentCharIndex < widget.word.th.length - 1 ? 'Ďalší znak' : 'Hotovo'),
            ),
          ],
        ),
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
