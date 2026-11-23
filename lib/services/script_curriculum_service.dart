import 'package:thajcina/data/models/script_element.dart';

class ScriptCurriculumService {
  final List<Map<String, String>> consonants = [
    {
      'char': 'ก',
      'name': 'ก ไก่ (kó kaj)',
      'class': 'stredná',
      'initialSound': 'k',
      'finalSound': '-k',
      'tip': 'Tvrdé "k" ako v slove kapor.'
    },
    {
      'char': 'ข',
      'name': 'ข ไข่ (khó khaj)',
      'class': 'vysoká',
      'initialSound': 'kh',
      'finalSound': '-k',
      'tip': 'S prídychom "kh".'
    },
    {
      'char': 'ฃ',
      'name': 'ฃ ขวด (khó khuat)',
      'class': 'vysoká',
      'initialSound': 'kh',
      'finalSound': '-k',
      'tip': 'Zastarané, nepoužíva sa.'
    },
    {
      'char': 'ค',
      'name': 'ค ควาย (khó khwaj)',
      'class': 'nízka',
      'initialSound': 'kh',
      'finalSound': '-k',
      'tip': 'S prídychom "kh".'
    },
    {
      'char': 'ฅ',
      'name': 'ฅ คน (khó khon)',
      'class': 'nízka',
      'initialSound': 'kh',
      'finalSound': '-k',
      'tip': 'Zastarané, nepoužíva sa.'
    },
    {
      'char': 'ฆ',
      'name': 'ฆ ระฆัง (khó ra-khang)',
      'class': 'nízka',
      'initialSound': 'kh',
      'finalSound': '-k',
      'tip': 'S prídychom "kh".'
    },
    {
      'char': 'ง',
      'name': 'ง งู (ngó ngu)',
      'class': 'nízka',
      'initialSound': 'ng',
      'finalSound': '-ng',
      'tip': 'Ako "ng" v slove banka.'
    },
    {
      'char': 'จ',
      'name': 'จ จาน (čó čán)',
      'class': 'stredná',
      'initialSound': 'č',
      'finalSound': '-t',
      'tip': 'Ostré "č".'
    },
    {
      'char': 'ฉ',
      'name': 'ฉ ฉิ่ง (čhó čhing)',
      'class': 'vysoká',
      'initialSound': 'čh',
      'finalSound': '-',
      'tip': 'S prídychom "čh".'
    },
    {
      'char': 'ช',
      'name': 'ช ช้าง (čhó čháng)',
      'class': 'nízka',
      'initialSound': 'čh',
      'finalSound': '-t',
      'tip': 'S prídychom "čh".'
    },
    {
      'char': 'ซ',
      'name': 'ซ โซ่ (só só)',
      'class': 'nízka',
      'initialSound': 's',
      'finalSound': '-t',
      'tip': 'Znie ako naše "s".'
    },
    {
      'char': 'ฌ',
      'name': 'ฌ เฌอ (čhó čhə)',
      'class': 'nízka',
      'initialSound': 'čh',
      'finalSound': '-',
      'tip': 'Zriedkavé "čh".'
    },
    {
      'char': 'ญ',
      'name': 'ญ หญิง (jó jing)',
      'class': 'nízka',
      'initialSound': 'j',
      'finalSound': '-n',
      'tip': 'Mäkké "j".'
    },
    {
      'char': 'ฎ',
      'name': 'ฎ ชฎา (dó čha-dá)',
      'class': 'stredná',
      'initialSound': 'd',
      'finalSound': '-t',
      'tip': 'Znie ako naše "d".'
    },
    {
      'char': 'ฏ',
      'name': 'ฏ ปฏัก (tó pa-tak)',
      'class': 'stredná',
      'initialSound': 't',
      'finalSound': '-t',
      'tip': 'Ostré "t".'
    },
    {
      'char': 'ฐ',
      'name': 'ฐ ฐาน (thó thán)',
      'class': 'vysoká',
      'initialSound': 'th',
      'finalSound': '-t',
      'tip': 'S prídychom "th".'
    },
    {
      'char': 'ฑ',
      'name': 'ฑ มณโฑ (thó mon-thó)',
      'class': 'nízka',
      'initialSound': 'th/d',
      'finalSound': '-t',
      'tip': 'Môže znieť ako "th" alebo "d".'
    },
    {
      'char': 'ฒ',
      'name': 'ฒ ผู้เฒ่า (thó phû-thaw)',
      'class': 'nízka',
      'initialSound': 'th',
      'finalSound': '-t',
      'tip': 'S prídychom "th".'
    },
    {
      'char': 'ณ',
      'name': 'ณ เณร (nó nén)',
      'class': 'nízka',
      'initialSound': 'n',
      'finalSound': '-n',
      'tip': 'Znie ako naše "n".'
    },
    {
      'char': 'ด',
      'name': 'ด เด็ก (dó dek)',
      'class': 'stredná',
      'initialSound': 'd',
      'finalSound': '-t',
      'tip': 'Znie ako naše "d".'
    },
    {
      'char': 'ต',
      'name': 'ต เต่า (tó taw)',
      'class': 'stredná',
      'initialSound': 't',
      'finalSound': '-t',
      'tip': 'Ostré "t".'
    },
    {
      'char': 'ถ',
      'name': 'ถ ถุง (thó thung)',
      'class': 'vysoká',
      'initialSound': 'th',
      'finalSound': '-t',
      'tip': 'S prídychom "th".'
    },
    {
      'char': 'ท',
      'name': 'ท ทหาร (thó tha-hán)',
      'class': 'nízka',
      'initialSound': 'th',
      'finalSound': '-t',
      'tip': 'S prídychom "th".'
    },
    {
      'char': 'ธ',
      'name': 'ธ ธง (thó thong)',
      'class': 'nízka',
      'initialSound': 'th',
      'finalSound': '-t',
      'tip': 'S prídychom "th".'
    },
    {
      'char': 'น',
      'name': 'น หนู (nó nǔ)',
      'class': 'nízka',
      'initialSound': 'n',
      'finalSound': '-n',
      'tip': 'Znie ako naše "n".'
    },
    {
      'char': 'บ',
      'name': 'บ ใบไม้ (bó baj-máj)',
      'class': 'stredná',
      'initialSound': 'b',
      'finalSound': '-p',
      'tip': 'Znie ako naše "b".'
    },
    {
      'char': 'ป',
      'name': 'ป ปลา (pó plá)',
      'class': 'stredná',
      'initialSound': 'p',
      'finalSound': '-p',
      'tip': 'Ostré "p".'
    },
    {
      'char': 'ผ',
      'name': 'ผ ผึ้ง (phó phueng)',
      'class': 'vysoká',
      'initialSound': 'ph',
      'finalSound': '-',
      'tip': 'S prídychom "ph".'
    },
    {
      'char': 'ฝ',
      'name': 'ฝ ฝา (fó fá)',
      'class': 'vysoká',
      'initialSound': 'f',
      'finalSound': '-',
      'tip': 'Znie ako naše "f".'
    },
    {
      'char': 'พ',
      'name': 'พ พาน (phó phán)',
      'class': 'nízka',
      'initialSound': 'ph',
      'finalSound': '-p',
      'tip': 'S prídychom "ph".'
    },
    {
      'char': 'ฟ',
      'name': 'ฟ ฟัน (fó fan)',
      'class': 'nízka',
      'initialSound': 'f',
      'finalSound': '-p',
      'tip': 'Znie ako naše "f".'
    },
    {
      'char': 'ภ',
      'name': 'ภ สำเภา (phó sǎm-phaw)',
      'class': 'nízka',
      'initialSound': 'ph',
      'finalSound': '-p',
      'tip': 'S prídychom "ph".'
    },
    {
      'char': 'ม',
      'name': 'ม ม้า (mó má)',
      'class': 'nízka',
      'initialSound': 'm',
      'finalSound': '-m',
      'tip': 'Znie ako naše "m".'
    },
    {
      'char': 'ย',
      'name': 'ย ยักษ์ (jó jak)',
      'class': 'nízka',
      'initialSound': 'j',
      'finalSound': '-j',
      'tip': 'Znie ako naše "j".'
    },
    {
      'char': 'ร',
      'name': 'ร เรือ (ró ruea)',
      'class': 'nízka',
      'initialSound': 'r',
      'finalSound': '-n',
      'tip': 'Znie ako naše "r".'
    },
    {
      'char': 'ล',
      'name': 'ล ลิง (ló ling)',
      'class': 'nízka',
      'initialSound': 'l',
      'finalSound': '-n',
      'tip': 'Znie ako naše "l".'
    },
    {
      'char': 'ว',
      'name': 'ว แหวน (wó waen)',
      'class': 'nízka',
      'initialSound': 'w',
      'finalSound': '-w',
      'tip': 'Znie ako obojperné "w".'
    },
    {
      'char': 'ศ',
      'name': 'ศ ศาลา (só sǎ-lá)',
      'class': 'vysoká',
      'initialSound': 's',
      'finalSound': '-t',
      'tip': 'Znie ako naše "s".'
    },
    {
      'char': 'ษ',
      'name': 'ษ ฤๅษี (só rue-sǐ)',
      'class': 'vysoká',
      'initialSound': 's',
      'finalSound': '-t',
      'tip': 'Znie ako naše "s".'
    },
    {
      'char': 'ส',
      'name': 'ส เสือ (só sǔea)',
      'class': 'vysoká',
      'initialSound': 's',
      'finalSound': '-t',
      'tip': 'Znie ako naše "s".'
    },
    {
      'char': 'ห',
      'name': 'ห หีบ (hó hìp)',
      'class': 'vysoká',
      'initialSound': 'h',
      'finalSound': '-',
      'tip': 'Znie ako naše "h".'
    },
    {
      'char': 'ฬ',
      'name': 'ฬ จุฬา (ló ču-lá)',
      'class': 'nízka',
      'initialSound': 'l',
      'finalSound': '-n',
      'tip': 'Znie ako naše "l".'
    },
    {
      'char': 'อ',
      'name': 'อ อ่าง (ó áng)',
      'class': 'stredná',
      'initialSound': '?',
      'finalSound': '-',
      'tip': 'Nemá vlastný zvuk (nosia samohlásky).'
    },
    {
      'char': 'ฮ',
      'name': 'ฮ นกฮูก (hó nok-hûk)',
      'class': 'nízka',
      'initialSound': 'h',
      'finalSound': '-',
      'tip': 'Znie ako naše "h".'
    },
  ];

