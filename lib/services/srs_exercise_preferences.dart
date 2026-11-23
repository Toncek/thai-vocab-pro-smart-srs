import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Exercise modes available in SRS study and practice sessions.
enum SrsExerciseType {
  anki,
  matchPairs,
  tracing,
  lego,
  dialogue,
  listening,
  sentenceBank,
}

extension SrsExerciseTypeExtension on SrsExerciseType {
  static String _select(
    String lang, {
    required String sk,
    required String cz,
    required String en,
    required String th,
  }) {
    switch (lang) {
      case 'th':
        return th;
      case 'cs':
      case 'cz':
      case 'czph':
        return cz;
      case 'en':
      case 'enph':
        return en;
      case 'sk':
      case 'skph':
      default:
        return sk;
    }
  }

  String label(String lang) {
    switch (this) {
      case SrsExerciseType.anki:
        return _select(
          lang,
          sk: 'Kartičky (Anki)',
          cz: 'Kartičky (Anki)',
          en: 'Flashcards (Anki)',
          th: 'แฟลชการ์ด (Anki)',
        );
      case SrsExerciseType.matchPairs:
        return _select(
          lang,
          sk: 'Spájanie dvojíc',
          cz: 'Spojování dvojic',
          en: 'Match Pairs',
          th: 'จับคู่คำ',
        );
      case SrsExerciseType.tracing:
        return _select(
          lang,
          sk: 'Písanie znakov',
          cz: 'Psaní znaků',
          en: 'Character Tracing',
          th: 'ฝึกเขียนตัวอักษร',
        );
      case SrsExerciseType.lego:
        return _select(
          lang,
          sk: 'Stavba slabík (Lego)',
          cz: 'Stavba slabik (Lego)',
          en: 'Syllable Builder (Lego)',
          th: 'ต่อพยางค์ (Lego)',
        );
      case SrsExerciseType.dialogue:
        return _select(
          lang,
          sk: 'Výber významu',
          cz: 'Výběr významu',
          en: 'Meaning Quiz',
          th: 'เลือกความหมาย',
        );
      case SrsExerciseType.listening:
        return _select(
          lang,
          sk: 'Posluch',
          cz: 'Poslech',
          en: 'Listening',
          th: 'การฟัง',
        );
      case SrsExerciseType.sentenceBank:
        return _select(
          lang,
          sk: 'Skladanie slov',
          cz: 'Skládání slov',
          en: 'Word Bank',
          th: 'เรียงคำ',
        );
    }
  }

  String description(String lang) {
    switch (this) {
      case SrsExerciseType.anki:
        return _select(
          lang,
          sk: 'Klasické otočné kartičky s hodnotením',
          cz: 'Klasické otočné kartičky s hodnocením',
          en: 'Classic flip flashcards with self-rating',
          th: 'บัตรคำพลิกดูพร้อมประเมินตนเอง',
        );
      case SrsExerciseType.matchPairs:
        return _select(
          lang,
          sk: 'Priraď thajské slová k prekladom',
          cz: 'Přiřaď thajská slova k překladům',
          en: 'Pair Thai words with translations',
          th: 'จับคู่คำภาษาไทยกับคำแปล',
        );
      case SrsExerciseType.tracing:
        return _select(
          lang,
          sk: 'Precvič si ťah a písanie thajských znakov',
          cz: 'Procvič si tahy a psaní thajských znaků',
          en: 'Practice strokes and writing Thai script',
          th: 'ฝึกเขียนและลากเส้นตัวอักษรไทย',
        );
      case SrsExerciseType.lego:
        return _select(
          lang,
          sk: 'Poskladaj slabiku zo spoluhlások a samohlások',
          cz: 'Poskládej slabiku ze souhlásek a samohlásek',
          en: 'Assemble syllables from consonants and vowels',
          th: 'ประกอบพยางค์จากพยัญชนะและสระ',
        );
      case SrsExerciseType.dialogue:
        return _select(
          lang,
          sk: 'Vyber správny preklad zo 4 možností',
          cz: 'Vyber správný překlad ze 4 možností',
          en: 'Choose the correct translation from 4 options',
          th: 'เลือกคำแปลที่ถูกต้องจาก 4 ตัวเลือก',
        );
      case SrsExerciseType.listening:
        return _select(
          lang,
          sk: 'Vypočuj si výslovnosť a vyber význam',
          cz: 'Poslechni si výslovnost a vyber význam',
          en: 'Listen to pronunciation and pick meaning',
          th: 'ฟังเสียงอ่านแล้วเลือกความหมาย',
        );
      case SrsExerciseType.sentenceBank:
        return _select(
          lang,
          sk: 'Poskladaj thajské slovo alebo vetu z častí',
          cz: 'Poskládej thajské slovo nebo větu z částí',
          en: 'Build the Thai word or sentence from tiles',
          th: 'เรียงคำหรือประโยคภาษาไทยจากชิ้นส่วน',
        );
    }
  }

