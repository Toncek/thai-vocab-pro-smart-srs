import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/services/srs_heat_calendar_service.dart';

void main() {
  late SrsHeatCalendarService service;

  setUp(() {
    service = SrsHeatCalendarService();
  });

  group('calculateHeatLevel', () {
    test('returns 0 for 0 reviews', () {
      expect(service.calculateHeatLevel(0), 0);
      expect(service.calculateHeatLevel(-5), 0);
    });

    test('returns 1 for 1-10 reviews', () {
      expect(service.calculateHeatLevel(1), 1);
      expect(service.calculateHeatLevel(5), 1);
      expect(service.calculateHeatLevel(10), 1);
    });

    test('returns 2 for 11-25 reviews', () {
      expect(service.calculateHeatLevel(11), 2);
      expect(service.calculateHeatLevel(18), 2);
      expect(service.calculateHeatLevel(25), 2);
    });

    test('returns 3 for 26-50 reviews', () {
      expect(service.calculateHeatLevel(26), 3);
      expect(service.calculateHeatLevel(38), 3);
      expect(service.calculateHeatLevel(50), 3);
    });

    test('returns 4 for 51+ reviews', () {
      expect(service.calculateHeatLevel(51), 4);
      expect(service.calculateHeatLevel(100), 4);
    });
  });

  group('calculateStreak', () {
    final refDate = DateTime(2023, 10, 15); // A Sunday

    test('returns 0 for empty records', () {
      expect(service.calculateStreak([], refDate), 0);
    });

    test('returns 1 if only played today', () {
      final records = [
        DailyActivityRecord(
            date: refDate, reviewCount: 5, averageAccuracy: 0.8),
      ];
      expect(service.calculateStreak(records, refDate), 1);
    });

    test('returns 1 if only played yesterday', () {
      final yesterday = refDate.subtract(const Duration(days: 1));
      final records = [
        DailyActivityRecord(
            date: yesterday, reviewCount: 5, averageAccuracy: 0.8),
      ];
      // Streak should be 1 because yesterday is active, even if today is not played yet.
      expect(service.calculateStreak(records, refDate), 1);
    });

    test('returns 0 if last played 2 days ago', () {
      final twoDaysAgo = refDate.subtract(const Duration(days: 2));
      final records = [
        DailyActivityRecord(
            date: twoDaysAgo, reviewCount: 5, averageAccuracy: 0.8),
      ];
      expect(service.calculateStreak(records, refDate), 0);
    });

    test('calculates correct streak with contiguous days ending today', () {
      final records = [
        DailyActivityRecord(
            date: refDate, reviewCount: 5, averageAccuracy: 0.8),
        DailyActivityRecord(
            date: refDate.subtract(const Duration(days: 1)),
            reviewCount: 2,
            averageAccuracy: 0.8),
        DailyActivityRecord(
            date: refDate.subtract(const Duration(days: 2)),
            reviewCount: 1,
            averageAccuracy: 0.8),
      ];
      expect(service.calculateStreak(records, refDate), 3);
    });

    test('calculates correct streak with contiguous days ending yesterday', () {
      final yesterday = refDate.subtract(const Duration(days: 1));
      final records = [
        DailyActivityRecord(
            date: yesterday, reviewCount: 5, averageAccuracy: 0.8),
        DailyActivityRecord(
            date: yesterday.subtract(const Duration(days: 1)),
            reviewCount: 2,
            averageAccuracy: 0.8),
        DailyActivityRecord(
            date: yesterday.subtract(const Duration(days: 2)),
            reviewCount: 1,
            averageAccuracy: 0.8),
      ];
      expect(service.calculateStreak(records, refDate), 3);
    });

    test('ignores days with 0 reviewCount', () {
      final records = [
        DailyActivityRecord(
            date: refDate, reviewCount: 5, averageAccuracy: 0.8),
        DailyActivityRecord(
            date: refDate.subtract(const Duration(days: 1)),
            reviewCount: 0,
            averageAccuracy: 0.8), // gap
        DailyActivityRecord(
            date: refDate.subtract(const Duration(days: 2)),
            reviewCount: 1,
            averageAccuracy: 0.8),
      ];
      // Streak breaks at yesterday because count is 0
      expect(service.calculateStreak(records, refDate), 1);
    });

    test('ignores records in the future', () {
      final tomorrow = refDate.add(const Duration(days: 1));
      final records = [
        DailyActivityRecord(
            date: tomorrow, reviewCount: 5, averageAccuracy: 0.8),
        DailyActivityRecord(
            date: refDate, reviewCount: 2, averageAccuracy: 0.8),
        DailyActivityRecord(
            date: refDate.subtract(const Duration(days: 1)),
            reviewCount: 1,
            averageAccuracy: 0.8),
      ];
      expect(service.calculateStreak(records, refDate), 2);
    });
  });

  group('generateYearlyMatrix', () {
    test('generates matrix for 2023 (non-leap, starts on Sunday)', () {
      // 2023-01-01 is Sunday (weekday 7). My pad logic: if 7, pad = 0.
      final records = [
        DailyActivityRecord(
            date: DateTime(2023, 1, 1), reviewCount: 10, averageAccuracy: 1.0),
        DailyActivityRecord(
            date: DateTime(2023, 1, 2), reviewCount: 5, averageAccuracy: 0.5),
        DailyActivityRecord(
            date: DateTime(2023, 12, 31), reviewCount: 1, averageAccuracy: 0.1),
      ];

      final matrix = service.generateYearlyMatrix(records, 2023);

      expect(matrix.isNotEmpty, true);
      // Week 1 should start on 2023-01-01 since no padding needed
      expect(matrix.first.length, 7);
      expect(matrix.first.first.date.year, 2023);
      expect(matrix.first.first.date.month, 1);
      expect(matrix.first.first.date.day, 1);
      expect(matrix.first.first.reviewCount, 10);

      expect(matrix.first[1].date.day, 2);
      expect(matrix.first[1].reviewCount, 5);

      // Verify the last week has 2023-12-31 with reviewCount 1
      final lastWeek = matrix.last;
      final dec31 = lastWeek.firstWhere(
          (r) => r.date.year == 2023 && r.date.month == 12 && r.date.day == 31);
      expect(dec31.reviewCount, 1);
    });

    test('generates matrix for 2024 (leap year, starts on Monday)', () {
      // 2024-01-01 is Monday (weekday 1). My pad logic: if 1, pad = 1.
      final records = [
        DailyActivityRecord(
            date: DateTime(2024, 1, 1), reviewCount: 5, averageAccuracy: 0.8),
      ];

      final matrix = service.generateYearlyMatrix(records, 2024);

      expect(matrix.isNotEmpty, true);
      expect(matrix.first.length, 7);

      // The first day in the matrix should be the padding day (2023-12-31)
      expect(matrix.first.first.date.year, 2023);
      expect(matrix.first.first.date.month, 12);
      expect(matrix.first.first.date.day, 31);
      expect(matrix.first.first.reviewCount, 0);

      // The second day should be 2024-01-01
      expect(matrix.first[1].date.year, 2024);
      expect(matrix.first[1].date.month, 1);
      expect(matrix.first[1].date.day, 1);
      expect(matrix.first[1].reviewCount, 5);

      // Verify February 29th exists
      bool hasFeb29 = false;
      for (var week in matrix) {
        for (var day in week) {
          if (day.date.year == 2024 &&
              day.date.month == 2 &&
              day.date.day == 29) {
            hasFeb29 = true;
          }
        }
      }
      expect(hasFeb29, true);
    });
  });
}