  final List<Map<String, String>> vowels = [
    {'char': 'ะ', 'phonetic': 'a', 'length': 'krátka', 'position': 'za'},
    {'char': 'า', 'phonetic': 'á', 'length': 'dlhá', 'position': 'za'},
    {'char': 'ิ', 'phonetic': 'i', 'length': 'krátka', 'position': 'nad'},
    {'char': 'ี', 'phonetic': 'í', 'length': 'dlhá', 'position': 'nad'},
    {
      'char': 'ึ',
      'phonetic': 'ue (krátke)',
      'length': 'krátka',
      'position': 'nad'
    },
    {'char': 'ื', 'phonetic': 'ue (dlhé)', 'length': 'dlhá', 'position': 'nad'},
    {'char': 'ุ', 'phonetic': 'u', 'length': 'krátka', 'position': 'pod'},
    {'char': 'ู', 'phonetic': 'ú', 'length': 'dlhá', 'position': 'pod'},
    {'char': 'เ-ะ', 'phonetic': 'e', 'length': 'krátka', 'position': 'okolo'},
    {'char': 'เ-', 'phonetic': 'é', 'length': 'dlhá', 'position': 'pred'},
    {
      'char': 'แ-ะ',
      'phonetic': 'ae (krátke)',
      'length': 'krátka',
      'position': 'okolo'
    },
    {
      'char': 'แ-',
      'phonetic': 'ae (dlhé)',
      'length': 'dlhá',
      'position': 'pred'
    },
    {'char': 'โ-ะ', 'phonetic': 'o', 'length': 'krátka', 'position': 'okolo'},
    {'char': 'โ-', 'phonetic': 'ó', 'length': 'dlhá', 'position': 'pred'},
    {
      'char': 'เ-าะ',
      'phonetic': 'o (otvorené)',
      'length': 'krátka',
      'position': 'okolo'
    },
    {
      'char': 'อ',
      'phonetic': 'ó (otvorené)',
      'length': 'dlhá',
      'position': 'za'
    },
    {'char': 'เ-อะ', 'phonetic': 'oe', 'length': 'krátka', 'position': 'okolo'},
    {
      'char': 'เ-อ',
      'phonetic': 'oe (dlhé)',
      'length': 'dlhá',
      'position': 'okolo'
    },
    {
      'char': 'เอียะ',
      'phonetic': 'ia (krátke)',
      'length': 'krátka',
      'position': 'okolo'
    },
    {
      'char': 'เอีย',
      'phonetic': 'ia (dlhé)',
      'length': 'dlhá',
      'position': 'okolo'
    },
    {
      'char': 'เอือะ',
      'phonetic': 'uea (krátke)',
      'length': 'krátka',
      'position': 'okolo'
    },
    {
      'char': 'เอือ',
      'phonetic': 'uea (dlhé)',
      'length': 'dlhá',
      'position': 'okolo'
    },
    {
      'char': 'อัวะ',
      'phonetic': 'ua (krátke)',
      'length': 'krátka',
      'position': 'okolo'
    },
    {
      'char': 'อัว',
      'phonetic': 'ua (dlhé)',
      'length': 'dlhá',
      'position': 'okolo'
    },
    {'char': 'ำ', 'phonetic': 'am', 'length': 'krátka', 'position': 'nad a za'},
    {'char': 'ใ-', 'phonetic': 'aj', 'length': 'krátka', 'position': 'pred'},
    {'char': 'ไ-', 'phonetic': 'aj', 'length': 'krátka', 'position': 'pred'},
    {'char': 'เ-า', 'phonetic': 'aw', 'length': 'krátka', 'position': 'okolo'},
    {
      'char': 'ฤ',
      'phonetic': 'rue',
      'length': 'krátka',
      'position': 'samostatne'
    },
    {
      'char': 'ฤๅ',
      'phonetic': 'rue (dlhé)',
      'length': 'dlhá',
      'position': 'samostatne'
    },
    {
      'char': 'ฦ',
      'phonetic': 'lue',
      'length': 'krátka',
      'position': 'samostatne'
    },
    {
      'char': 'ฦๅ',
      'phonetic': 'lue (dlhé)',
      'length': 'dlhá',
      'position': 'samostatne'
    },
  ];

