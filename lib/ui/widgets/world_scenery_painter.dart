import 'package:flutter/material.dart';

class WorldSceneryPainter extends CustomPainter {
  final int chapterId;

  WorldSceneryPainter({required this.chapterId});

  @override
  void paint(Canvas canvas, Size size) {
    // Generate a simple, non-intrusive themed gradient based on chapterId
    final rect = Offset.zero & size;
    final paint = Paint();

    // Choose colors based on chapter ID to give a sense of progression
    Color color1;
    Color color2;

    final idMod = chapterId % 5;
    switch(idMod) {
      case 0:
        color1 = Colors.green.shade50;
        color2 = Colors.teal.shade100;
        break;
      case 1:
        color1 = Colors.orange.shade50;
        color2 = Colors.amber.shade100;
        break;
      case 2:
        color1 = Colors.blue.shade50;
        color2 = Colors.lightBlue.shade100;
        break;
      case 3:
        color1 = Colors.purple.shade50;
        color2 = Colors.deepPurple.shade100;
        break;
      case 4:
      default:
        color1 = Colors.brown.shade50;
        color2 = Colors.orange.shade100;
        break;
    }

    // Check if dark mode is active by looking at the canvas roughly.
    // We don't have context here, but we can assume we want to keep it very subtle.
    // To be perfectly theme-compliant in a CustomPainter without context, we should pass context or colors.
    // For now, we will draw a very subtle gradient that works okay with both,
    // or let's adjust opacity to be extremely light.

    paint.shader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        color1.withValues(alpha: 0.3),
        color2.withValues(alpha: 0.3),
      ],
    ).createShader(rect);

    canvas.drawRect(rect, paint);

    // Draw some subtle decorative circles to give it an "adventure map" feel
    final circlePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.2), 40, circlePaint);
    canvas.drawCircle(Offset(size.width * 0.2, size.height * 0.7), 60, circlePaint);
    canvas.drawCircle(Offset(size.width * 0.6, size.height * 0.9), 30, circlePaint);
  }

  @override
  bool shouldRepaint(covariant WorldSceneryPainter oldDelegate) {
    return oldDelegate.chapterId != chapterId;
  }
}
