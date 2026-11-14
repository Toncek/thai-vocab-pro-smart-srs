import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/app_settings_service.dart';

/// Progressive phonetic weaning levels based on demonstrated script mastery.
enum PhoneticSupportLevel {
  /// Full transcription shown (beginner or unmastered script elements).
  full,

  /// Reduced support (e.g., tone mark or initial cue only).
  reduced,

  /// Pure Thai script with phonetics hidden (learner has mastered all constituent characters).
  thaiOnly,
}

final scriptMasteryServiceProvider = Provider<ScriptMasteryService>((ref) {
  final repo = ref.watch(vocabRepositoryProvider);
  final settings = ref.watch(appSettingsStateProvider).value;
  return ScriptMasteryService(
    repo: repo,
    showPhoneticsOverride: settings?.showPhoneticsInGames ?? true,
    writingGamesEnabled: settings?.writingGamesEnabled ?? true,
  );
});

class ScriptMasteryService {
  final VocabRepository repo;
  final bool showPhoneticsOverride;
  final bool writingGamesEnabled;

  ScriptMasteryService({
    required this.repo,
    this.showPhoneticsOverride = true,
    this.writingGamesEnabled = true,
  });

  /// Evaluates phonetic support level for a word asynchronously from database.
  Future<PhoneticSupportLevel> getSupportLevelForWord(Word word) async {
    return getSupportLevelForText(word.th);
  }

  /// Evaluates phonetic support level for any Thai text string.
  Future<PhoneticSupportLevel> getSupportLevelForText(String text) async {
    if (showPhoneticsOverride) {
      return PhoneticSupportLevel.full;
    }

    final progressMap = await repo.getAllScriptProgress();
    return computeSupportLevel(
      thaiText: text,
      progressMap: progressMap,
      showPhoneticsOverride: showPhoneticsOverride,
    );
  }

  /// Synchronous computation given a preloaded script progress map.
  PhoneticSupportLevel computeSupportLevel({
    required String thaiText,
    required Map<String, ScriptProgressData> progressMap,
    bool showPhoneticsOverride = false,
  }) {
    // Hard user preference override
    if (showPhoneticsOverride) {
      return PhoneticSupportLevel.full;
    }

    final chars = extractThaiScriptChars(thaiText);
    if (chars.isEmpty) {
      return PhoneticSupportLevel.full;
    }

    int masteredCount = 0;
    for (final char in chars) {
      final prog = progressMap[char];
      if (isCharacterMastered(prog, requireWriting: writingGamesEnabled)) {
        masteredCount++;
      }
    }

    final ratio = masteredCount / chars.length;
    if (ratio >= 0.99) {
      return PhoneticSupportLevel.thaiOnly;
    } else if (ratio >= 0.5) {
      return PhoneticSupportLevel.reduced;
    } else {
      return PhoneticSupportLevel.full;
    }
  }

  /// Returns true if the learner has demonstrated both reading and writing mastery.
  static bool isCharacterMastered(
    ScriptProgressData? prog, {
    bool requireWriting = true,
  }) {
    if (prog == null) return false;
    final readingMastered =
        prog.readingRepetitions >= 2 || prog.readingInterval >= 3;
    if (!requireWriting) {
      return readingMastered;
    }
    final writingMastered =
        prog.writingRepetitions >= 1 || prog.writingInterval >= 1;
    return readingMastered && writingMastered;
  }

  /// Extracts distinct Thai consonants and vowels, ignoring spaces and tone markers.
  static Set<String> extractThaiScriptChars(String text) {
    final result = <String>{};
    for (final rune in text.runes) {
      // Thai consonants: U+0E01 - U+0E2E
      // Thai vowels: U+0E30 - U+0E3A, U+0E40 - U+0E47
      if ((rune >= 0x0E01 && rune <= 0x0E2E) ||
          (rune >= 0x0E30 && rune <= 0x0E3A) ||
          (rune >= 0x0E40 && rune <= 0x0E47)) {
        result.add(String.fromCharCode(rune));
      }
    }
    return result;
  }
}