  static const Map<String, int> consonantObecStages = {
    'ก': 1, 'จ': 1, 'ด': 1, 'ต': 1, 'บ': 1, 'ป': 1, 'อ': 1,
    'ง': 1, 'น': 1, 'ม': 1, 'ย': 1, 'ร': 1, 'ล': 1, 'ว': 1,
    'ข': 2, 'ค': 2, 'ช': 2, 'ซ': 2, 'ถ': 2, 'ท': 2,
    'พ': 2, 'ฟ': 2, 'ผ': 2, 'ฝ': 2, 'ภ': 2, 'ส': 2, 'ห': 2,
    'ฉ': 3, 'ธ': 3, 'ศ': 3, 'ษ': 3, 'ฮ': 3, 'ณ': 3, 'ญ': 3,
    'ฃ': 4, 'ฅ': 4, 'ฆ': 4, 'ฌ': 4, 'ฎ': 4, 'ฏ': 4,
    'ฐ': 4, 'ฑ': 4, 'ฒ': 4, 'ฬ': 4,
  };

  static const Map<String, int> vowelObecStages = {
    'ะ': 1, 'า': 1, 'ิ': 1, 'ี': 1, 'ุ': 1, 'ู': 1,
    'เ': 1, 'แ': 1, 'โ': 1, 'ไ': 1, 'ใ': 1, 'ำ': 1,
    '-ะ': 1, '-า': 1, '-ิ': 1, '-ี': 1, '-ุ': 1, '-ู': 1,
    'เ-': 1, 'แ-': 1, 'โ-': 1, 'ไ-': 1, 'ใ-': 1,
    'ั': 2, 'เะ': 2, 'แะ': 2, 'โะ': 2, 'เาะ': 2, 'อ': 2, 'ึ': 2, 'ื': 2, 'ว': 2,
    'เ-ะ': 2, 'แ-ะ': 2, 'โ-ะ': 2, 'เ-าะ': 2, '-อ': 2, '-ึ': 2, '-ือ': 2,
    'เา': 3, 'เียะ': 3, 'เีย': 3, 'เือะ': 3, 'เือ': 3, 'ือ': 3, 'ัวะ': 3, 'ัว': 3, 'เิ': 3,
    'เ-า': 3, 'เอียะ': 3, 'เอีย': 3, 'เอือะ': 3, 'เอือ': 3, 'อัวะ': 3, 'อัว': 3, 'เ-อะ': 3, 'เ-อ': 3,
    'ํ': 4, 'เอา': 4, 'ฤ': 4, 'ฤๅ': 4, 'ฦ': 4, 'ฦๅ': 4,
  };

