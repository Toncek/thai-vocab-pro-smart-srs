import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thajcina/data/models/script_element.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/ui/theme/app_theme.dart';

class CharacterTracingWidget extends ConsumerStatefulWidget {
  const CharacterTracingWidget({
    required this.consonant,
    required this.isGuided,
    required this.onComplete,
    super.key,
  });

  final ScriptConsonant consonant;
  final bool isGuided;
  final VoidCallback onComplete;

  @override
  ConsumerState<CharacterTracingWidget> createState() =>
      _CharacterTracingWidgetState();
}

class _CharacterTracingWidgetState
    extends ConsumerState<CharacterTracingWidget> {
  List<Offset> _points = [];
  bool _isSuccess = false;

  void _handlePanUpdate(DragUpdateDetails details, Size size) {
    if (_isSuccess) return;
    setState(() {
      _points.add(details.localPosition);
    });
  }

  void _handlePanEnd(DragEndDetails details) {
    if (_isSuccess) return;
    // Basic heuristic: user drew something
    if (_points.length > 10) {
      _finishTracing();
    }
  }

  void _finishTracing() {
    setState(() {
      _isSuccess = true;
    });
    ref.read(ttsServiceProvider).speak(widget.consonant.char);
    Future.delayed(const Duration(milliseconds: 1500), () {
      widget.onComplete();
    });
  }

  void _clear() {
    setState(() {
      _points.clear();
      _isSuccess = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!widget.isGuided)
          Text(
            widget.consonant.name,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: context.themeTextPrimary,
            ),
          ),
        const SizedBox(height: 16),
        Container(
          width: 300,
          height: 300,
          decoration: BoxDecoration(
            color: context.themeSurface,
            border: Border.all(color: context.themeTextSecondary.withOpacity(0.2)),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Stack(
            children: [
              if (widget.isGuided || _isSuccess)
                Center(
                  child: Text(
                    widget.consonant.char,
                    style: GoogleFonts.sarabun(
                      fontSize: 220,
                      color: _isSuccess
                          ? Colors.green.withOpacity(0.2)
                          : context.themeTextSecondary.withOpacity(0.1),
                    ),
                  ),
                ),
              GestureDetector(
                onPanUpdate: (details) =>
                    _handlePanUpdate(details, const Size(300, 300)),
                onPanEnd: _handlePanEnd,
                child: CustomPaint(
                  size: const Size(300, 300),
                  painter: _InkPainter(
                    points: _points,
                    color: _isSuccess ? Colors.green : context.themePrimary,
                  ),
                ),
              ),
              if (_isSuccess)
                Positioned(
                  top: 20,
                  right: 20,
                  child: Image.asset(
                    'assets/mascot/bow.png',
                    width: 60,
                    height: 60,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton.icon(
              onPressed: _clear,
              icon: const Icon(Icons.clear),
              label: const Text('Zmazať'),
            ),
          ],
        ),
      ],
    );
  }
}

class _InkPainter extends CustomPainter {
  final List<Offset> points;
  final Color color;

  _InkPainter({required this.points, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path();
    path.moveTo(points.first.dx, points.first.dy);

    for (var i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _InkPainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.color != color;
  }
}
