class ChapterStats {
  const ChapterStats({
    required this.total,
    required this.newWords,
    required this.learned,
    required this.due,
    required this.hidden,
  });

  final int total;
  final int newWords;
  final int learned;
  final int due;
  final int hidden;
}