  /// Canonical OBEC stage (1..4) for a chapter ID.
  static int stageForChapter(int chapterId) {
    if (chapterId <= 5) return 1; // Stage 1 (Core Mid-Class Anchors)
    if (chapterId <= 15) return 2; // Stage 2 (Acoustic Contrast & Look-Alike)
    if (chapterId <= 30) return 3; // Stage 3 (Spatial Synthesis & Jaek Look)
    return 4; // Stage 4 (Contextual Fluency & Exceptions)
  }

  /// Canonical OBEC stage (1..4) for a Thai consonant or vowel character.
  static int stageForElement(String char, {ScriptCurriculum? curriculum}) {
    if (curriculum != null) {
      for (final c in curriculum.consonants) {
        if (c.char == char) return c.obecStage;
      }
      for (final v in curriculum.vowels) {
        if (v.char == char) return v.obecStage;
      }
    }
    return consonantObecStages[char] ?? vowelObecStages[char] ?? 1;
  }

  int getUnlockedStageForChapter(int chapterId, Set<String> completedNodes) {
    return stageForChapter(chapterId);
  }

  bool isStageUnlocked(int elementStage, int unlockedStage) {
    return elementStage <= unlockedStage;
  }

  List<ScriptConsonant> getConfusableConsonants(
    String targetChar,
    List<ScriptConsonant> allConsonants,
  ) {
    final peers = getConfusablePairsForPractice([targetChar]).toSet();
    if (peers.isEmpty) return const [];
    return allConsonants.where((c) => peers.contains(c.char)).toList();
  }

