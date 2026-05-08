import 'package:thajcina/data/database/app_database.dart';

/// Chapter row plus counts used on the home screen.
class ChapterWithStats {
  const ChapterWithStats({
    required this.chapter,
    required this.dueCount,
    required this.newCount,
    required this.learningCount,
    required this.learnedCount,
    required this.totalCount,
  });

  final Chapter chapter;
  final int dueCount;
  final int newCount;
  final int learningCount;
  final int learnedCount;
  final int totalCount;
}
