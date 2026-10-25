class ScriptConsonant {
  final String char;
  final String name;
  final String meaning;
  final String consonantClass;
  final String initial;
  final String finalSound;
  final String hint;
  final String explanation;
  final int freq;

  ScriptConsonant({
    required this.char,
    required this.name,
    required this.meaning,
    required this.consonantClass,
    required this.initial,
    required this.finalSound,
    required this.hint,
    required this.explanation,
    required this.freq,
  });

  factory ScriptConsonant.fromJson(Map<String, dynamic> json) {
    return ScriptConsonant(
      char: json['char'] as String? ?? '',
      name: json['name'] as String? ?? '',
      meaning: json['meaning'] as String? ?? '',
      consonantClass: json['class'] as String? ?? '',
      initial: json['initial'] as String? ?? '',
      finalSound: json['final'] as String? ?? '',
      hint: json['hint'] as String? ?? '',
      explanation: json['explanation'] as String? ?? '',
      freq: (json['freq'] as num?)?.toInt() ?? 0,
    );
  }
}

class ScriptVowel {
  final String char;
  final String name;
  final String type;
  final String transcription;
  final String explanation;
  final int freq;

  ScriptVowel({
    required this.char,
    required this.name,
    required this.type,
    required this.transcription,
    required this.explanation,
    required this.freq,
  });

  factory ScriptVowel.fromJson(Map<String, dynamic> json) {
    return ScriptVowel(
      char: json['char'] as String? ?? '',
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? '',
      transcription: json['transcription'] as String? ?? '',
      explanation: json['explanation'] as String? ?? '',
      freq: (json['freq'] as num?)?.toInt() ?? 0,
    );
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
      consonants: (json['consonants'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      vowels: (json['vowels'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      rules: rulesList.map((e) => ScriptRule.fromJson(e as Map<String, dynamic>)).toList(),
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
      consonants: consList.map((e) => ScriptConsonant.fromJson(e as Map<String, dynamic>)).toList(),
      vowels: vowList.map((e) => ScriptVowel.fromJson(e as Map<String, dynamic>)).toList(),
      scriptModules: modList.map((e) => ScriptModule.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }
}
