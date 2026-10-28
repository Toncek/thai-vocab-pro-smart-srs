import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/services/script_curriculum_service.dart';

void main() {
  group('ScriptCurriculumService', () {
    late ScriptCurriculumService service;

    setUp(() {
      service = ScriptCurriculumService();
    });

    test('getUnlockedStageForChapter returns correct stage', () {
      expect(service.getUnlockedStageForChapter(1, {}), 1);
      expect(service.getUnlockedStageForChapter(5, {}), 1);
      expect(service.getUnlockedStageForChapter(6, {}), 2);
      expect(service.getUnlockedStageForChapter(15, {}), 2);
      expect(service.getUnlockedStageForChapter(16, {}), 3);
      expect(service.getUnlockedStageForChapter(30, {}), 3);
      expect(service.getUnlockedStageForChapter(31, {}), 4);
      expect(service.getUnlockedStageForChapter(80, {}), 4);
    });

    test('getConfusablePairsForPractice returns correct pairs', () {
      final pairs = service.getConfusablePairsForPractice(['บ']);
      expect(pairs.contains('บ'), true);
      expect(pairs.contains('ป'), true);
      expect(pairs.contains('ษ'), true);
      expect(pairs.contains('ด'), false);
    });
  });
}
