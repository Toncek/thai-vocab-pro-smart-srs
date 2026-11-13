import 'package:flutter/material.dart';

/// Broad anatomical category of a Thai character's primary stroke start.
enum StrokeGuideCategory {
  looplessBeak,
  topLeftLoop,
  topInnerLoop,
  topRightLoop,
  bottomLeftLoop,
  dependentVowel,
  independentVowel,
}

/// Curated normalized stroke-path definition for a Thai character.
///
/// Each entry in [strokes] is a sequence of normalized `(u, v)` waypoints in
/// `[0.0, 1.0]` relative to the rendered glyph's bounding box on the tracing
/// canvas. Multi-stroke Thai characters (such as `ญ`, `ฐ`, `ษ`, `ะ`, `แ`, `ำ`)
/// contain one waypoint list per stroke in writing order.
class ThaiStrokeGuide {
  final String char;
  final StrokeGuideCategory category;
  final List<List<Offset>> strokes;

  const ThaiStrokeGuide({
    required this.char,
    required this.category,
    required this.strokes,
  });
}

/// Curated per-character stroke guide catalog and coordinate resolver.
class ThaiStrokeGuides {
  ThaiStrokeGuides._();

  static const Set<String> _dependentMarks = {
    'ั',
    'ิ',
    'ี',
    'ึ',
    'ื',
    'ุ',
    'ู',
    'ฺ',
    '็',
    '์',
    'ํ',
    'ำ',
    '่',
    '้',
    '๊',
    '๋',
  };

  /// Returns `true` when [char] is a combining vowel, tone mark, or `ำ`
  /// that requires a muted placeholder carrier (`อ`) on the tracing canvas.
  static bool isDependentMark(String char) {
    if (char.isEmpty) return false;
    final first = char.runes.first;
    return _dependentMarks.contains(char) ||
        (first >= 0x0E31 && first <= 0x0E3A) ||
        (first >= 0x0E47 && first <= 0x0E4E);
  }

