import 'dart:math';
import 'package:thajcina/ui/widgets/tone_rule_matrix_widget.dart';

class AssessmentResult {
  final double score; // 0-100%
  final bool isPassing;
  final String feedbackEn;
  final String feedbackSk;

  AssessmentResult({
    required this.score,
    required this.isPassing,
    required this.feedbackEn,
    required this.feedbackSk,
  });
}

class PronunciationAssessmentService {
  AssessmentResult evaluatePronunciation(
      List<double> userPitchSamples, ThaiTone targetTone) {
    if (userPitchSamples.isEmpty) {
      return AssessmentResult(
        score: 0,
        isPassing: false,
        feedbackEn: 'No audio detected.',
        feedbackSk: 'Nezaznamenal sa žiadny zvuk.',
      );
    }

    final normalizedUser = _normalizeContour(userPitchSamples);
    final targetContour = _getTargetContour(targetTone, normalizedUser.length);

    double mse = 0;
    for (int i = 0; i < normalizedUser.length; i++) {
      mse += pow(normalizedUser[i] - targetContour[i], 2);
    }
    mse /= normalizedUser.length;

    // Convert MSE to a 0-100 score.  Max difference for 0-1 normalized sequences is ~1.
    // If MSE is 0, score is 100.
    double scoreDouble = (1.0 - mse) * 100.0;
    scoreDouble = scoreDouble.clamp(0.0, 100.0);

    bool isPassing = scoreDouble >= 80.0;

    String feedbackEn = 'Good tone!';
    String feedbackSk = 'Dobrý tón!';

    if (!isPassing) {
      feedbackEn = _getFeedbackEn(targetTone);
      feedbackSk = _getFeedbackSk(targetTone);
    }

    return AssessmentResult(
      score: scoreDouble,
      isPassing: isPassing,
      feedbackEn: feedbackEn,
      feedbackSk: feedbackSk,
    );
  }

  String _getFeedbackEn(ThaiTone tone) {
    switch (tone) {
      case ThaiTone.mid:
        return 'Try to keep your voice flat and steady.';
      case ThaiTone.low:
        return 'Start low and keep it low.';
      case ThaiTone.falling:
        return 'Start high and drop sharply.';
      case ThaiTone.high:
        return 'Start high and go slightly higher.';
      case ThaiTone.rising:
        return 'Drop slightly then rise sharply.';
    }
  }

  String _getFeedbackSk(ThaiTone tone) {
    switch (tone) {
      case ThaiTone.mid:
        return 'Snažte sa udržať hlas rovný a stabilný.';
      case ThaiTone.low:
        return 'Začnite nízko a udržte hlas nízko.';
      case ThaiTone.falling:
        return 'Začnite vysoko a prudko klesnite.';
      case ThaiTone.high:
        return 'Začnite vysoko a choďte ešte vyššie.';
      case ThaiTone.rising:
        return 'Mierne klesnite a potom prudko stúpnite.';
    }
  }

  List<double> _normalizeContour(List<double> samples) {
    if (samples.isEmpty) return [];
    double minVal = samples.reduce(min);
    double maxVal = samples.reduce(max);

    if (maxVal - minVal < 0.0001) {
      return List.filled(samples.length, 0.5); // Flat line
    }

    return samples.map((v) => (v - minVal) / (maxVal - minVal)).toList();
  }

  // Target tone profiles for: Mid, Low, Falling, High, Rising
  List<double> _getTargetContour(ThaiTone tone, int length) {
    if (length == 0) return [];
    List<double> contour = [];
    for (int i = 0; i < length; i++) {
      double t = length > 1 ? i / (length - 1) : 0.5; // t from 0 to 1
      switch (tone) {
        case ThaiTone.mid:
        case ThaiTone.low:
          // Flat tones normalize to 0.5 in our min-max scaler
          contour.add(0.5);
          break;
        case ThaiTone.falling:
          // Falling tone: 1.0 down to 0.0
          contour.add(1.0 - t);
          break;
        case ThaiTone.high:
          // High tone: 0.0 up to 1.0
          contour.add(t);
          break;
        case ThaiTone.rising:
          // Rising tone: dips from 0.5 to 0.0, then rises to 1.0
          if (t < 0.5) {
            contour.add(0.5 - t); // t=0 -> 0.5, t=0.5 -> 0.0
          } else {
            contour.add((t - 0.5) * 2.0); // t=0.5 -> 0.0, t=1.0 -> 1.0
          }
          break;
      }
    }
    return contour;
  }
}
