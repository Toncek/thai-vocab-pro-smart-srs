import 'package:thajcina/utils/language_helper.dart';

class ScriptConsonant {
  final String char;
  final String name;
  final String meaning;
  final String consonantClass;
  final String toneClass;
  final String initial;
  final String finalSound;
  final String hint;
  final String explanation;
  final int freq;
  final String anchorWordTh;
  final String anchorMeaningSk;
  final String anchorMeaningCs;
  final String anchorMeaningEn;
  final String anchorEmoji;
  final String lookAlikeGroup;
  final String traiyangMnemonicHint;
  final int obecStage;

  ScriptConsonant({
    required this.char,
    required this.name,
    required this.meaning,
    required this.consonantClass,
    this.toneClass = '',
    required this.initial,
    required this.finalSound,
    required this.hint,
    required this.explanation,
    required this.freq,
    this.anchorWordTh = '',
    this.anchorMeaningSk = '',
    this.anchorMeaningCs = '',
    this.anchorMeaningEn = '',
    this.anchorEmoji = '',
    this.lookAlikeGroup = '',
    this.traiyangMnemonicHint = '',
    this.obecStage = 1,
  });

  factory ScriptConsonant.fromJson(Map<String, dynamic> json) {
    return ScriptConsonant(
      char: json['char'] as String? ?? '',
      name: json['name'] as String? ?? '',
      meaning: json['meaning'] as String? ?? '',
      consonantClass: json['class'] as String? ?? '',
      toneClass: json['toneClass'] as String? ?? json['class'] as String? ?? '',
      initial: json['initial'] as String? ?? '',
      finalSound: json['final'] as String? ?? '',
      hint: json['hint'] as String? ?? '',
      explanation: json['explanation'] as String? ?? '',
      freq: (json['freq'] as num?)?.toInt() ?? 0,
      anchorWordTh: json['anchorWordTh'] as String? ?? '',
      anchorMeaningSk: json['anchorMeaningSk'] as String? ?? '',
      anchorMeaningCs: json['anchorMeaningCs'] as String? ?? '',
      anchorMeaningEn: json['anchorMeaningEn'] as String? ?? '',
      anchorEmoji: json['anchorEmoji'] as String? ?? '',
      lookAlikeGroup: json['lookAlikeGroup'] as String? ?? '',
      traiyangMnemonicHint: json['traiyangMnemonicHint'] as String? ?? '',
      obecStage: ((json['obecStage'] as num?)?.toInt() ?? 1).clamp(1, 4),
    );
  }

  /// Localized Gor Gai anchor meaning across Slovak, Czech, and English.
  String localizedAnchorMeaning(String lang) {
    final normalized = lang.toLowerCase();
    if (normalized == 'en' || normalized == 'enph') {
      if (anchorMeaningEn.isNotEmpty) return anchorMeaningEn;
    } else if (normalized == 'cs' ||
        normalized == 'cz' ||
        normalized == 'czph') {
      if (anchorMeaningCs.isNotEmpty) return anchorMeaningCs;
    } else if (anchorMeaningSk.isNotEmpty) {
      return anchorMeaningSk;
    }
    if (anchorMeaningCs.isNotEmpty) return anchorMeaningCs;
    if (anchorMeaningSk.isNotEmpty) return anchorMeaningSk;
    if (anchorMeaningEn.isNotEmpty) return anchorMeaningEn;
    return meaning;
  }

  String localizedClass(String lang) {
    final lower = consonantClass.toLowerCase();
    if (lower == 'mid' || lower == 'stredná' || lower == 'střední') {
      if (lang == 'en' || lang == 'enph' || lang == 'th') return 'mid';
      return lang == 'sk' ? 'stredná' : 'střední';
    }
    if (lower == 'high' || lower == 'vysoká') {
      if (lang == 'en' || lang == 'enph' || lang == 'th') return 'high';
      return lang == 'sk' ? 'vysoká' : 'vysoká';
    }
    if (lower == 'low' || lower == 'nízka' || lower == 'nízká') {
      if (lang == 'en' || lang == 'enph' || lang == 'th') return 'low';
      return lang == 'sk' ? 'nízka' : 'nízká';
    }
    return consonantClass;
  }

  String localizedExplanation(String lang) {
    if (explanation.isEmpty) return '';
    return AppTexts.localizeConsonantExplanation(explanation, lang);
  }

  String localizedMnemonicHint(String lang) =>
      AppTexts.traiyangMnemonicHint(traiyangMnemonicHint, lang);

