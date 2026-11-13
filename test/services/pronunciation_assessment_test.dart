import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/services/pronunciation_assessment_service.dart';
import 'package:thajcina/ui/widgets/tone_rule_matrix_widget.dart';

void main() {
  late PronunciationAssessmentService service;

  setUp(() {
    service = PronunciationAssessmentService();
  });

  group('Pronunciation Assessment', () {
    test('Empty input returns 0 score', () {
      final result = service.evaluatePronunciation([], ThaiTone.mid);
      expect(result.score, 0);
      expect(result.isPassing, false);
      expect(result.feedbackEn, 'No audio detected.');
    });

    test('Ideal Mid tone contour', () {
      // For Mid tone, our target is 0.5 flat line.
      // So if user provides [0.5, 0.5, 0.5], normalized it becomes [0.5, 0.5, 0.5]
      final result =
          service.evaluatePronunciation([100, 100, 100], ThaiTone.mid);
      expect(result.score, 100.0);
      expect(result.isPassing, true);
    });

    test('Ideal Low tone contour', () {
      // Low tone target is 0.5 flat line after normalization
      final result = service.evaluatePronunciation([50, 50, 50], ThaiTone.low);
      expect(result.score, 100.0);
      expect(result.isPassing, true);
    });

    test('Ideal Falling tone contour', () {
      // Falling: 1.0 -> 0.0
      // User input: [200, 100] -> normalized: [1.0, 0.0]
      final result =
          service.evaluatePronunciation([200, 150, 100], ThaiTone.falling);
      expect(result.score, 100.0);
      expect(result.isPassing, true);
    });

    test('Ideal High tone contour', () {
      // High: 0.0 up to 1.0.
      // User: [100, 120] -> normalized: [0.0, 1.0]
      // Target: [0.0, 1.0]
      final result =
          service.evaluatePronunciation([100, 110, 120], ThaiTone.high);
      expect(result.score, 100.0);
      expect(result.isPassing, true);
    });

    test('Ideal Rising tone contour', () {
      // Rising: 0.5 -> 0.0 -> 1.0
      // User: [150, 100, 200] -> normalized: [0.5, 0.0, 1.0]
      // Target: [0.5, 0.0, 1.0]
      final result =
          service.evaluatePronunciation([150, 100, 200], ThaiTone.rising);
      expect(result.score, 100.0);
      expect(result.isPassing, true);
    });

    test('Inverted Falling tone contour (Rising input for Falling target)', () {
      // User: [100, 150, 200] -> normalized: [0.0, 0.5, 1.0]
      // Target (Falling): [1.0, 0.5, 0.0]
      final result =
          service.evaluatePronunciation([100, 150, 200], ThaiTone.falling);
      // MSE: (0-1)^2 + 0 + (1-0)^2 = 2, mean = 2/3, score = (1 - 2/3) * 100 = 33.33
      expect(result.score, closeTo(33.33, 0.1));
      expect(result.isPassing, false);
    });

    test('Boundary accuracy scores', () {
      // Boundary test ~80 score
      // Target Mid: [0.5, 0.5]
      // User: [0, 0.947] -> normalized: [0, 1.0]
      // MSE: (0 - 0.5)^2 + (1.0 - 0.5)^2 = 0.25 + 0.25 = 0.5
      // Score = (1 - 0.5) * 100 = 50 -> fail
      final failResult =
          service.evaluatePronunciation([100, 200], ThaiTone.mid);
      expect(failResult.isPassing, false);
    });
  });
}