  List<String> getConfusablePairsForPractice(List<String> targetChars) {
    final Map<String, String> lookAlike = {
      'บ': 'group1',
      'ป': 'group1',
      'ษ': 'group1',
      'ด': 'group2',
      'ค': 'group2',
      'ต': 'group2',
      'ข': 'group3',
      'ช': 'group3',
      'ซ': 'group3',
      'พ': 'group4',
      'ฟ': 'group4',
      'ผ': 'group4',
      'ฝ': 'group4',
      'ถ': 'group5',
      'ภ': 'group5',
      'ฤ': 'group5'
    };

    Set<String> result = {};
    for (final char in targetChars) {
      final group = lookAlike[char];
      if (group != null) {
        result.addAll(lookAlike.keys.where((k) => lookAlike[k] == group));
      }
    }
    return result.toList();
  }

  static bool _isEnglish(String lang) {
    final lower = lang.toLowerCase();
    return lower == 'en' || lower == 'enph';
  }

  /// Returns a localized vowel length label for fallback vowel maps.
  static String localizedVowelLength(String length, String lang) {
    if (_isEnglish(lang) || lang.toLowerCase() == 'th') {
      switch (length) {
        case 'krátka':
          return 'short';
        case 'dlhá':
          return 'long';
        default:
          return length;
      }
    }
    final lower = lang.toLowerCase();
    if (lower == 'cs' || lower == 'cz' || lower == 'czph') {
      switch (length) {
        case 'krátka':
          return 'krátká';
        case 'dlhá':
          return 'dlouhá';
        default:
          return length;
      }
    }
    return length;
  }

