import 'dart:ui';

class TracingCanvasController {
  final List<Offset?> _points = [];

  void addPoint(Offset? point) {
    _points.add(point);
  }

  void clear() {
    _points.clear();
  }

  List<Offset?> get points => List.unmodifiable(_points);

  Path get smoothPath {
    final path = Path();
    if (_points.isEmpty) return path;

    List<Offset> currentStroke = [];

    void addStrokeToPath() {
      if (currentStroke.isEmpty) return;
      if (currentStroke.length == 1) {
        path.addOval(Rect.fromCircle(center: currentStroke.first, radius: 1));
        return;
      }
      if (currentStroke.length == 2) {
        path.moveTo(currentStroke.first.dx, currentStroke.first.dy);
        path.lineTo(currentStroke.last.dx, currentStroke.last.dy);
        return;
      }

      path.moveTo(currentStroke.first.dx, currentStroke.first.dy);
      for (int i = 1; i < currentStroke.length - 1; i++) {
        final p0 = currentStroke[i];
        final p1 = currentStroke[i + 1];
        path.quadraticBezierTo(
          p0.dx,
          p0.dy,
          (p0.dx + p1.dx) / 2,
          (p0.dy + p1.dy) / 2,
        );
      }
      path.lineTo(currentStroke.last.dx, currentStroke.last.dy);
    }

    for (final point in _points) {
      if (point == null) {
        addStrokeToPath();
        currentStroke.clear();
      } else {
        currentStroke.add(point);
      }
    }
    addStrokeToPath();

    return path;
  }

  double calculateAccuracy(Path guidePath, {int samplePoints = 100}) {
    if (_points.isEmpty) return 0.0;

    final smoothMetrics = smoothPath.computeMetrics().toList();
    if (smoothMetrics.isEmpty) return 0.0;

    final guideMetrics = guidePath.computeMetrics().toList();
    if (guideMetrics.isEmpty) return 0.0;

    double totalError = 0.0;
    int samples = 0;

    for (final metric in smoothMetrics) {
      final length = metric.length;
      if (length == 0) continue;
      
      final step = length / samplePoints;
      
      for (double d = 0; d <= length; d += step) {
        final pos = metric.getTangentForOffset(d)?.position;
        if (pos == null) continue;

        double minDistance = double.infinity;
        for (final guideMetric in guideMetrics) {
          final guideLength = guideMetric.length;
          if (guideLength == 0) continue;
          
          final guideStep = guideLength / (samplePoints * 2);
          for (double gd = 0; gd <= guideLength; gd += guideStep) {
            final guidePos = guideMetric.getTangentForOffset(gd)?.position;
            if (guidePos != null) {
              final dist = (pos - guidePos).distance;
              if (dist < minDistance) {
                minDistance = dist;
              }
            }
          }
        }
        
        if (minDistance != double.infinity) {
          totalError += minDistance;
          samples++;
        }
      }
    }

    if (samples == 0) return 0.0;

    final avgError = totalError / samples;
    const double maxTolerance = 50.0;
    
    double accuracy = 100.0 * (1.0 - (avgError / maxTolerance));
    return accuracy.clamp(0.0, 100.0);
  }
}
