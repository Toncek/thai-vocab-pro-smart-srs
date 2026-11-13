import 'package:flutter/material.dart';

class WorldSceneryPainter extends CustomPainter {
  static const Set<String> supportedBiomeIds = {
    'river_city',
    'learning_house',
    'chiang_mai_home',
    'city_rhythm',
    'southbound_detour',
    'coastal_nature',
    'life_on_move',
    'thai_atlas',
  };

  final int chapterId;
  final String? biomeId;
  final bool isDark;

  WorldSceneryPainter({
    required this.chapterId,
    this.biomeId,
    this.isDark = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint();

    final palette = paletteForBiome(biomeId, chapterId: chapterId, isDark: isDark);

    paint.shader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: palette,
    ).createShader(rect);

    canvas.drawRect(rect, paint);

    // Subtle decorative contours
    final circlePaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.03)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
        Offset(size.width * 0.85, size.height * 0.2), 60, circlePaint);
    canvas.drawCircle(
        Offset(size.width * 0.15, size.height * 0.8), 80, circlePaint);
  }

  static List<Color> paletteForBiome(
      String? biome, {int chapterId = 1, bool isDark = false}) {
    final alpha = isDark ? 0.18 : 0.22;

    switch (biome) {
      case 'river_city':
        return [
          (isDark ? Colors.teal.shade900 : Colors.teal.shade50)
              .withValues(alpha: alpha),
          (isDark ? Colors.cyan.shade800 : Colors.cyan.shade100)
              .withValues(alpha: alpha),
        ];
      case 'learning_house':
        return [
          (isDark ? Colors.amber.shade900 : Colors.amber.shade50)
              .withValues(alpha: alpha),
          (isDark ? Colors.orange.shade800 : Colors.orange.shade100)
              .withValues(alpha: alpha),
        ];
      case 'chiang_mai_home':
        return [
          (isDark ? Colors.green.shade900 : Colors.green.shade50)
              .withValues(alpha: alpha),
          (isDark ? Colors.teal.shade800 : Colors.teal.shade100)
              .withValues(alpha: alpha),
        ];
      case 'city_rhythm':
        return [
          (isDark ? Colors.indigo.shade900 : Colors.indigo.shade50)
              .withValues(alpha: alpha),
          (isDark ? Colors.blueGrey.shade800 : Colors.blueGrey.shade100)
              .withValues(alpha: alpha),
        ];
      case 'southbound_detour':
        return [
          (isDark ? Colors.cyan.shade900 : Colors.cyan.shade50)
              .withValues(alpha: alpha),
          (isDark ? Colors.blue.shade800 : Colors.lightBlue.shade100)
              .withValues(alpha: alpha),
        ];
      case 'coastal_nature':
        return [
          (isDark ? Colors.lightGreen.shade900 : Colors.lightGreen.shade50)
              .withValues(alpha: alpha),
          (isDark ? Colors.green.shade800 : Colors.green.shade100)
              .withValues(alpha: alpha),
        ];
      case 'life_on_move':
        return [
          (isDark ? Colors.deepPurple.shade900 : Colors.purple.shade50)
              .withValues(alpha: alpha),
          (isDark ? Colors.purple.shade800 : Colors.deepPurple.shade100)
              .withValues(alpha: alpha),
        ];
      case 'thai_atlas':
        return [
          (isDark ? Colors.yellow.shade900 : Colors.yellow.shade50)
              .withValues(alpha: alpha),
          (isDark ? Colors.amber.shade800 : Colors.amber.shade100)
              .withValues(alpha: alpha),
        ];
      default:
        // Fallback by act index derived from chapterId 1..80
        final actIndex = ((chapterId - 1) ~/ 10).clamp(0, 7);
        final fallbackBiomes = [
          'river_city',
          'learning_house',
          'chiang_mai_home',
          'city_rhythm',
          'southbound_detour',
          'coastal_nature',
          'life_on_move',
          'thai_atlas',
        ];
        return paletteForBiome(fallbackBiomes[actIndex],
            chapterId: chapterId, isDark: isDark);
    }
  }

  @override
  bool shouldRepaint(covariant WorldSceneryPainter oldDelegate) {
    return oldDelegate.chapterId != chapterId ||
        oldDelegate.biomeId != biomeId ||
        oldDelegate.isDark != isDark;
  }
}
