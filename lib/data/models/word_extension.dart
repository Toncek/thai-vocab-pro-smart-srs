import 'dart:convert';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/syllable_breakdown.dart';

extension WordExtension on Word {
  List<SyllableBreakdown> get parsedSyllables {
    if (syllablesJson == null || syllablesJson!.isEmpty) {
      return [];
    }
    try {
      final decoded = jsonDecode(syllablesJson!) as List<dynamic>;
      final puaRegex = RegExp(r'[\uF700-\uF71F]');
      final original = decoded.map((e) {
        final item = SyllableBreakdown.fromJson(e as Map<String, dynamic>);
        final strippedRaw = item.rawSyllable.replaceAll(puaRegex, '');
        if (strippedRaw == item.rawSyllable) {
          return item;
        }
        return SyllableBreakdown(
          rawSyllable: strippedRaw,
          initialConsonant: item.initialConsonant,
          vowelPattern: item.vowelPattern,
          finalConsonant: item.finalConsonant,
          toneMark: item.toneMark,
          transcribedSyllable: item.transcribedSyllable,
        );
      }).toList();

      if (original.isEmpty) return [];

      final dependentMarkRegex = RegExp(r'[\u0E30-\u0E3A\u0E47-\u0E4E]');
      final thaiCharRegex = RegExp(r'[\u0E01-\u0E4E]');
      final normalized = <SyllableBreakdown>[];

      for (final cur in original) {
        if (cur.initialConsonantChar.isEmpty &&
            dependentMarkRegex.hasMatch(cur.rawSyllable) &&
            normalized.isNotEmpty) {
          final prev = normalized.removeLast();
          final String mergedVowel;
          if (!prev.isImplicitVowel &&
              prev.vowelPatternChar.isNotEmpty &&
              cur.vowelPatternChar.isNotEmpty &&
              !prev.vowelPatternChar.contains(cur.vowelPatternChar)) {
            mergedVowel = '${prev.vowelPatternChar}${cur.vowelPatternChar}';
          } else {
            mergedVowel = cur.vowelPattern.isNotEmpty
                ? cur.vowelPattern
                : prev.vowelPattern;
          }
          normalized.add(
            SyllableBreakdown(
              rawSyllable: prev.rawSyllable + cur.rawSyllable,
              initialConsonant: prev.initialConsonant,
              vowelPattern: mergedVowel,
              finalConsonant: prev.finalConsonant.isNotEmpty
                  ? prev.finalConsonant
                  : cur.finalConsonant,
              toneMark: cur.toneMark.isNotEmpty
                  ? cur.toneMark
                  : prev.toneMark,
              transcribedSyllable: prev.transcribedSyllable.isNotEmpty
                  ? prev.transcribedSyllable
                  : cur.transcribedSyllable,
            ),
          );
          continue;
        }

        if (cur.initialConsonantChar.isEmpty &&
            !thaiCharRegex.hasMatch(cur.vowelPatternChar)) {
          // Drop non-Thai punctuation/number/symbol tokens
          continue;
        }

        normalized.add(cur);
      }

      if (normalized.isEmpty) {
        return original;
      }
      return normalized;
    } catch (e) {
      return [];
    }
  }
}
