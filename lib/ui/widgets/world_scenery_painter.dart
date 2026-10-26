import 'package:flutter/material.dart';

class WorldSceneryPainter extends CustomPainter {
  final int chapterId;

  WorldSceneryPainter({required this.chapterId});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Simplistic drawing based on chapter range
    if (chapterId <= 10) {
      paint.color = Colors.green.shade200;
      canvas.drawRect(Rect.fromLTWH(0, size.height * 0.7, size.width, size.height * 0.3), paint);

      paint.color = Colors.brown;
      canvas.drawRect(Rect.fromLTWH(size.width * 0.2, size.height * 0.4, 20, size.height * 0.3), paint);

      paint.color = Colors.green.shade700;
      canvas.drawCircle(Offset(size.width * 0.2 + 10, size.height * 0.4), 40, paint);
    } else if (chapterId <= 20) {
      paint.color = Colors.grey.shade300;
      canvas.drawRect(Rect.fromLTWH(0, size.height * 0.7, size.width, size.height * 0.3), paint);

      paint.color = Colors.grey.shade600;
      canvas.drawRect(Rect.fromLTWH(size.width * 0.5, size.height * 0.2, 30, size.height * 0.5), paint);

      paint.color = Colors.yellow.shade700;
      canvas.drawCircle(Offset(size.width * 0.5 + 15, size.height * 0.2), 30, paint);
    } else if (chapterId <= 35) {
      paint.color = Colors.brown.shade300;
      canvas.drawRect(Rect.fromLTWH(0, size.height * 0.7, size.width, size.height * 0.3), paint);

      paint.color = Colors.orange.shade200;
      canvas.drawRect(Rect.fromLTWH(size.width * 0.1, size.height * 0.3, size.width * 0.8, size.height * 0.4), paint);

      paint.color = Colors.red.shade700;
      final path = Path()
        ..moveTo(size.width * 0.1, size.height * 0.3)
        ..lineTo(size.width * 0.5, size.height * 0.1)
        ..lineTo(size.width * 0.9, size.height * 0.3)
        ..close();
      canvas.drawPath(path, paint);
    } else {
      paint.color = Colors.blueGrey.shade200;
      canvas.drawRect(Rect.fromLTWH(0, size.height * 0.7, size.width, size.height * 0.3), paint);

      paint.color = Colors.blueGrey.shade700;
      canvas.drawRect(Rect.fromLTWH(size.width * 0.3, size.height * 0.3, 80, size.height * 0.4), paint);
      canvas.drawRect(Rect.fromLTWH(size.width * 0.6, size.height * 0.2, 60, size.height * 0.5), paint);
    }
  }

  @override
  bool shouldRepaint(covariant WorldSceneryPainter oldDelegate) {
    return oldDelegate.chapterId != chapterId;
  }
}