  IconData get icon {
    switch (this) {
      case SrsExerciseType.anki:
        return Icons.style_rounded;
      case SrsExerciseType.matchPairs:
        return Icons.grid_view_rounded;
      case SrsExerciseType.tracing:
        return Icons.draw_rounded;
      case SrsExerciseType.lego:
        return Icons.extension_rounded;
      case SrsExerciseType.dialogue:
        return Icons.forum_rounded;
      case SrsExerciseType.listening:
        return Icons.hearing_rounded;
      case SrsExerciseType.sentenceBank:
        return Icons.sort_rounded;
    }
  }
}

/// Persists enabled SRS exercise types in SharedPreferences.
class SrsExercisePreferencesService {
  static const String _key = 'srs_enabled_exercises';

  /// Returns enabled SRS exercise types, defaulting to all types when unset.
  Future<Set<SrsExerciseType>> getEnabledExercises() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_key);
    if (stored == null) {
      return SrsExerciseType.values.toSet();
    }
    return stored
        .map((name) =>
            SrsExerciseType.values.where((e) => e.name == name).firstOrNull)
        .whereType<SrsExerciseType>()
        .toSet();
  }

  /// Saves the enabled SRS exercise types.
  Future<void> saveEnabledExercises(Set<SrsExerciseType> types) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      types.map((e) => e.name).toList(),
    );
  }
}

/// Reactive notifier for enabled SRS exercises, backed by SharedPreferences.
class SrsExercisePreferencesNotifier extends Notifier<Set<SrsExerciseType>> {
  @override
  Set<SrsExerciseType> build() {
    Future.microtask(() => load());
    return SrsExerciseType.values.toSet();
  }

  /// Loads persisted enabled exercise types.
  Future<void> load() async {
    final service = ref.read(srsExercisePreferencesServiceProvider);
    final loaded = await service.getEnabledExercises();
    if (!ref.mounted) return;
    state = loaded;
  }

  /// Replaces and persists the enabled exercise types.
  Future<void> setEnabled(Set<SrsExerciseType> types) async {
    state = Set<SrsExerciseType>.from(types);
    await ref
        .read(srsExercisePreferencesServiceProvider)
        .saveEnabledExercises(state);
  }

  /// Toggles an exercise type and persists the updated set.
  Future<void> toggle(SrsExerciseType type) async {
    final next = Set<SrsExerciseType>.from(state);
    if (!next.remove(type)) {
      next.add(type);
    }
    await setEnabled(next);
  }

  /// Selects all exercise types and persists.
  Future<void> selectAll() => setEnabled(SrsExerciseType.values.toSet());

  /// Deselects all exercise types and persists.
  Future<void> deselectAll() => setEnabled({});
}

/// Provides the [SrsExercisePreferencesService] singleton.
final srsExercisePreferencesServiceProvider =
    Provider<SrsExercisePreferencesService>((ref) {
  return SrsExercisePreferencesService();
});

/// Provides reactive enabled SRS exercise types.
final srsExercisePreferencesProvider =
    NotifierProvider<SrsExercisePreferencesNotifier, Set<SrsExerciseType>>(
        SrsExercisePreferencesNotifier.new);
