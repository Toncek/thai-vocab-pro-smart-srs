import 'dart:io';

void main() {
  final homeFile = File('lib/ui/screens/home_screen.dart');
  String homeText = homeFile.readAsStringSync();
  if (!homeText.contains('language_provider.dart')) {
    homeText = homeText.replaceFirst(
      "import 'package:thajcina/ui/view_models/home_view_model.dart';",
      "import 'package:thajcina/ui/view_models/home_view_model.dart';\nimport 'package:thajcina/services/language_provider.dart';\nimport 'package:thajcina/utils/language_helper.dart';"
    );
    homeText = homeText.replaceFirst(
      "final streakAsync = ref.watch(streakProvider);",
      "final streakAsync = ref.watch(streakProvider);\n    final lang = ref.watch(languageNotifierProvider);"
    );
    homeText = homeText.replaceFirst(
      "_QuickActionChip(\n                                    title: 'Nové',",
      "_QuickActionChip(\n                                    title: AppTexts.newCards(lang),"
    );
    homeText = homeText.replaceFirst(
      "_QuickActionChip(\n                                    title: 'Opakovanie',",
      "_QuickActionChip(\n                                    title: AppTexts.dueCards(lang),"
    );
    homeText = homeText.replaceFirst(
      "_QuickActionChip(\n                                    title: 'Na opakovanie',",
      "_QuickActionChip(\n                                    title: AppTexts.dueCards(lang),"
    );
    homeText = homeText.replaceFirst(
      "_MiniStat(\n                                        label: 'Nové',",
      "_MiniStat(\n                                        label: AppTexts.newCards(lang),"
    );
    homeText = homeText.replaceFirst(
      "_MiniStat(\n                                        label: 'Dnes',",
      "_MiniStat(\n                                        label: AppTexts.dueCards(lang),"
    );
    homeText = homeText.replaceFirst(
      "_MiniStat(\n                                        label: 'Naučené',",
      "_MiniStat(\n                                        label: AppTexts.learnedCards(lang),"
    );
    homeText = homeText.replaceFirst(
      "_MiniStat(\n                                        label: 'Na opakovanie',",
      "_MiniStat(\n                                        label: AppTexts.dueCards(lang),"
    );
    homeText = homeText.replaceFirst(
      "Future<void> _openNewWords(BuildContext context, WidgetRef ref) async {",
      "Future<void> _openNewWords(BuildContext context, WidgetRef ref) async {\n    final lang = ref.read(languageNotifierProvider);"
    );
    homeText = homeText.replaceFirst(
      "chapterName: 'Nové slovíčka'",
      "chapterName: AppTexts.newWords(lang)"
    );
    homeText = homeText.replaceFirst(
      "Future<void> _openDueWords(BuildContext context, WidgetRef ref) async {",
      "Future<void> _openDueWords(BuildContext context, WidgetRef ref) async {\n    final lang = ref.read(languageNotifierProvider);"
    );
    homeText = homeText.replaceFirst(
      "chapterName: 'Na opakovanie'",
      "chapterName: AppTexts.dueCards(lang)"
    );
    homeText = homeText.replaceFirst(
      "Future<void> _startFilteredStudy(BuildContext context, WidgetRef ref,\n      List<int> chapterIds, FilterType filter) async {",
      "Future<void> _startFilteredStudy(BuildContext context, WidgetRef ref,\n      List<int> chapterIds, FilterType filter) async {\n    final lang = ref.read(languageNotifierProvider);"
    );
    homeText = homeText.replaceFirst(
      "chapterName: filter == FilterType.newCards\n                ? 'Nové slovíčka'\n                : 'Na opakovanie'",
      "chapterName: filter == FilterType.newCards\n                ? AppTexts.newWords(lang)\n                : AppTexts.dueCards(lang)"
    );
    homeFile.writeAsStringSync(homeText);
  }
}
