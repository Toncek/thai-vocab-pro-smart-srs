import 'package:flutter/material.dart';

class WorldSceneryPainter extends CustomPainter {
  final int chapterId;

  WorldSceneryPainter({required this.chapterId});

  @override
  void paint(Canvas canvas, Size size) {
    // Keep it clean. No overlapping background shapes.
  }

  @override
  bool shouldRepaint(covariant WorldSceneryPainter oldDelegate) {
    return oldDelegate.chapterId != chapterId;
  }
}