  /// Returns a localized vowel position label for fallback vowel maps.
  static String localizedVowelPosition(String position, String lang) {
    if (_isEnglish(lang) || lang.toLowerCase() == 'th') {
      switch (position) {
        case 'za':
          return 'after';
        case 'nad':
          return 'above';
        case 'pod':
          return 'below';
        case 'okolo':
          return 'around';
        case 'pred':
          return 'before';
        case 'nad a za':
          return 'above and after';
        case 'samostatne':
          return 'standalone';
        default:
          return position;
      }
    }
    final lower = lang.toLowerCase();
    if (lower == 'cs' || lower == 'cz' || lower == 'czph') {
      switch (position) {
        case 'pred':
          return 'před';
        case 'samostatne':
          return 'samostatně';
        default:
          return position;
      }
    }
    return position;
  }

  /// Returns a localized phonetic hint for fallback vowel entries.
  static String localizedVowelPhonetic(String phonetic, String lang) {
    if (!_isEnglish(lang) && lang.toLowerCase() != 'th') {
      return phonetic;
    }
    return phonetic
        .replaceAll('(krátke)', '(short)')
        .replaceAll('(dlhé)', '(long)')
        .replaceAll('(otvorené)', '(open)');
  }

  /// Returns a localized fallback explanation for a [vowels] catalog entry.
  static String localizedVowelFallbackExplanation(
    Map<String, String> vowel,
    String lang,
  ) {
    final rawLength = vowel['length'] ?? '';
    final rawPosition = vowel['position'] ?? '';
    final length = localizedVowelLength(rawLength, lang);
    final position = localizedVowelPosition(rawPosition, lang);

    if (_isEnglish(lang) || lang.toLowerCase() == 'th') {
      return '$length vowel, position: $position';
    }
    final lower = lang.toLowerCase();
    if (lower == 'cs' || lower == 'cz' || lower == 'czph') {
      return '$length samohláska, pozice: $position';
    }
    return '$length samohláska, pozícia: $position';
  }

  /// Returns a localized fallback tip combining phonetic and position details.
  static String localizedVowelFallbackTip(
    Map<String, String> vowel,
    String lang,
  ) {
    final phonetic = localizedVowelPhonetic(vowel['phonetic'] ?? '', lang);
    final explanation = localizedVowelFallbackExplanation(vowel, lang);
    if (phonetic.isEmpty) return explanation;
    return '$phonetic — $explanation';
  }

  static ScriptCurriculum getFallbackCurriculum({String lang = 'sk'}) {
    final service = ScriptCurriculumService();
    final consList = service.consonants.map((c) {
      final ch = c['char'] ?? '';
      return ScriptConsonant(
        char: ch,
        name: c['name'] ?? '',
        meaning: '',
        consonantClass: c['class'] ?? 'stredná',
        initial: c['initialSound'] ?? '',
        finalSound: c['finalSound'] ?? '',
        hint: c['tip'] ?? '',
        explanation: c['tip'] ?? '',
        freq: 100,
        obecStage: consonantObecStages[ch] ?? 1,
      );
    }).toList();

    final vowList = service.vowels.map((v) {
      final ch = v['char'] ?? '';
      return ScriptVowel(
        char: ch,
        name: v['char'] ?? '',
        type: localizedVowelLength(v['length'] ?? '', lang),
        transcription: localizedVowelPhonetic(v['phonetic'] ?? '', lang),
        explanation: localizedVowelFallbackExplanation(v, lang),
        freq: 100,
        obecStage: vowelObecStages[ch] ?? 1,
      );
    }).toList();

    return ScriptCurriculum(
      consonants: consList,
      vowels: vowList,
      scriptModules: [],
    );
  }
}
