import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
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
  ref.watch(homeChaptersProvider);

  final vocabRepo = ref.watch(vocabRepositoryProvider);
  final streakService = StreakService();

  final dueWords = await vocabRepo.getAllDueWords();
  final newWords = await vocabRepo.getAllNewWords();

  final streak = await streakService.getStreak();
  final studiedToday = await streakService.getCardsToday();

  return StudyWorkload(
    dueCount: dueWords.length,
    newCount: newWords.length,
    studiedToday: studiedToday,
    streakDays: streak,
    dailyGoal: StreakService.cardsForStreak,
  );
});
