import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'syllable_breakdown.dart';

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
  final String? practicalGuideEn;
  final String? practicalGuideSk;
  final String? practicalGuideCz;

  const ThaiStrokeGuide({
    required this.char,
    required this.category,
    required this.strokes,
    this.practicalGuideEn,
    this.practicalGuideSk,
    this.practicalGuideCz,
  });

  /// Returns the practical drawing instruction for [lang] ('sk', 'cz'/'cs', 'en'/'enph').
  String? practicalGuide([String lang = 'en']) {
    switch (lang.toLowerCase()) {
      case 'sk':
        return practicalGuideSk ?? practicalGuideEn;
      case 'cz':
      case 'cs':
        return practicalGuideCz ?? practicalGuideEn;
      case 'en':
      case 'enph':
      default:
        return practicalGuideEn;
    }
  }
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
          Offset(0.58, 0.38),
          Offset(0.64, 0.30),
          Offset(0.70, 0.38),
          Offset(0.64, 0.44),
          Offset(0.64, 0.72),
          Offset(0.22, 0.46),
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

  /// Curated practical drawing instructions for all 44 Thai consonants in English, Slovak, and Czech.
  static const Map<String, ({String en, String sk, String cz})> consonantPracticalGuides = {
    'ก': (
      en: 'Start at the bottom-left; draw up, form the beak curving left then right across the top arch, and pull straight down to the bottom-right.',
      sk: 'Začni vľavo dole v bode 1; ťahaj nahor, vytvor zobáčik doľava, prejdi horným oblúkom doprava a zíď zvisle dole.',
      cz: 'Začni vlevo dole v bodě 1; táhni nahoru, vytvoř zobáček doleva, projdi horním obloukem doprava a sjeď svisle dolů.',
    ),
    'ข': (
      en: 'Start at the top-left head loop; loop clockwise, draw down the left side, curve across the bottom, then pull straight up on the right.',
      sk: 'Začni slučkou vľavo hore v bode 1; sprav slučku v smere hodinových ručičiek, zíď dole po ľavej strane, prejdi spodkom a potiahni nahor vpravo.',
      cz: 'Začni smyčkou vlevo nahoře v bodě 1; udělej smyčku po směru hodinových ručiček, sjeď dolů po levé straně, projdi spodem a vytáhni nahoru vpravo.',
    ),
    'ฃ': (
      en: 'Start with the notched top-left head loop; draw down the left side, curve across the bottom, and finish with a vertical upstroke on the right.',
      sk: 'Začni vrúbkovanou slučkou vľavo hore v bode 1; zíď dole po ľavej strane, prejdi spodkom a potiahni nahor vpravo.',
      cz: 'Začni vroubkovanou smyčkou vlevo nahoře v bodě 1; sjeď dolů po levé straně, projdi spodem a vytáhni nahoru vpravo.',
    ),
    'ค': (
      en: 'Start at the top-left head loop; loop counter-clockwise outward, pull down the left side, curve across the top arch, and pull down to the bottom-right.',
      sk: 'Začni vonkajšou slučkou vľavo hore v bode 1; zíď dole, pokračuj horným oblúkom doprava a zíď zvisle dole vpravo.',
      cz: 'Začni vnější smyčkou vlevo nahoře v bodě 1; sjeď dolů, pokračuj horním obloukem doprava a sjeď svisle dolů vpravo.',
    ),
    'ฅ': (
      en: 'Start at the top-left head loop with a notched crest; draw down the left side, curve across the top arch, and pull straight down on the right.',
      sk: 'Začni vrúbkovanou slučkou vľavo hore v bode 1; zíď dole, prejdi horným oblúkom doprava a zíď zvisle dole vpravo.',
      cz: 'Začni vroubkovanou smyčkou vlevo nahoře v bodě 1; sjeď dolů, projdi horním obloukem doprava a sjeď svisle dolů vpravo.',
    ),
    'ฆ': (
      en: 'Start at the top-left notched loop; draw down, form the lower-left loop, curve across the bottom, and finish with a vertical upstroke on the right.',
      sk: 'Začni vnútornou slučkou vľavo hore v bode 1; zíď dole, vytvor spodnú slučku, prejdi spodkom a potiahni zvisle nahor vpravo.',
      cz: 'Začni vnitřní smyčkou vlevo nahoře v bodě 1; sjeď dolů, vytvoř spodní smyčku, projdi spodem a vytáhni svisle nahoru vpravo.',
    ),
    'ง': (
      en: 'Start at the top-right head loop; make a clockwise loop, draw straight down on the right side, then sweep diagonally upward to the left in a long open tail.',
      sk: 'Začni slučkou vpravo hore v bode 1; urob slučku v smere hodinových ručičiek, zíď zvisle dole vpravo a potiahni dlhý šikmý chvost nahor doľava.',
      cz: 'Začni smyčkou vpravo nahoře v bodě 1; udělej smyčku po směru hodinových ručiček, sjeď svisle dolů vpravo a vytáhni dlouhý šikmý ocas nahoru doleva.',
    ),
    'จ': (
      en: 'Start at the bottom-left head loop; loop counter-clockwise, curve down and across the bottom, then pull up and arch over the top to the left.',
      sk: 'Začni slučkou vľavo dole v bode 1; sprav slučku, oblúkom prejdi spodkom, vytiahni nahor a zakonči horným oblúkom doľava.',
      cz: 'Začni smyčkou vlevo dole v bodě 1; udělej smyčku, obloukem projdi spodem, vytáhni nahoru a zakonči horním obloukem doleva.',
    ),
    'ฉ': (
      en: 'Start at the bottom-left loop; draw up and arch over, draw down to form a bottom loop, and finish with an arched top right.',
      sk: 'Začni slučkou vľavo dole v bode 1; vytiahni nahor, prejdi spodnou slučkou a zakonči oblúkom vpravo hore.',
      cz: 'Začni smyčkou vlevo dole v bodě 1; vytáhni nahoru, projdi spodní smyčkou a zakonči obloukem vpravo nahoře.',
    ),
    'ช': (
      en: 'Start at the top-left head loop; draw down the left side, curve across the bottom, pull up the right side, and finish with an upward flicking tail.',
      sk: 'Začni slučkou vľavo hore v bode 1; zíď dole, prejdi spodkom doprava, potiahni nahor a zakonči šikmým chvostíkom vpravo hore.',
      cz: 'Začni smyčkou vlevo nahoře v bodě 1; sjeď dolů, projdi spodem doprava, vytáhni nahoru a zakonči šikmým ocáskem vpravo nahoře.',
    ),
    'ซ': (
      en: 'Start at the notched top-left loop; draw down the left side, curve across the bottom, pull up the right side, and finish with an upward flicking tail.',
      sk: 'Začni vrúbkovanou slučkou vľavo hore v bode 1; zíď dole, prejdi spodkom doprava, potiahni nahor a zakonči šikmým chvostíkom vpravo hore.',
      cz: 'Začni vroubkovanou smyčkou vlevo nahoře v bodě 1; sjeď dolů, projdi spodem doprava, vytáhni nahoru a zakonči šikmým ocáskem vpravo nahoře.',
    ),
    'ฌ': (
      en: 'Start at the bottom-left loop; draw up to form the beak, curve down into an inner bottom loop, and finish with a vertical upstroke on the right.',
      sk: 'Začni slučkou vľavo dole v bode 1; ťahaj nahor so zobáčikom, zíď dole do vnútornej slučky a potiahni zvisle nahor vpravo.',
      cz: 'Začni smyčkou vlevo dole v bodě 1; táhni nahoru se zobáčkem, sjeď dolů do vnitřní smyčky a vytáhni svisle nahoru vpravo.',
    ),
    'ญ': (
      en: 'Start at the bottom-left loop; draw up and across the arch, pull down to the bottom right, and complete with the detached lower pedestal stroke.',
      sk: 'Začni slučkou vľavo dole v bode 1; potiahni hore, vytvor horný oblúk, zíď doprava dole a doplň samostatný spodný podstavec.',
      cz: 'Začni smyčkou vlevo dole v bodě 1; vytáhni nahoru, vytvoř horní oblouk, sjeď doprava dolů a doplň samostatný spodní podstavec.',
    ),
    'ฎ': (
      en: 'Start at the top-inner loop; pull down, arch over the top, extend straight down below the baseline, and finish with a loop and flourish.',
      sk: 'Začni vnútornou slučkou v bode 1; zíď dole, vytvor vysoký oblúk, potiahni pod základnú čiaru a zakonči slučkou s chvostíkom.',
      cz: 'Začni vnitřní smyčkou v bodě 1; sjeď dolů, vytvoř vysoký oblouk, protáhni pod základní linku a zakonči smyčkou s ocáskem.',
    ),
    'ฏ': (
      en: 'Start at the top-inner loop; pull down, arch over the top, extend below baseline with a zigzag wave, and finish with a loop.',
      sk: 'Začni vnútornou slučkou v bode 1; zíď dole, vytvor vysoký oblúk, potiahni pod linku so zubatou vlnkou a zakonči slučkou.',
      cz: 'Začni vnitřní smyčkou v bodě 1; sjeď dolů, vytvoř vysoký oblouk, protáhni pod linku se zubatou vlnkou a zakonči smyčkou.',
    ),
    'ฐ': (
      en: 'Start at the top-inner loop; draw down, curve along the bottom and arch over the top; then draw the detached ornate base below.',
      sk: 'Začni vnútornou slučkou v bode 1; zíď dole, prejdi spodkom a uzavri horným oblúkom; potom nakresli samostatný ozdobný podstavec dole.',
      cz: 'Začni vnitřní smyčkou v bodě 1; sjeď dolů, projdi spodem a uzavři horním obloukem; poté nakresli samostatný ozdobný podstavec dole.',
    ),
    'ฑ': (
      en: 'Start at the notched top-left loop; draw down, then up and arch over to finish with a vertical downstroke on the right.',
      sk: 'Začni vrúbkovanou slučkou vľavo hore v bode 1; zíď dole, vybehni nahor oblúkom a zíď zvisle dole vpravo.',
      cz: 'Začni vroubkovanou smyčkou vlevo nahoře v bodě 1; sjeď dolů, vyběhni nahoru obloukem a sjeď svisle dolů vpravo.',
    ),
    'ฒ': (
      en: 'Start at the top-inner loop with a notched crest; draw down, rise up into a middle loop, and finish with a vertical downstroke on the right.',
      sk: 'Začni vnútornou slučkou so zárezom v bode 1; zíď dole, prejdi strednou slučkou a zíď zvisle vpravo dole.',
      cz: 'Začni vnitřní smyčkou se zářezem v bodě 1; sjeď dolů, projdi střední smyčkou a sjeď svisle vpravo dolů.',
    ),
    'ณ': (
      en: 'Start at the top-inner loop; pull down, arch over the top, form a rear loop near the bottom right, and pull straight up.',
      sk: 'Začni vnútornou slučkou v bode 1; zíď dole, vytvor horný oblúk, sprav zadnú slučku vpravo dole a potiahni zvisle nahor.',
      cz: 'Začni vnitřní smyčkou v bodě 1; sjeď dolů, vytvoř horní oblouk, udělej zadní smyčku vpravo dole a vytáhni svisle nahoru.',
    ),
    'ด': (
      en: 'Start at the top-inner loop; curve down to the left, arch over the top to the right, and pull straight down to the bottom-right.',
      sk: 'Začni vnútornou slučkou v bode 1; zíď šikmo doľava dole, vytvor horný oblúk doprava a potiahni zvisle dole.',
      cz: 'Začni vnitřní smyčkou v bodě 1; sjeď šikmo doleva dolů, vytvoř horní oblouk doprava a táhni svisle dolů.',
    ),
    'ต': (
      en: 'Start at the top-inner loop; curve down to the left, draw up into an indented top crest, and pull straight down on the right.',
      sk: 'Začni vnútornou slučkou v bode 1; zíď doľava dole, potiahni nahor so zubatým horným oblúkom a zíď zvisle dole vpravo.',
      cz: 'Začni vnitřní smyčkou v bodě 1; sjeď doleva dolů, vytáhni nahoru se zubatým horním obloukem a sjeď svisle dolů vpravo.',
    ),
    'ถ': (
      en: 'Start at the bottom-left inner loop; loop upward, rise along the left side, form the beak and top arch, then pull straight down to the bottom-right.',
      sk: 'Začni vnútornou slučkou vľavo dole v bode 1; ťahaj nahor po ľavej strane, vytvor zobáčik, horný oblúk a zíď zvisle dole vpravo.',
      cz: 'Začni vnitřní smyčkou vlevo dole v bodě 1; táhni nahoru po levé straně, vytvoř zobáček, horní oblouk a sjeď svisle dolů vpravo.',
    ),
    'ท': (
      en: 'Start at the top-left loop; pull straight down, slant up to the top-right arch, and pull down to the bottom-right.',
      sk: 'Začni slučkou vľavo hore v bode 1; zíď zvisle dole, šikmo vybehni do horného oblúka a zíď zvisle dole vpravo.',
      cz: 'Začni smyčkou vlevo nahoře v bodě 1; sjeď svisle dolů, šikmo vyběhni do horního oblouku a sjeď svisle dolů vpravo.',
    ),
    'ธ': (
      en: 'Start at the loopless middle-left; draw down, curve across the bottom, pull up to the top, form a loopless beak/crest, and arch over.',
      sk: 'Začni bez slučky vľavo v bode 1; zíď dole, prejdi spodkom, potiahni nahor, vytvor zobáčik a zakonči horným oblúkom.',
      cz: 'Začni bez smyčky vlevo v bodě 1; sjeď dolů, projdi spodem, vytáhni nahoru, vytvoř zobáček a zakonči horním obloukem.',
    ),
    'น': (
      en: 'Start at the top-left loop; pull straight down, slant up to the rear bottom loop, and pull straight up on the right.',
      sk: 'Začni slučkou vľavo hore v bode 1; zíď zvisle dole, prejdi šikmo do zadnej slučky vpravo dole a potiahni zvisle nahor.',
      cz: 'Začni smyčkou vlevo nahoře v bodě 1; sjeď svisle dolů, projdi šikmo do zadní smyčky vpravo dole a vytáhni svisle nahoru.',
    ),
    'บ': (
      en: 'Start at the top-left loop; pull straight down, curve across the bottom to the right, and pull straight up to the top-right.',
      sk: 'Začni slučkou vľavo hore v bode 1; zíď zvisle dole, prejdi po spodku doprava a potiahni zvisle nahor.',
      cz: 'Začni smyčkou vlevo nahoře v bodě 1; sjeď svisle dolů, projdi po spodku doprava a vytáhni svisle nahoru.',
    ),
    'ป': (
      en: 'Start at the top-left loop; pull straight down, curve across the bottom, and pull straight up past the top line in a tall tail.',
      sk: 'Začni slučkou vľavo hore v bode 1; zíď dole, prejdi spodkom doprava a potiahni vysokú zvislú čiaru vysoko nad hornú linku.',
      cz: 'Začni smyčkou vlevo nahoře v bodě 1; sjeď dolů, projdi spodem doprava a vytáhni vysokou svislou čáru vysoko nad horní linku.',
    ),
    'ผ': (
      en: 'Start at the top-inner loop; pull down, bounce up to half height, bounce down, and pull straight up to the top-right.',
      sk: 'Začni vnútornou slučkou vľavo hore v bode 1; zíď dole, sprav stredný nízky zub nahor a nadol a potiahni zvisle nahor vpravo.',
      cz: 'Začni vnitřní smyčkou vlevo nahoře v bodě 1; sjeď dolů, udělej střední nízký zub nahoru a dolů a vytáhni svisle nahoru vpravo.',
    ),
    'ฝ': (
      en: 'Start at the top-inner loop; pull down, make the short central zigzag peak, and pull straight up past the top in a tall tail.',
      sk: 'Začni vnútornou slučkou vľavo hore v bode 1; zíď dole, sprav nízky stredný zub a potiahni vysoký chvost vysoko nad hornú linku.',
      cz: 'Začni vnitřní smyčkou vlevo nahoře v bodě 1; sjeď dolů, udělej nízký střední zub a vytáhni vysoký ocas vysoko nad horní linku.',
    ),
    'พ': (
      en: 'Start at the top-left loop; pull down, rise all the way to the top line, pull down to the bottom, and pull straight up on the right.',
      sk: 'Začni slučkou vľavo hore v bode 1; zíď dole, potiahni stredný hrot až po hornú linku, zíď dole a zakonči zvislým ťahom nahor.',
      cz: 'Začni smyčkou vlevo nahoře v bodě 1; sjeď dolů, vytáhni střední hrot až po horní linku, sjeď dolů a zakonči svislým tahem nahoru.',
    ),
    'ฟ': (
      en: 'Start at the top-left loop; pull down, make the full-height middle peak, and pull straight up past the top in a tall tail.',
      sk: 'Začni slučkou vľavo hore v bode 1; zíď dole, vytvor plný stredný hrot a potiahni zvislý chvost vysoko nad hornú linku.',
      cz: 'Začni smyčkou vlevo nahoře v bodě 1; sjeď dolů, vytvoř plný střední hrot a vytáhni svislý ocas vysoko nad horní linku.',
    ),
    'ภ': (
      en: 'Start at the bottom-left loop opening outward; pull up along the left, form the beak and top arch, and pull straight down on the right.',
      sk: 'Začni vonkajšou slučkou vľavo dole v bode 1; ťahaj nahor, vytvor zobáčik, horný oblúk a zíď zvisle dole vpravo.',
      cz: 'Začni vnější smyčkou vlevo dole v bodě 1; táhni nahoru, vytvoř zobáček, horní oblouk a sjeď svisle dolů vpravo.',
    ),
    'ม': (
      en: 'Start at the top-left loop; pull straight down, loop forward at the bottom-left, cross to the bottom-right, and pull straight up.',
      sk: 'Začni slučkou vľavo hore v bode 1; zíď dole, sprav prednú slučku vľavo dole, prejdi doprava a potiahni zvisle nahor.',
      cz: 'Začni smyčkou vlevo nahoře v bodě 1; sjeď dolů, udělej přední smyčku vlevo dole, projdi doprava a vytáhni svisle nahoru.',
    ),
    'ย': (
      en: 'Start at the top-left loop; form the indented double-curve cheek on the left, curve along the bottom, and pull straight up on the right.',
      sk: 'Začni slučkou vľavo hore v bode 1; vytvor dvojitý zub na ľavom líci, prejdi spodkom a potiahni zvisle nahor vpravo.',
      cz: 'Začni smyčkou vlevo nahoře v bodě 1; vytvoř dvojitý zub na levé tváři, projdi spodem a vytáhni svisle nahoru vpravo.',
    ),
    'ร': (
      en: 'Start at the bottom-left loop; pull straight up, curve over to the right along the top roof, and hook slightly upward.',
      sk: 'Začni slučkou vľavo dole v bode 1; potiahni zvisle nahor, vytvor vodorovnú hornú striešku doprava s miernym nadvihnutím.',
      cz: 'Začni smyčkou vlevo dole v bodě 1; vytáhni svisle nahoru, vytvoř vodorovnou horní stříšku doprava s mírným zvednutím.',
    ),
    'ล': (
      en: 'Start at the bottom-left loop; pull straight down, curve up along the inner arch, and curve over the top arch to the bottom-right.',
      sk: 'Začni slučkou vľavo dole v bode 1; zíď na spodok, vybehni vnútorným oblúkom a zakonči veľkým horným oblúkom doprava dole.',
      cz: 'Začni smyčkou vlevo dole v bodě 1; sjeď na spodek, vyběhni vnitřním obloukem a zakonči velkým horním obloukem doprava dolů.',
    ),
    'ว': (
      en: 'Start at the bottom-left loop; pull straight up the left side and curve over the top arch to the right.',
      sk: 'Začni slučkou vľavo dole v bode 1; potiahni zvisle nahor po ľavej strane a ukonči horným oblúkom doprava.',
      cz: 'Začni smyčkou vlevo dole v bodě 1; vytáhni svisle nahoru po levé straně a ukonči horním obloukem doprava.',
    ),
    'ศ': (
      en: 'Start at the top-left loop; draw the main body like ค, then add the upper angled slash stroke on the top right.',
      sk: 'Začni slučkou vľavo hore v bode 1; obkresli hlavné telo ako pri znaku ค a doplň šikmý chvostík na hornom oblúku vpravo.',
      cz: 'Začni smyčkou vlevo nahoře v bodě 1; obkresli hlavní tělo jako u znaku ค a doplň šikmý ocásek na horním oblouku vpravo.',
    ),
    'ษ': (
      en: 'Start at the top-left loop; draw the U-shaped body like บ, then draw the inner diagonal stroke starting from the middle.',
      sk: 'Začni slučkou vľavo hore v bode 1; nakresli telo ako pri znaku บ a potom doplň vnútornú slučku či šikmú čiaru uprostred.',
      cz: 'Začni smyčkou vlevo nahoře v bodě 1; nakresli tělo jako u znaku บ a poté doplň vnitřní smyčku či šikmou čáru uprostřed.',
    ),
    'ส': (
      en: 'Start at the bottom-left loop; trace the body like ล, then add the flicking upper tail on the top-right.',
      sk: 'Začni slučkou vľavo dole v bode 1; nakresli oblúky ako pri znaku ล a pridaj šikmý chvostík vystupujúci vpravo hore.',
      cz: 'Začni smyčkou vlevo dole v bodě 1; nakresli oblouky jako u znaku ล a přidej šikmý ocásek vystupující vpravo nahoře.',
    ),
    'ห': (
      en: 'Start at the top-left loop; pull straight down, slant diagonally up to a loop at the top-right, and pull straight down.',
      sk: 'Začni slučkou vľavo hore v bode 1; zíď dole, vybehni šikmo nahor do druhej slučky vpravo hore a zíď zvisle dole.',
      cz: 'Začni smyčkou vlevo nahoře v bodě 1; sjeď dolů, vyběhni šikmo nahoru do druhé smyčky vpravo nahoře a sjeď svisle dolů.',
    ),
    'ฬ': (
      en: 'Start at the top-inner loop; draw the W-body like ผ, extend the right stroke upward and finish with a loop and flourish.',
      sk: 'Začni vnútornou slučkou vľavo hore v bode 1; nakresli telo ako pri znaku ผ, potiahni pravý ťah nahor a zakonči slučkou s chvostíkom.',
      cz: 'Začni vnitřní smyčkou vlevo nahoře v bodě 1; nakresli tělo jako u znaku ผ, vytáhni pravý tah nahoru a zakonči smyčkou s ocáskem.',
    ),
    'อ': (
      en: 'Start at the top-left loop; pull straight down, curve along the bottom, rise up the right side and curve over the top arch to the left.',
      sk: 'Začni slučkou vľavo hore v bode 1; zíď dole, prejdi spodným oblúkom, vytiahni nahor vpravo a uzavri horným oblúkom doľava.',
      cz: 'Začni smyčkou vlevo nahoře v bodě 1; sjeď dolů, projdi spodním obloukem, vytáhni nahoru vpravo a uzavři horním obloukem doleva.',
    ),
    'ฮ': (
      en: 'Start at the top-left loop; draw the body like อ, and finish with a curled loop and flourish at the top-right.',
      sk: 'Začni slučkou vľavo hore v bode 1; nakresli telo ako pri znaku อ a na hornom oblúku vpravo zakonči zatočenou slučkou.',
      cz: 'Začni smyčkou vlevo nahoře v bodě 1; nakresli tělo jako u znaku อ a na horním oblouku vpravo zakonči zatočenou smyčkou.',
    ),
  };

  /// Returns the curated [ThaiStrokeGuide] for [char], or a clean fallback
  /// guide when an unmapped character is encountered.
  static ThaiStrokeGuide forChar(String char) {
    final curated = guides[char];
    final practical = consonantPracticalGuides[char];
    if (curated != null) {
      if (practical != null &&
          (curated.practicalGuideEn == null ||
              curated.practicalGuideSk == null ||
              curated.practicalGuideCz == null)) {
        return ThaiStrokeGuide(
          char: curated.char,
          category: curated.category,
          strokes: curated.strokes,
          practicalGuideEn: curated.practicalGuideEn ?? practical.en,
          practicalGuideSk: curated.practicalGuideSk ?? practical.sk,
          practicalGuideCz: curated.practicalGuideCz ?? practical.cz,
        );
      }
      return curated;
    }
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
      practicalGuideEn: practical?.en,
      practicalGuideSk: practical?.sk,
      practicalGuideCz: practical?.cz,
    );
  }

  /// Computes clear directional arrow markers along stroke segments and endpoints.
  ///
  /// Places:
  /// (a) Initial arrow after start circle along first segment (`dist >= 12.0`).
  /// (b) Midpoint arrows on segments `>= 22.0` spaced `>= 26.0` px from start circles and previous arrows.
  /// (c) Terminal directional arrow near `stroke.last` when `lastDist >= 16.0` and `>= 20.0` px from previous arrows.
  static List<({Offset position, double angle, double size})> computeArrowMarkers(
    List<List<Offset>> strokes,
  ) {
    final markers = <({Offset position, double angle, double size})>[];
    if (strokes.isEmpty) return markers;

    final startPoints = strokes
        .where((s) => s.isNotEmpty)
        .map((s) => s.first)
        .toList(growable: false);

    for (final stroke in strokes) {
      if (stroke.length < 2) continue;

      // (a) Initial arrow after start circle (dist >= 12.0)
      final p0 = stroke[0];
      final p1 = stroke[1];
      final delta0 = p1 - p0;
      final dist0 = delta0.distance;
      if (dist0 >= 12.0) {
        final dir0 = delta0 / dist0;
        final arrowDist =
            math.min(dist0, math.max(12.0, math.min(22.0, dist0 * 0.55)));
        final pos0 = p0 + dir0 * arrowDist;
        final bool farFromStart =
            startPoints.every((sp) => (pos0 - sp).distance >= 12.0);
        if (farFromStart) {
          markers.add((
            position: pos0,
            angle: math.atan2(delta0.dy, delta0.dx),
            size: 9.0,
          ));
        }
      }

      // (b) Midpoint arrows on segments >= 22.0 spaced >= 26.0 px from start circles and previous arrows
      for (int i = 0; i < stroke.length - 1; i++) {
        final sp0 = stroke[i];
        final sp1 = stroke[i + 1];
        final sDelta = sp1 - sp0;
        final sDist = sDelta.distance;
        if (sDist >= 22.0) {
          final mid = sp0 + sDelta * 0.5;
          final bool farFromStart =
              startPoints.every((sp) => (mid - sp).distance >= 26.0);
          final bool farFromPrev =
              markers.every((m) => (m.position - mid).distance >= 26.0);
          if (farFromStart && farFromPrev) {
            markers.add((
              position: mid,
              angle: math.atan2(sDelta.dy, sDelta.dx),
              size: 7.5,
            ));
          }
        }
      }

      // (c) Terminal directional arrow near stroke.last when lastDist >= 16.0 and >= 20.0 px from previous arrows
      final lp0 = stroke[stroke.length - 2];
      final lp1 = stroke.last;
      final lastDelta = lp1 - lp0;
      final lastDist = lastDelta.distance;
      if (lastDist >= 16.0) {
        final lastDir = lastDelta / lastDist;
        final termDist = math.min(8.0, lastDist * 0.25);
        final termPos = lp1 - lastDir * termDist;
        final bool farFromStart =
            startPoints.every((sp) => (termPos - sp).distance >= 12.0);
        final bool farFromPrev =
            markers.every((m) => (m.position - termPos).distance >= 20.0);
        if (farFromStart && farFromPrev) {
          markers.add((
            position: termPos,
            angle: math.atan2(lastDelta.dy, lastDelta.dx),
            size: 8.0,
          ));
        }
      }
    }

    return markers;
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

  static final RegExp _drawableThaiRegex =
      RegExp(r'[\u0E01-\u0E3A\u0E40-\u0E45\u0E47-\u0E4E]');

  static const Set<String> _preposedVowels = {'เ', 'แ', 'โ', 'ใ', 'ไ'};

  static bool _isConsonant(String ch) {
    if (ch.isEmpty) return false;
    final code = ch.codeUnitAt(0);
    return code >= 0x0E01 && code <= 0x0E2E;
  }

  static String _extractDrawable(String text) {
    return _drawableThaiRegex.allMatches(text).map((m) => m.group(0)!).join();
  }

  static String _swapPreposedVowels(String text) {
    final chars = text.split('');
    final result = <String>[];
    int i = 0;
    while (i < chars.length) {
      final ch = chars[i];
      if (_preposedVowels.contains(ch) &&
          i + 1 < chars.length &&
          _isConsonant(chars[i + 1])) {
        result.add(chars[i + 1]);
        result.add(ch);
        i += 2;
      } else {
        result.add(ch);
        i += 1;
      }
    }
    return result.join();
  }

  /// Reorders [rawThai] into consonant-first stroke tracing order.
  ///
  /// Extracts drawable Thai characters (`[\u0E01-\u0E3A\u0E40-\u0E45\u0E47-\u0E4E]`)
  /// and ensures any pre-posed vowel (`เ`, `แ`, `โ`, `ใ`, `ไ`) is traced AFTER
  /// its initial consonant(s).
  static String orderTracingCharacters(
    String rawThai, {
    List<SyllableBreakdown>? syllables,
  }) {
    final rawExtracted = _extractDrawable(rawThai);
    if (rawExtracted.isEmpty) {
      return '';
    }

    if (syllables != null && syllables.isNotEmpty) {
      final syllableExtractedList =
          syllables.map((s) => _extractDrawable(s.rawSyllable)).toList();
      final allSyllablesExtracted = syllableExtractedList.join();

      if (allSyllablesExtracted == rawExtracted) {
        final buffer = StringBuffer();
        for (int idx = 0; idx < syllables.length; idx++) {
          final s = syllables[idx];
          final sExtracted = syllableExtractedList[idx];
          if (sExtracted.isEmpty) continue;

          if (_preposedVowels.contains(sExtracted[0])) {
            final v = sExtracted[0];
            final initCons = _extractDrawable(s.initialConsonantChar);
            if (initCons.isNotEmpty &&
                sExtracted.substring(v.length).startsWith(initCons)) {
              final remainder = sExtracted.substring(v.length + initCons.length);
              buffer.write(initCons);
              buffer.write(v);
              buffer.write(remainder);
              continue;
            }
          }
          buffer.write(_swapPreposedVowels(sExtracted));
        }
        return buffer.toString();
      }
    }

    return _swapPreposedVowels(rawExtracted);
  }
}
