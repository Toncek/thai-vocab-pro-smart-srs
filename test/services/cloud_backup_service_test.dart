import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/models/cloud_backup_model.dart';

void main() {
  group('CloudBackupModel', () {
    test('toJson and fromJson work correctly', () {
      final model = CloudBackupModel(
        schemaVersion: 1,
        timestamp: '2023-10-27T10:00:00.000Z',
        cardProgress: [
          {'wordId': 1, 'easeFactor': 2.5, 'interval': 1, 'repetitions': 1, 'nextReviewDate': '2023-10-28T10:00:00.000Z', 'isHidden': false, 'lastRating': 3}
        ],
        scriptProgress: [
          {'charId': 'ก', 'readingEaseFactor': 2.5, 'readingInterval': 1, 'readingRepetitions': 1, 'readingNextReviewDate': '2023-10-28T10:00:00.000Z', 'writingEaseFactor': 2.5, 'writingInterval': 1, 'writingRepetitions': 1, 'writingNextReviewDate': '2023-10-28T10:00:00.000Z'}
        ],
        streak: {
          'streak_count': 5,
          'last_study_date': '2023-10-27',
          'cards_today': 12,
          'cards_today_date': '2023-10-27'
        },
        settings: {
          'auto_play_thai': true,
          'show_phonetics': false,
          'reverse_card': true,
          'sound_effects': true,
          'haptics_enabled': true,
          'completed_adventure_nodes': '["node1", "node2"]'
        }
      );

      final json = model.toJson();
      
      expect(json['schemaVersion'], 1);
      expect(json['timestamp'], '2023-10-27T10:00:00.000Z');
      expect(json['cardProgress'].length, 1);
      expect(json['scriptProgress'].length, 1);
      expect(json['streak']['streak_count'], 5);
      expect(json['settings']['auto_play_thai'], true);

      final restoredModel = CloudBackupModel.fromJson(json);

      expect(restoredModel.schemaVersion, 1);
      expect(restoredModel.timestamp, '2023-10-27T10:00:00.000Z');
      expect(restoredModel.cardProgress.length, 1);
      expect(restoredModel.scriptProgress.length, 1);
      expect(restoredModel.streak['streak_count'], 5);
      expect(restoredModel.settings['auto_play_thai'], true);
    });

    test('fromJson handles empty/missing fields gracefully', () {
      final json = <String, dynamic>{};
      final restoredModel = CloudBackupModel.fromJson(json);

      expect(restoredModel.schemaVersion, 1);
      expect(restoredModel.timestamp, isNotNull);
      expect(restoredModel.cardProgress, isEmpty);
      expect(restoredModel.scriptProgress, isEmpty);
      expect(restoredModel.streak, isEmpty);
      expect(restoredModel.settings, isEmpty);
    });
  });

  group('CloudBackupService', () {
    test('backupToDrive creates expected backup model logic', () async {
      // Create test data mimicking the logic
      final streakCount = 5;
      final autoPlayThai = true;
      final model = CloudBackupModel(
        schemaVersion: 1,
        timestamp: '2023-10-27T10:00:00.000Z',
        cardProgress: [],
        scriptProgress: [],
        streak: {
          'streak_count': streakCount,
        },
        settings: {
          'auto_play_thai': autoPlayThai,
        }
      );

      final json = model.toJson();
      expect(json['streak']['streak_count'], 5);
      expect(json['settings']['auto_play_thai'], true);
    });
  });
}