  String localizedName(String lang) {
    if (!AppTexts.isEnglish(lang)) return name;
    const placeholder = '\u0000MEANING\u0000';
    var result = name;
    final canSubMeaning = meaning.isNotEmpty && anchorMeaningEn.isNotEmpty;
    if (canSubMeaning && result.contains(meaning)) {
      result = result.replaceAll(meaning, placeholder);
    }
    result = result.replaceAllMapped(
      RegExp(r'\(([^)]+)\)'),
      (m) {
        final inner = m.group(1)!;
        if (inner.contains(placeholder)) {
          final converted = inner
              .split(placeholder)
              .map((s) => AppTexts.toEnglishPhonetic(s))
              .join(anchorMeaningEn);
          return '($converted)';
        }
        return '(${AppTexts.toEnglishPhonetic(inner)})';
      },
    );
    if (canSubMeaning) {
      result = result.replaceAll(placeholder, anchorMeaningEn);
    }
    return result;
  }
}

class ScriptVowel {
  final String char;
  final String name;
  final String type;
  final String transcription;
  final String explanation;
  final int freq;
  final int obecStage;
  final String anchorWordTh;
  final String anchorMeaningSk;
  final String anchorMeaningCs;
  final String anchorMeaningEn;

  ScriptVowel({
    required this.char,
    required this.name,
    required this.type,
    required this.transcription,
    required this.explanation,
    required this.freq,
    this.obecStage = 1,
    this.anchorWordTh = '',
    this.anchorMeaningSk = '',
    this.anchorMeaningCs = '',
    this.anchorMeaningEn = '',
  });

  factory ScriptVowel.fromJson(Map<String, dynamic> json) {
    return ScriptVowel(
      char: json['char'] as String? ?? '',
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? '',
      transcription: json['transcription'] as String? ?? '',
      explanation: json['explanation'] as String? ?? '',
      freq: (json['freq'] as num?)?.toInt() ?? 0,
      obecStage: ((json['obecStage'] as num?)?.toInt() ?? 1).clamp(1, 4),
      anchorWordTh: json['anchorWordTh'] as String? ?? '',
      anchorMeaningSk: json['anchorMeaningSk'] as String? ?? '',
      anchorMeaningCs: json['anchorMeaningCs'] as String? ?? '',
      anchorMeaningEn: json['anchorMeaningEn'] as String? ?? '',
    );
  }

  /// Localized vowel anchor gloss across Slovak, Czech, and English.
  String localizedAnchorMeaning(String lang) {
    final normalized = lang.toLowerCase();
    if (normalized == 'en' || normalized == 'enph') {
      if (anchorMeaningEn.isNotEmpty) return anchorMeaningEn;
    } else if (normalized == 'cs' ||
        normalized == 'cz' ||
        normalized == 'czph') {
      if (anchorMeaningCs.isNotEmpty) return anchorMeaningCs;
    } else if (anchorMeaningSk.isNotEmpty) {
      return anchorMeaningSk;
    }
    if (anchorMeaningCs.isNotEmpty) return anchorMeaningCs;
    if (anchorMeaningSk.isNotEmpty) return anchorMeaningSk;
    if (anchorMeaningEn.isNotEmpty) return anchorMeaningEn;
    return transcription;
  }

  String localizedExplanation(String lang) {
    if (explanation.isEmpty) return '';
    return AppTexts.localizeVowelExplanation(explanation, lang);
  }
}

class ScriptRule {
  final String ruleName;
  final String ruleDescription;

  ScriptRule({
    required this.ruleName,
    required this.ruleDescription,
  });

  factory ScriptRule.fromJson(Map<String, dynamic> json) {
    return ScriptRule(
      ruleName: json['rule_name'] as String? ?? '',
      ruleDescription: json['rule_description'] as String? ?? '',
    );
  }
}

class ScriptModule {
  final int chapterId;
  final List<String> consonants;
  final List<String> vowels;
  final List<ScriptRule> rules;

  ScriptModule({
    required this.chapterId,
    required this.consonants,
    required this.vowels,
    required this.rules,
  });

  factory ScriptModule.fromJson(Map<String, dynamic> json) {
    final rulesList = json['rules'] as List<dynamic>? ?? [];
    return ScriptModule(
      chapterId: (json['chapter_id'] as num?)?.toInt() ?? 0,
      consonants: (json['consonants'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      vowels: (json['vowels'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      rules: rulesList
          .map((e) => ScriptRule.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ScriptCurriculum {
  final List<ScriptConsonant> consonants;
  final List<ScriptVowel> vowels;
  final List<ScriptModule> scriptModules;

  ScriptCurriculum({
    required this.consonants,
    required this.vowels,
    required this.scriptModules,
  });

  factory ScriptCurriculum.fromJson(Map<String, dynamic> json) {
    final consList = json['consonants'] as List<dynamic>? ?? [];
    final vowList = json['vowels'] as List<dynamic>? ?? [];
    final modList = json['script_modules'] as List<dynamic>? ?? [];

    return ScriptCurriculum(
      consonants: consList
          .map((e) => ScriptConsonant.fromJson(e as Map<String, dynamic>))
          .toList(),
      vowels: vowList
          .map((e) => ScriptVowel.fromJson(e as Map<String, dynamic>))
          .toList(),
      scriptModules: modList
          .map((e) => ScriptModule.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
