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
      return decoded
          .map((e) => SyllableBreakdown.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }
}
