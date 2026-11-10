class DailyActivityRecord {
  final DateTime date;
  final int reviewCount;
  final double averageAccuracy;

  DailyActivityRecord({
    required this.date,
    required this.reviewCount,
    required this.averageAccuracy,
  });
}

class SrsHeatCalendarService {
  int calculateHeatLevel(int reviewCount) {
    if (reviewCount <= 0) return 0;
    if (reviewCount <= 10) return 1;
    if (reviewCount <= 25) return 2;
    if (reviewCount <= 50) return 3;
    return 4;
  }

  int calculateStreak(List<DailyActivityRecord> records, DateTime referenceDate) {
    if (records.isEmpty) return 0;

    // Normalize reference date to start of day
    final refDate = DateTime(referenceDate.year, referenceDate.month, referenceDate.day);
    
    // Sort records descending by date
    final sortedRecords = records.toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    // Filter to only consider dates <= refDate and count > 0
    final validRecords = sortedRecords
        .where((r) => !r.date.isAfter(refDate) && r.reviewCount > 0)
        .toList();

    if (validRecords.isEmpty) return 0;

    int streak = 0;
    DateTime expectedDate = refDate;
    
    DateTime mostRecentActiveDate = DateTime(
      validRecords.first.date.year,
      validRecords.first.date.month,
      validRecords.first.date.day,
    );
    
    final differenceToRef = refDate.difference(mostRecentActiveDate).inDays;
    
    if (differenceToRef > 1) {
      // Streak broken (last activity was > 1 day ago)
      return 0;
    }

    // Set expected date to the most recent active date to start counting backwards
    expectedDate = mostRecentActiveDate;

    // We process day by day, we don't care about time
    DateTime? lastProcessedDate;

    for (var record in validRecords) {
      final recordDate = DateTime(record.date.year, record.date.month, record.date.day);
      
      // Skip if we already processed this date (in case of multiple records per day)
      if (lastProcessedDate == recordDate) {
        continue;
      }
      
      if (recordDate == expectedDate) {
        streak++;
        expectedDate = expectedDate.subtract(const Duration(days: 1));
        lastProcessedDate = recordDate;
      } else {
        break; // Streak broken
      }
    }

    return streak;
  }

  /// Generates a yearly matrix (List of 52 or 53 weeks, each a List of 7 DailyActivityRecords).
  /// Empty days are represented by records with reviewCount = 0.
  List<List<DailyActivityRecord>> generateYearlyMatrix(List<DailyActivityRecord> records, int year) {
    // Map dates to records for O(1) lookup
    final Map<DateTime, DailyActivityRecord> recordMap = {};
    for (var record in records) {
      final date = DateTime(record.date.year, record.date.month, record.date.day);
      recordMap[date] = record;
    }

    List<List<DailyActivityRecord>> weeks = [];
    List<DailyActivityRecord> currentWeek = [];

    DateTime currentDate = DateTime(year, 1, 1);
    
    // Add padding for the first week to align with Sunday start
    // In Dart DateTime, 1 is Monday, 7 is Sunday.
    int startDayOfWeek = currentDate.weekday;
    int padDays = startDayOfWeek == 7 ? 0 : startDayOfWeek; 
    
    for (int i = 0; i < padDays; i++) {
        currentWeek.add(DailyActivityRecord(
            date: currentDate.subtract(Duration(days: padDays - i)),
            reviewCount: 0,
            averageAccuracy: 0.0,
        ));
    }

    while (currentDate.year == year) {
      final record = recordMap[currentDate] ?? 
          DailyActivityRecord(
            date: currentDate,
            reviewCount: 0,
            averageAccuracy: 0.0,
          );

      currentWeek.add(record);

      if (currentWeek.length == 7) {
        weeks.add(currentWeek);
        currentWeek = [];
      }

      currentDate = currentDate.add(const Duration(days: 1));
    }

    // Add remaining days of the year, pad to end of week
    if (currentWeek.isNotEmpty) {
      while (currentWeek.length < 7) {
        currentWeek.add(DailyActivityRecord(
            date: currentDate,
            reviewCount: 0,
            averageAccuracy: 0.0,
        ));
        currentDate = currentDate.add(const Duration(days: 1));
      }
      weeks.add(currentWeek);
    }

    return weeks;
  }
}
