import 'package:thai_vocab_pro/data/database/app_database.dart';

/// Chapter row plus how many cards are due for review in that chapter.
class ChapterWithStats {
  const ChapterWithStats({
    required this.chapter,
    required this.dueCount,
  });

  final Chapter chapter;
  final int dueCount;
}