  /// Curated stroke definitions for all 44 Thai consonants, curriculum vowels,
  /// diacritics, and tone marks.
  static const Map<String, ThaiStrokeGuide> guides = {
    // --- Consonants (44) ---
    'ก': ThaiStrokeGuide(
      char: 'ก',
      category: StrokeGuideCategory.looplessBeak,
      strokes: [
        [
          Offset(0.22, 0.74),
          Offset(0.22, 0.46),
          Offset(0.15, 0.40),
          Offset(0.32, 0.29),
          Offset(0.58, 0.28),
          Offset(0.78, 0.40),
          Offset(0.78, 0.74),
        ],
      ],
    ),
    'ข': ThaiStrokeGuide(
      char: 'ข',
      category: StrokeGuideCategory.topLeftLoop,
      strokes: [
        [
          Offset(0.28, 0.36),
          Offset(0.38, 0.44),
          Offset(0.26, 0.56),
          Offset(0.26, 0.72),
          Offset(0.52, 0.74),
          Offset(0.76, 0.72),
          Offset(0.76, 0.30),
        ],
      ],
    ),
    'ฃ': ThaiStrokeGuide(
      char: 'ฃ',
      category: StrokeGuideCategory.topLeftLoop,
      strokes: [
        [
          Offset(0.26, 0.36),
          Offset(0.38, 0.30),
          Offset(0.44, 0.42),
          Offset(0.26, 0.58),
          Offset(0.26, 0.72),
          Offset(0.52, 0.74),
          Offset(0.76, 0.72),
          Offset(0.76, 0.30),
        ],
      ],
    ),
    'ค': ThaiStrokeGuide(
      char: 'ค',
      category: StrokeGuideCategory.topInnerLoop,
      strokes: [
        [
          Offset(0.42, 0.46),
          Offset(0.24, 0.72),
          Offset(0.24, 0.42),
          Offset(0.52, 0.28),
          Offset(0.78, 0.42),
          Offset(0.78, 0.74),
        ],
      ],
    ),
    'ฅ': ThaiStrokeGuide(
      char: 'ฅ',
      category: StrokeGuideCategory.topInnerLoop,
      strokes: [
        [
          Offset(0.40, 0.46),
          Offset(0.24, 0.72),
          Offset(0.24, 0.40),
          Offset(0.46, 0.34),
          Offset(0.58, 0.28),
          Offset(0.78, 0.42),
          Offset(0.78, 0.74),
        ],
      ],
    ),
    'ฆ': ThaiStrokeGuide(
      char: 'ฆ',
      category: StrokeGuideCategory.topInnerLoop,
      strokes: [
        [
          Offset(0.36, 0.44),
          Offset(0.22, 0.72),
          Offset(0.22, 0.42),
          Offset(0.44, 0.32),
          Offset(0.58, 0.72),
          Offset(0.78, 0.72),
          Offset(0.78, 0.30),
        ],
      ],
    ),
    'ง': ThaiStrokeGuide(
      char: 'ง',
      category: StrokeGuideCategory.topRightLoop,
      strokes: [
        [
          Offset(0.64, 0.34),
          Offset(0.64, 0.72),
          Offset(0.26, 0.56),
        ],
      ],
    ),
    'จ': ThaiStrokeGuide(
      char: 'จ',
      category: StrokeGuideCategory.bottomLeftLoop,
      strokes: [
        [
          Offset(0.44, 0.56),
          Offset(0.26, 0.70),
          Offset(0.26, 0.42),
          Offset(0.52, 0.28),
          Offset(0.76, 0.42),
          Offset(0.76, 0.74),
        ],
      ],
    ),
    'ฉ': ThaiStrokeGuide(
      char: 'ฉ',
      category: StrokeGuideCategory.bottomLeftLoop,
      strokes: [
        [
          Offset(0.30, 0.68),
          Offset(0.24, 0.42),
          Offset(0.52, 0.28),
          Offset(0.78, 0.42),
          Offset(0.76, 0.72),
          Offset(0.64, 0.66),
        ],
      ],
    ),
    'ช': ThaiStrokeGuide(
      char: 'ช',
      category: StrokeGuideCategory.topLeftLoop,
      strokes: [
        [
          Offset(0.28, 0.36),
          Offset(0.38, 0.44),
          Offset(0.26, 0.58),
          Offset(0.26, 0.72),
          Offset(0.54, 0.74),
          Offset(0.76, 0.72),
          Offset(0.76, 0.36),
          Offset(0.88, 0.22),
        ],
      ],
    ),
    'ซ': ThaiStrokeGuide(
      char: 'ซ',
      category: StrokeGuideCategory.topLeftLoop,
      strokes: [
        [
          Offset(0.26, 0.36),
          Offset(0.38, 0.30),
          Offset(0.42, 0.44),
          Offset(0.26, 0.58),
          Offset(0.26, 0.72),
          Offset(0.54, 0.74),
          Offset(0.76, 0.72),
          Offset(0.76, 0.36),
          Offset(0.88, 0.22),
        ],
      ],
    ),
    'ฌ': ThaiStrokeGuide(
      char: 'ฌ',
      category: StrokeGuideCategory.bottomLeftLoop,
      strokes: [
        [
          Offset(0.24, 0.68),
          Offset(0.20, 0.40),
          Offset(0.38, 0.32),
          Offset(0.54, 0.70),
          Offset(0.64, 0.46),
          Offset(0.82, 0.46),
          Offset(0.82, 0.74),
        ],
      ],
    ),
    'ญ': ThaiStrokeGuide(
      char: 'ญ',
      category: StrokeGuideCategory.bottomLeftLoop,
      strokes: [
        [
          Offset(0.30, 0.64),
          Offset(0.22, 0.38),
          Offset(0.44, 0.28),
          Offset(0.64, 0.66),
          Offset(0.80, 0.66),
          Offset(0.80, 0.28),
        ],
        [
          Offset(0.34, 0.80),
          Offset(0.56, 0.86),
          Offset(0.78, 0.80),
        ],
      ],
    ),
    'ฎ': ThaiStrokeGuide(
      char: 'ฎ',
      category: StrokeGuideCategory.bottomLeftLoop,
      strokes: [
        [
          Offset(0.36, 0.62),
          Offset(0.24, 0.40),
          Offset(0.18, 0.34),
          Offset(0.48, 0.26),
          Offset(0.72, 0.38),
          Offset(0.72, 0.84),
          Offset(0.52, 0.88),
          Offset(0.44, 0.80),
        ],
      ],
    ),
    'ฏ': ThaiStrokeGuide(
      char: 'ฏ',
      category: StrokeGuideCategory.bottomLeftLoop,
      strokes: [
        [
          Offset(0.36, 0.62),
          Offset(0.24, 0.40),
          Offset(0.18, 0.34),
          Offset(0.48, 0.26),
          Offset(0.72, 0.38),
          Offset(0.72, 0.80),
          Offset(0.60, 0.88),
          Offset(0.48, 0.80),
          Offset(0.40, 0.88),
        ],
      ],
    ),
    'ฐ': ThaiStrokeGuide(
      char: 'ฐ',
      category: StrokeGuideCategory.bottomLeftLoop,
      strokes: [
        [
          Offset(0.38, 0.60),
          Offset(0.24, 0.40),
          Offset(0.48, 0.26),
          Offset(0.74, 0.36),
          Offset(0.74, 0.64),
        ],
        [
          Offset(0.30, 0.78),
          Offset(0.54, 0.86),
          Offset(0.78, 0.78),
        ],
      ],
    ),
    'ฑ': ThaiStrokeGuide(
      char: 'ฑ',
      category: StrokeGuideCategory.topLeftLoop,
      strokes: [
        [
          Offset(0.24, 0.38),
          Offset(0.38, 0.30),
          Offset(0.48, 0.38),
          Offset(0.62, 0.28),
          Offset(0.78, 0.40),
          Offset(0.78, 0.74),
          Offset(0.54, 0.72),
        ],
      ],
    ),
    'ฒ': ThaiStrokeGuide(
      char: 'ฒ',
      category: StrokeGuideCategory.topLeftLoop,
      strokes: [
        [
          Offset(0.24, 0.38),
          Offset(0.38, 0.30),
          Offset(0.46, 0.40),
          Offset(0.24, 0.72),
          Offset(0.46, 0.48),
          Offset(0.66, 0.36),
          Offset(0.80, 0.46),
          Offset(0.80, 0.74),
        ],
      ],
    ),
    'ณ': ThaiStrokeGuide(
      char: 'ณ',
      category: StrokeGuideCategory.bottomLeftLoop,
      strokes: [
        [
          Offset(0.26, 0.68),
          Offset(0.22, 0.38),
          Offset(0.46, 0.28),
          Offset(0.60, 0.70),
          Offset(0.78, 0.70),
          Offset(0.78, 0.28),
        ],
      ],
    ),
    'ด': ThaiStrokeGuide(
      char: 'ด',
      category: StrokeGuideCategory.topInnerLoop,
      strokes: [
        [
          Offset(0.42, 0.54),
          Offset(0.24, 0.72),
          Offset(0.24, 0.42),
          Offset(0.52, 0.28),
          Offset(0.78, 0.42),
          Offset(0.78, 0.74),
        ],
      ],
    ),
    'ต': ThaiStrokeGuide(
      char: 'ต',
      category: StrokeGuideCategory.topInnerLoop,
      strokes: [
        [
          Offset(0.42, 0.54),
          Offset(0.24, 0.72),
          Offset(0.24, 0.42),
          Offset(0.46, 0.30),
          Offset(0.56, 0.36),
          Offset(0.78, 0.42),
          Offset(0.78, 0.74),
        ],
      ],
    ),
    'ถ': ThaiStrokeGuide(
      char: 'ถ',
      category: StrokeGuideCategory.bottomLeftLoop,
      strokes: [
        [
          Offset(0.38, 0.66),
          Offset(0.22, 0.72),
          Offset(0.22, 0.44),
          Offset(0.16, 0.38),
          Offset(0.44, 0.28),
          Offset(0.78, 0.42),
          Offset(0.78, 0.74),
        ],
      ],
    ),
    'ท': ThaiStrokeGuide(
      char: 'ท',
      category: StrokeGuideCategory.topInnerLoop,
      strokes: [
        [
          Offset(0.38, 0.36),
          Offset(0.24, 0.56),
          Offset(0.24, 0.74),
          Offset(0.42, 0.38),
          Offset(0.76, 0.38),
          Offset(0.76, 0.74),
        ],
      ],
    ),
    'ธ': ThaiStrokeGuide(
      char: 'ธ',
      category: StrokeGuideCategory.looplessBeak,
      strokes: [
        [
          Offset(0.24, 0.74),
          Offset(0.24, 0.48),
          Offset(0.18, 0.40),
          Offset(0.32, 0.32),
          Offset(0.56, 0.28),
          Offset(0.78, 0.40),
          Offset(0.78, 0.74),
        ],
      ],
    ),
    'น': ThaiStrokeGuide(
      char: 'น',
      category: StrokeGuideCategory.topInnerLoop,
      strokes: [
        [
          Offset(0.34, 0.36),
          Offset(0.24, 0.72),
          Offset(0.56, 0.64),
          Offset(0.76, 0.72),
          Offset(0.76, 0.30),
        ],
      ],
    ),
    'บ': ThaiStrokeGuide(
      char: 'บ',
      category: StrokeGuideCategory.topLeftLoop,
      strokes: [
        [
          Offset(0.24, 0.34),
          Offset(0.24, 0.72),
          Offset(0.52, 0.74),
          Offset(0.78, 0.72),
          Offset(0.78, 0.30),
        ],
      ],
    ),
    'ป': ThaiStrokeGuide(
      char: 'ป',
      category: StrokeGuideCategory.topLeftLoop,
      strokes: [
        [
          Offset(0.24, 0.42),
          Offset(0.24, 0.74),
          Offset(0.52, 0.76),
          Offset(0.78, 0.74),
          Offset(0.78, 0.14),
        ],
      ],
    ),
    'ผ': ThaiStrokeGuide(
      char: 'ผ',
      category: StrokeGuideCategory.topLeftLoop,
      strokes: [
        [
          Offset(0.24, 0.34),
          Offset(0.24, 0.72),
          Offset(0.50, 0.48),
          Offset(0.78, 0.72),
          Offset(0.78, 0.30),
        ],
      ],
    ),
    'ฝ': ThaiStrokeGuide(
      char: 'ฝ',
      category: StrokeGuideCategory.topLeftLoop,
      strokes: [
        [
          Offset(0.24, 0.42),
          Offset(0.24, 0.74),
          Offset(0.50, 0.52),
          Offset(0.78, 0.74),
          Offset(0.78, 0.14),
        ],
      ],
    ),
    'พ': ThaiStrokeGuide(
      char: 'พ',
      category: StrokeGuideCategory.topLeftLoop,
      strokes: [
        [
          Offset(0.22, 0.34),
          Offset(0.22, 0.72),
          Offset(0.50, 0.38),
          Offset(0.78, 0.72),
          Offset(0.78, 0.30),
        ],
      ],
    ),
    'ฟ': ThaiStrokeGuide(
      char: 'ฟ',
      category: StrokeGuideCategory.topLeftLoop,
      strokes: [
        [
          Offset(0.22, 0.42),
          Offset(0.22, 0.74),
          Offset(0.50, 0.46),
          Offset(0.78, 0.74),
          Offset(0.78, 0.14),
        ],
      ],
    ),
    'ภ': ThaiStrokeGuide(
      char: 'ภ',
      category: StrokeGuideCategory.bottomLeftLoop,
      strokes: [
        [
          Offset(0.36, 0.66),
          Offset(0.22, 0.72),
          Offset(0.22, 0.44),
          Offset(0.16, 0.38),
          Offset(0.44, 0.28),
          Offset(0.78, 0.42),
          Offset(0.78, 0.74),
        ],
      ],
    ),
    'ม': ThaiStrokeGuide(
      char: 'ม',
      category: StrokeGuideCategory.topLeftLoop,
      strokes: [
        [
          Offset(0.24, 0.34),
          Offset(0.24, 0.72),
          Offset(0.36, 0.64),
          Offset(0.78, 0.72),
          Offset(0.78, 0.30),
        ],
      ],
    ),
    'ย': ThaiStrokeGuide(
      char: 'ย',
      category: StrokeGuideCategory.topLeftLoop,
      strokes: [
        [
          Offset(0.26, 0.34),
          Offset(0.42, 0.46),
          Offset(0.24, 0.56),
          Offset(0.24, 0.72),
          Offset(0.54, 0.74),
          Offset(0.78, 0.72),
          Offset(0.78, 0.30),
        ],
      ],
    ),
    'ร': ThaiStrokeGuide(
      char: 'ร',
      category: StrokeGuideCategory.bottomLeftLoop,
      strokes: [
        [
          Offset(0.38, 0.68),
          Offset(0.38, 0.44),
          Offset(0.26, 0.36),
          Offset(0.46, 0.28),
          Offset(0.72, 0.32),
        ],
      ],
    ),
    'ล': ThaiStrokeGuide(
      char: 'ล',
      category: StrokeGuideCategory.bottomLeftLoop,
      strokes: [
        [
          Offset(0.36, 0.66),
          Offset(0.24, 0.72),
          Offset(0.24, 0.42),
          Offset(0.52, 0.28),
          Offset(0.78, 0.42),
          Offset(0.78, 0.74),
        ],
      ],
    ),
    'ว': ThaiStrokeGuide(
      char: 'ว',
      category: StrokeGuideCategory.bottomLeftLoop,
      strokes: [
        [
          Offset(0.34, 0.68),
          Offset(0.72, 0.66),
          Offset(0.72, 0.36),
          Offset(0.48, 0.28),
          Offset(0.26, 0.38),
        ],
      ],
    ),
    'ศ': ThaiStrokeGuide(
      char: 'ศ',
      category: StrokeGuideCategory.topInnerLoop,
      strokes: [
        [
          Offset(0.42, 0.54),
          Offset(0.24, 0.72),
          Offset(0.24, 0.42),
          Offset(0.52, 0.28),
          Offset(0.78, 0.44),
          Offset(0.78, 0.74),
          Offset(0.88, 0.22),
        ],
      ],
    ),
    'ษ': ThaiStrokeGuide(
      char: 'ษ',
      category: StrokeGuideCategory.topLeftLoop,
      strokes: [
        [
          Offset(0.24, 0.36),
          Offset(0.24, 0.72),
          Offset(0.52, 0.74),
          Offset(0.78, 0.72),
          Offset(0.78, 0.30),
        ],
        [
          Offset(0.38, 0.54),
          Offset(0.74, 0.44),
        ],
      ],
    ),
    'ส': ThaiStrokeGuide(
      char: 'ส',
      category: StrokeGuideCategory.bottomLeftLoop,
      strokes: [
        [
          Offset(0.36, 0.66),
          Offset(0.24, 0.72),
          Offset(0.24, 0.42),
          Offset(0.52, 0.28),
          Offset(0.76, 0.44),
          Offset(0.76, 0.74),
          Offset(0.88, 0.22),
        ],
      ],
    ),
    'ห': ThaiStrokeGuide(
      char: 'ห',
      category: StrokeGuideCategory.topLeftLoop,
      strokes: [
        [
          Offset(0.24, 0.34),
          Offset(0.24, 0.72),
          Offset(0.52, 0.44),
          Offset(0.76, 0.54),
          Offset(0.76, 0.74),
        ],
      ],
    ),
    'ฬ': ThaiStrokeGuide(
      char: 'ฬ',
      category: StrokeGuideCategory.topLeftLoop,
      strokes: [
        [
          Offset(0.22, 0.40),
          Offset(0.22, 0.74),
          Offset(0.50, 0.46),
          Offset(0.74, 0.74),
          Offset(0.74, 0.24),
          Offset(0.86, 0.18),
        ],
      ],
    ),
    'อ': ThaiStrokeGuide(
      char: 'อ',
      category: StrokeGuideCategory.bottomLeftLoop,
      strokes: [
        [
          Offset(0.44, 0.50),
          Offset(0.24, 0.68),
          Offset(0.52, 0.74),
          Offset(0.76, 0.66),
          Offset(0.76, 0.38),
          Offset(0.48, 0.28),
          Offset(0.26, 0.38),
        ],
      ],
    ),
    'ฮ': ThaiStrokeGuide(
      char: 'ฮ',
      category: StrokeGuideCategory.bottomLeftLoop,
      strokes: [
        [
          Offset(0.44, 0.54),
          Offset(0.24, 0.70),
          Offset(0.52, 0.74),
          Offset(0.76, 0.66),
          Offset(0.76, 0.40),
          Offset(0.48, 0.28),
          Offset(0.26, 0.38),
          Offset(0.78, 0.22),
        ],
      ],
    ),

    // --- Independent & Pre-posed Vowels ---
    'ะ': ThaiStrokeGuide(
      char: 'ะ',
      category: StrokeGuideCategory.independentVowel,
      strokes: [
        [
          Offset(0.30, 0.44),
          Offset(0.56, 0.44),
          Offset(0.78, 0.38),
        ],
        [
          Offset(0.30, 0.66),
          Offset(0.56, 0.66),
          Offset(0.78, 0.60),
        ],
      ],
    ),
    'า': ThaiStrokeGuide(
      char: 'า',
      category: StrokeGuideCategory.independentVowel,
      strokes: [
        [
          Offset(0.26, 0.36),
          Offset(0.58, 0.28),
          Offset(0.74, 0.42),
          Offset(0.74, 0.72),
        ],
      ],
    ),
    'เ': ThaiStrokeGuide(
      char: 'เ',
      category: StrokeGuideCategory.independentVowel,
      strokes: [
        [
          Offset(0.48, 0.70),
          Offset(0.48, 0.30),
        ],
      ],
    ),
    'แ': ThaiStrokeGuide(
      char: 'แ',
      category: StrokeGuideCategory.independentVowel,
      strokes: [
        [
          Offset(0.32, 0.70),
          Offset(0.32, 0.30),
        ],
        [
          Offset(0.68, 0.70),
          Offset(0.68, 0.30),
        ],
      ],
    ),
    'โ': ThaiStrokeGuide(
      char: 'โ',
      category: StrokeGuideCategory.independentVowel,
      strokes: [
        [
          Offset(0.54, 0.70),
          Offset(0.54, 0.22),
          Offset(0.30, 0.18),
          Offset(0.66, 0.14),
        ],
      ],
    ),
    'ใ': ThaiStrokeGuide(
      char: 'ใ',
      category: StrokeGuideCategory.independentVowel,
      strokes: [
        [
          Offset(0.50, 0.70),
          Offset(0.50, 0.22),
          Offset(0.64, 0.16),
          Offset(0.46, 0.14),
          Offset(0.44, 0.24),
        ],
      ],
    ),
    'ไ': ThaiStrokeGuide(
      char: 'ไ',
      category: StrokeGuideCategory.independentVowel,
      strokes: [
        [
          Offset(0.50, 0.70),
          Offset(0.50, 0.24),
          Offset(0.32, 0.18),
          Offset(0.68, 0.14),
        ],
      ],
    ),

    // --- Dependent Vowels & Combining Marks (rendered over/under อ) ---
    'ั': ThaiStrokeGuide(
      char: 'ั',
      category: StrokeGuideCategory.dependentVowel,
      strokes: [
        [
          Offset(0.62, 0.22),
          Offset(0.48, 0.14),
          Offset(0.34, 0.20),
          Offset(0.74, 0.18),
        ],
      ],
    ),
    'ิ': ThaiStrokeGuide(
      char: 'ิ',
      category: StrokeGuideCategory.dependentVowel,
      strokes: [
        [
          Offset(0.70, 0.22),
          Offset(0.30, 0.22),
          Offset(0.46, 0.12),
          Offset(0.70, 0.20),
        ],
      ],
    ),
    'ี': ThaiStrokeGuide(
      char: 'ี',
      category: StrokeGuideCategory.dependentVowel,
      strokes: [
        [
          Offset(0.70, 0.22),
          Offset(0.30, 0.22),
          Offset(0.46, 0.12),
          Offset(0.70, 0.20),
        ],
        [
          Offset(0.70, 0.20),
          Offset(0.70, 0.08),
        ],
      ],
    ),
    'ึ': ThaiStrokeGuide(
      char: 'ึ',
      category: StrokeGuideCategory.dependentVowel,
      strokes: [
        [
          Offset(0.70, 0.22),
          Offset(0.30, 0.22),
          Offset(0.46, 0.12),
          Offset(0.70, 0.20),
        ],
        [
          Offset(0.66, 0.12),
          Offset(0.74, 0.08),
          Offset(0.74, 0.16),
        ],
      ],
    ),
    'ื': ThaiStrokeGuide(
      char: 'ื',
      category: StrokeGuideCategory.dependentVowel,
      strokes: [
        [
          Offset(0.70, 0.22),
          Offset(0.30, 0.22),
          Offset(0.46, 0.12),
          Offset(0.70, 0.20),
        ],
        [
          Offset(0.56, 0.18),
          Offset(0.56, 0.08),
        ],
        [
          Offset(0.70, 0.18),
          Offset(0.70, 0.08),
        ],
      ],
    ),
    'ุ': ThaiStrokeGuide(
      char: 'ุ',
      category: StrokeGuideCategory.dependentVowel,
      strokes: [
        [
          Offset(0.54, 0.82),
          Offset(0.64, 0.80),
          Offset(0.64, 0.94),
        ],
      ],
    ),
    'ู': ThaiStrokeGuide(
      char: 'ู',
      category: StrokeGuideCategory.dependentVowel,
      strokes: [
        [
          Offset(0.48, 0.82),
          Offset(0.58, 0.82),
          Offset(0.58, 0.92),
          Offset(0.74, 0.90),
        ],
      ],
    ),
    'ฺ': ThaiStrokeGuide(
      char: 'ฺ',
      category: StrokeGuideCategory.dependentVowel,
      strokes: [
        [
          Offset(0.54, 0.84),
          Offset(0.62, 0.84),
          Offset(0.58, 0.90),
        ],
      ],
    ),
    'ำ': ThaiStrokeGuide(
      char: 'ำ',
      category: StrokeGuideCategory.dependentVowel,
      strokes: [
        [
          Offset(0.34, 0.18),
          Offset(0.42, 0.14),
          Offset(0.42, 0.24),
          Offset(0.34, 0.20),
        ],
        [
          Offset(0.58, 0.38),
          Offset(0.80, 0.32),
          Offset(0.86, 0.44),
          Offset(0.86, 0.72),
        ],
      ],
    ),
    'ํ': ThaiStrokeGuide(
      char: 'ํ',
      category: StrokeGuideCategory.dependentVowel,
      strokes: [
        [
          Offset(0.48, 0.16),
          Offset(0.58, 0.12),
          Offset(0.56, 0.22),
          Offset(0.48, 0.18),
        ],
      ],
    ),
    '็': ThaiStrokeGuide(
      char: '็',
      category: StrokeGuideCategory.dependentVowel,
      strokes: [
        [
          Offset(0.36, 0.20),
          Offset(0.52, 0.12),
          Offset(0.68, 0.16),
          Offset(0.68, 0.24),
        ],
      ],
    ),
    '์': ThaiStrokeGuide(
      char: '์',
      category: StrokeGuideCategory.dependentVowel,
      strokes: [
        [
          Offset(0.40, 0.22),
          Offset(0.56, 0.16),
          Offset(0.70, 0.18),
          Offset(0.66, 0.08),
        ],
      ],
    ),

    // --- Tone Marks & Punctuation ---
    '่': ThaiStrokeGuide(
      char: '่',
      category: StrokeGuideCategory.dependentVowel,
      strokes: [
        [
          Offset(0.56, 0.10),
          Offset(0.56, 0.24),
        ],
      ],
    ),
    '้': ThaiStrokeGuide(
      char: '้',
      category: StrokeGuideCategory.dependentVowel,
      strokes: [
        [
          Offset(0.48, 0.14),
          Offset(0.62, 0.14),
          Offset(0.62, 0.24),
        ],
      ],
    ),
    '๊': ThaiStrokeGuide(
      char: '๊',
      category: StrokeGuideCategory.dependentVowel,
      strokes: [
        [
          Offset(0.44, 0.18),
          Offset(0.58, 0.12),
          Offset(0.70, 0.18),
        ],
      ],
    ),
    '๋': ThaiStrokeGuide(
      char: '๋',
      category: StrokeGuideCategory.dependentVowel,
      strokes: [
        [
          Offset(0.48, 0.14),
          Offset(0.58, 0.10),
          Offset(0.58, 0.24),
        ],
      ],
    ),
    'ๆ': ThaiStrokeGuide(
      char: 'ๆ',
      category: StrokeGuideCategory.topLeftLoop,
      strokes: [
        [
          Offset(0.34, 0.34),
          Offset(0.54, 0.44),
          Offset(0.54, 0.72),
          Offset(0.70, 0.36),
        ],
      ],
    ),
    'ฯ': ThaiStrokeGuide(
      char: 'ฯ',
      category: StrokeGuideCategory.topLeftLoop,
      strokes: [
        [
          Offset(0.32, 0.36),
          Offset(0.54, 0.36),
          Offset(0.54, 0.68),
          Offset(0.72, 0.74),
        ],
      ],
    ),
  };

