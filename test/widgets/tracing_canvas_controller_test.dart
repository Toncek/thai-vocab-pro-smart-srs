import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/widgets/tracing_canvas_controller.dart';

void main() {
  group('TracingCanvasController', () {
    late TracingCanvasController controller;

    setUp(() {
      controller = TracingCanvasController();
    });

    test('Initial state is empty', () {
      expect(controller.points, isEmpty);
      expect(controller.smoothPath.computeMetrics().isEmpty, isTrue);
    });

    test('addPoint and clear work correctly', () {
      controller.addPoint(const Offset(0, 0));
      controller.addPoint(const Offset(10, 10));
      controller.addPoint(null);
      
      expect(controller.points.length, 3);
      
      controller.clear();
      expect(controller.points, isEmpty);
    });

    test('smoothPath generates a smooth path from points', () {
      controller.addPoint(const Offset(0, 0));
      controller.addPoint(const Offset(10, 10));
      controller.addPoint(const Offset(20, 0));
      controller.addPoint(const Offset(30, 10));
      
      final path = controller.smoothPath;
      final metrics = path.computeMetrics().toList();
      
      expect(metrics.isNotEmpty, isTrue);
    });

    test('calculateAccuracy returns high score for closely identical paths', () {
      controller.addPoint(const Offset(0, 0));
      controller.addPoint(const Offset(50, 0));
      controller.addPoint(const Offset(100, 0));
      
      final guidePath = Path()
        ..moveTo(0, 0)
        ..lineTo(100, 0);
        
      final accuracy = controller.calculateAccuracy(guidePath);
      expect(accuracy, greaterThan(99.0));
      expect(accuracy, lessThanOrEqualTo(100.0));
    });

    test('calculateAccuracy returns 0% for completely off paths', () {
      controller.addPoint(const Offset(0, 100));
      controller.addPoint(const Offset(50, 100));
      controller.addPoint(const Offset(100, 100));
      
      final guidePath = Path()
        ..moveTo(0, 0)
        ..lineTo(100, 0);
        
      final accuracy = controller.calculateAccuracy(guidePath);
      expect(accuracy, equals(0.0));
    });

    test('calculateAccuracy returns between 0% and 100% for partially off paths', () {
      controller.addPoint(const Offset(0, 25));
      controller.addPoint(const Offset(50, 25));
      controller.addPoint(const Offset(100, 25));
      
      final guidePath = Path()
        ..moveTo(0, 0)
        ..lineTo(100, 0);
        
      final accuracy = controller.calculateAccuracy(guidePath);
      
      expect(accuracy, greaterThan(0.0));
      expect(accuracy, lessThan(100.0));
    });
  });
}
