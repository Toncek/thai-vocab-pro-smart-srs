import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/services/streak_service.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';

class StudyWorkload {
  final int dueCount;
  final int newCount;
  final int studiedToday;
  final int streakDays;
  final int dailyGoal;

  StudyWorkload({
    required this.dueCount,
    required this.newCount,
    required this.studiedToday,
    required this.streakDays,
    this.dailyGoal = 20,
  });

  bool get dailyGoalMet => studiedToday >= dailyGoal;
}

final studyWorkloadProvider = FutureProvider<StudyWorkload>((ref) async {
  // Watch homeChaptersProvider to rebuild when database changes
  final chapters = await ref.watch(homeChaptersProvider.future);

  final streakService = StreakService();

  int dueCount = 0;
  int newCount = 0;

  for (final chapter in chapters) {
    dueCount += chapter.dueCount;
    newCount += chapter.newCount;
  }

  final streak = await streakService.getStreak();
  final studiedToday = await streakService.getCardsToday();

  return StudyWorkload(
    dueCount: dueCount,
    newCount: newCount,
    studiedToday: studiedToday,
    streakDays: streak,
    dailyGoal: StreakService.cardsForStreak,
  );
});