  /// Returns the curated [ThaiStrokeGuide] for [char], or a clean fallback
  /// guide when an unmapped character is encountered.
  static ThaiStrokeGuide forChar(String char) {
    final curated = guides[char];
    if (curated != null) return curated;
    if (isDependentMark(char)) {
      return ThaiStrokeGuide(
        char: char,
        category: StrokeGuideCategory.dependentVowel,
        strokes: const [
          [
            Offset(0.42, 0.20),
            Offset(0.56, 0.14),
            Offset(0.70, 0.20),
          ],
        ],
      );
    }
    return ThaiStrokeGuide(
      char: char,
      category: StrokeGuideCategory.topLeftLoop,
      strokes: const [
        [
          Offset(0.28, 0.38),
          Offset(0.28, 0.72),
          Offset(0.72, 0.72),
          Offset(0.72, 0.34),
        ],
      ],
    );
  }

  /// Resolves curated normalized waypoints for [targetChar] into canvas-space
  /// coordinates matching the centered [TextPainter] layout on [size].
  static List<List<Offset>> resolveWaypoints(
    String targetChar, [
    Size size = const Size(300, 300),
  ]) {
    final bool isDep = isDependentMark(targetChar);
    final String glyphToRender = isDep ? 'อ$targetChar' : targetChar;

    final textPainter = TextPainter(
      text: TextSpan(
        text: glyphToRender,
        style: TextStyle(
          fontSize: isDep ? 160 : 200,
          color: Colors.grey.withValues(alpha: 0.25),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final textOffset = Offset(
      (size.width - textPainter.width) / 2,
      (size.height - textPainter.height) / 2,
    );

    final guide = forChar(targetChar);
    return guide.strokes
        .map(
          (stroke) => stroke
              .map(
                (pt) => Offset(
                  textOffset.dx + pt.dx * textPainter.width,
                  textOffset.dy + pt.dy * textPainter.height,
                ),
              )
              .toList(growable: false),
        )
        .toList(growable: false);
  }

  /// Returns the primary curated start point (`1`) for [targetChar] on [size].
  static Offset resolveStartPoint(
    String targetChar, [
    Size size = const Size(300, 300),
  ]) {
    final strokes = resolveWaypoints(targetChar, size);
    if (strokes.isEmpty || strokes.first.isEmpty) {
      return Offset(size.width / 2, size.height / 2);
    }
    return strokes.first.first;
  }
}
