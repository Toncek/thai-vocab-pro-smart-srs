class ThaiConsonant {
  final String char;
  final String name;
  final String consonantClass;
  final String initialSound;
  final String finalSound;
  final String tip;

  const ThaiConsonant({
    required this.char,
    required this.name,
    required this.consonantClass,
    required this.initialSound,
    required this.finalSound,
    required this.tip,
  });
}

class ThaiVowel {
  final String char;
  final String phonetic;
  final String length;
  final String position;

  const ThaiVowel({
    required this.char,
    required this.phonetic,
    required this.length,
    required this.position,
  });
}

class ScriptCurriculumService {
  static const List<ThaiConsonant> consonants = [
    ThaiConsonant(char: 'ก', name: 'ก ไก่ (kó kaj)', consonantClass: 'stredná', initialSound: 'k', finalSound: '-k', tip: 'Kura'),
    ThaiConsonant(char: 'ข', name: 'ข ไข่ (khó khaj)', consonantClass: 'vysoká', initialSound: 'kh', finalSound: '-k', tip: 'Vajce'),
    ThaiConsonant(char: 'ฃ', name: 'ฃ ขวด (khó khuat)', consonantClass: 'vysoká', initialSound: 'kh', finalSound: '-k', tip: 'Fľaša (zastarané)'),
    ThaiConsonant(char: 'ค', name: 'ค ควาย (khó khwaaj)', consonantClass: 'nízka', initialSound: 'kh', finalSound: '-k', tip: 'Byvol'),
    ThaiConsonant(char: 'ฅ', name: 'ฅ คน (khó khon)', consonantClass: 'nízka', initialSound: 'kh', finalSound: '-k', tip: 'Človek (zastarané)'),
    ThaiConsonant(char: 'ฆ', name: 'ฆ ระฆัง (khó rakhang)', consonantClass: 'nízka', initialSound: 'kh', finalSound: '-k', tip: 'Zvon'),
    ThaiConsonant(char: 'ง', name: 'ง งู (ngó nguu)', consonantClass: 'nízka', initialSound: 'ng', finalSound: '-ng', tip: 'Had'),
    ThaiConsonant(char: 'จ', name: 'จ จาน (jó jaan)', consonantClass: 'stredná', initialSound: 'j', finalSound: '-t', tip: 'Tanier'),
    ThaiConsonant(char: 'ฉ', name: 'ฉ ฉิ่ง (chó ching)', consonantClass: 'vysoká', initialSound: 'ch', finalSound: '-', tip: 'Činely'),
    ThaiConsonant(char: 'ช', name: 'ช ช้าง (chó chaang)', consonantClass: 'nízka', initialSound: 'ch', finalSound: '-t', tip: 'Slon'),
    ThaiConsonant(char: 'ซ', name: 'ซ โซ่ (só soo)', consonantClass: 'nízka', initialSound: 's', finalSound: '-t', tip: 'Reťaz'),
    ThaiConsonant(char: 'ฌ', name: 'ฌ เฌอ (chó choe)', consonantClass: 'nízka', initialSound: 'ch', finalSound: '-t', tip: 'Strom'),
    ThaiConsonant(char: 'ญ', name: 'ญ หญิง (yó ying)', consonantClass: 'nízka', initialSound: 'y', finalSound: '-n', tip: 'Žena'),
    ThaiConsonant(char: 'ฎ', name: 'ฎ ชฎา (dó chadaa)', consonantClass: 'stredná', initialSound: 'd', finalSound: '-t', tip: 'Čelenka'),
    ThaiConsonant(char: 'ฏ', name: 'ฏ ปฏัก (tó patak)', consonantClass: 'stredná', initialSound: 't', finalSound: '-t', tip: 'Oštep'),
    ThaiConsonant(char: 'ฐ', name: 'ฐ ฐาน (thó thaan)', consonantClass: 'vysoká', initialSound: 'th', finalSound: '-t', tip: 'Podstavec'),
    ThaiConsonant(char: 'ฑ', name: 'ฑ มณโฑ (thó monthoo)', consonantClass: 'nízka', initialSound: 'th/d', finalSound: '-t', tip: 'Monto (postava)'),
    ThaiConsonant(char: 'ฒ', name: 'ฒ ผู้เฒ่า (thó phuu thao)', consonantClass: 'nízka', initialSound: 'th', finalSound: '-t', tip: 'Starec'),
    ThaiConsonant(char: 'ณ', name: 'ณ เณร (nó neen)', consonantClass: 'nízka', initialSound: 'n', finalSound: '-n', tip: 'Mních'),
    ThaiConsonant(char: 'ด', name: 'ด เด็ก (dó dek)', consonantClass: 'stredná', initialSound: 'd', finalSound: '-t', tip: 'Dieťa'),
    ThaiConsonant(char: 'ต', name: 'ต เต่า (tó tao)', consonantClass: 'stredná', initialSound: 't', finalSound: '-t', tip: 'Korytnačka'),
    ThaiConsonant(char: 'ถ', name: 'ถ ถุง (thó thung)', consonantClass: 'vysoká', initialSound: 'th', finalSound: '-t', tip: 'Taška'),
    ThaiConsonant(char: 'ท', name: 'ท ทหาร (thó thahaan)', consonantClass: 'nízka', initialSound: 'th', finalSound: '-t', tip: 'Vojak'),
    ThaiConsonant(char: 'ธ', name: 'ธ ธง (thó thong)', consonantClass: 'nízka', initialSound: 'th', finalSound: '-t', tip: 'Vlajka'),
    ThaiConsonant(char: 'น', name: 'น หนู (nó nuu)', consonantClass: 'nízka', initialSound: 'n', finalSound: '-n', tip: 'Myš'),
    ThaiConsonant(char: 'บ', name: 'บ ใบไม้ (bó bajmaaj)', consonantClass: 'stredná', initialSound: 'b', finalSound: '-p', tip: 'List'),
    ThaiConsonant(char: 'ป', name: 'ป ปลา (pó plaa)', consonantClass: 'stredná', initialSound: 'p', finalSound: '-p', tip: 'Ryba'),
    ThaiConsonant(char: 'ผ', name: 'ผ ผึ้ง (phó phueng)', consonantClass: 'vysoká', initialSound: 'ph', finalSound: '-', tip: 'Včela'),
    ThaiConsonant(char: 'ฝ', name: 'ฝ ฝา (fó faa)', consonantClass: 'vysoká', initialSound: 'f', finalSound: '-', tip: 'Vrchnák'),
    ThaiConsonant(char: 'พ', name: 'พ พาน (phó phaan)', consonantClass: 'nízka', initialSound: 'ph', finalSound: '-p', tip: 'Podnos'),
    ThaiConsonant(char: 'ฟ', name: 'ฟ ฟัน (fó fan)', consonantClass: 'nízka', initialSound: 'f', finalSound: '-p', tip: 'Zub'),
    ThaiConsonant(char: 'ภ', name: 'ภ สำเภา (phó samphao)', consonantClass: 'nízka', initialSound: 'ph', finalSound: '-p', tip: 'Plachetnica'),
    ThaiConsonant(char: 'ม', name: 'ม ม้า (mó maa)', consonantClass: 'nízka', initialSound: 'm', finalSound: '-m', tip: 'Kôň'),
    ThaiConsonant(char: 'ย', name: 'ย ยักษ์ (yó yak)', consonantClass: 'nízka', initialSound: 'y', finalSound: '-y', tip: 'Obor'),
    ThaiConsonant(char: 'ร', name: 'ร เรือ (ró ruea)', consonantClass: 'nízka', initialSound: 'r', finalSound: '-n', tip: 'Loď'),
    ThaiConsonant(char: 'ล', name: 'ล ลิง (ló ling)', consonantClass: 'nízka', initialSound: 'l', finalSound: '-n', tip: 'Opica'),
    ThaiConsonant(char: 'ว', name: 'ว แหวน (wó waen)', consonantClass: 'nízka', initialSound: 'w', finalSound: '-w', tip: 'Prsteň'),
    ThaiConsonant(char: 'ศ', name: 'ศ ศาลา (só saalaa)', consonantClass: 'vysoká', initialSound: 's', finalSound: '-t', tip: 'Pavilón'),
    ThaiConsonant(char: 'ษ', name: 'ษ ฤๅษี (só ruesii)', consonantClass: 'vysoká', initialSound: 's', finalSound: '-t', tip: 'Pustovník'),
    ThaiConsonant(char: 'ส', name: 'ส เสือ (só suea)', consonantClass: 'vysoká', initialSound: 's', finalSound: '-t', tip: 'Tiger'),
    ThaiConsonant(char: 'ห', name: 'ห หีบ (hó hiip)', consonantClass: 'vysoká', initialSound: 'h', finalSound: '-', tip: 'Truhlica'),
    ThaiConsonant(char: 'ฬ', name: 'ฬ จุฬา (ló julaa)', consonantClass: 'nízka', initialSound: 'l', finalSound: '-n', tip: 'Šarkan'),
    ThaiConsonant(char: 'อ', name: 'อ อ่าง (ó aang)', consonantClass: 'stredná', initialSound: 'o', finalSound: '-', tip: 'Umývadlo'),
    ThaiConsonant(char: 'ฮ', name: 'ฮ นกฮูก (hó nokhuuk)', consonantClass: 'nízka', initialSound: 'h', finalSound: '-', tip: 'Sova'),
  ];

  static const List<ThaiVowel> vowels = [
    ThaiVowel(char: 'ะ', phonetic: 'a', length: 'krátka', position: 'za'),
    ThaiVowel(char: 'า', phonetic: 'á', length: 'dlhá', position: 'za'),
    ThaiVowel(char: 'ิ', phonetic: 'i', length: 'krátka', position: 'nad'),
    ThaiVowel(char: 'ี', phonetic: 'í', length: 'dlhá', position: 'nad'),
    ThaiVowel(char: 'ึ', phonetic: 'ue', length: 'krátka', position: 'nad'),
    ThaiVowel(char: 'ื', phonetic: 'ue (dlhé)', length: 'dlhá', position: 'nad'),
    ThaiVowel(char: 'ุ', phonetic: 'u', length: 'krátka', position: 'pod'),
    ThaiVowel(char: 'ู', phonetic: 'ú', length: 'dlhá', position: 'pod'),
    ThaiVowel(char: 'เ-ะ', phonetic: 'e', length: 'krátka', position: 'okolo'),
    ThaiVowel(char: 'เ-', phonetic: 'é', length: 'dlhá', position: 'pred'),
    ThaiVowel(char: 'แ-ะ', phonetic: 'ae', length: 'krátka', position: 'okolo'),
    ThaiVowel(char: 'แ-', phonetic: 'aé', length: 'dlhá', position: 'pred'),
    ThaiVowel(char: 'โ-ะ', phonetic: 'o', length: 'krátka', position: 'okolo'),
    ThaiVowel(char: 'โ-', phonetic: 'ó', length: 'dlhá', position: 'pred'),
    ThaiVowel(char: 'เ-าะ', phonetic: 'aw', length: 'krátka', position: 'okolo'),
    ThaiVowel(char: 'อ', phonetic: 'aw (dlhé)', length: 'dlhá', position: 'za'),
    ThaiVowel(char: 'เ-อะ', phonetic: 'oe', length: 'krátka', position: 'okolo'),
    ThaiVowel(char: 'เ-อ', phonetic: 'oé', length: 'dlhá', position: 'okolo'),
    ThaiVowel(char: 'เอียะ', phonetic: 'ia', length: 'krátka', position: 'okolo'),
    ThaiVowel(char: 'เอีย', phonetic: 'iá', length: 'dlhá', position: 'okolo'),
    ThaiVowel(char: 'เอือะ', phonetic: 'uea', length: 'krátka', position: 'okolo'),
    ThaiVowel(char: 'เอือ', phonetic: 'ueá', length: 'dlhá', position: 'okolo'),
    ThaiVowel(char: 'อัวะ', phonetic: 'ua', length: 'krátka', position: 'okolo'),
    ThaiVowel(char: 'อัว', phonetic: 'uá', length: 'dlhá', position: 'okolo'),
    ThaiVowel(char: 'ใ-', phonetic: 'aj', length: 'krátka', position: 'pred'),
    ThaiVowel(char: 'ไ-', phonetic: 'aj', length: 'krátka', position: 'pred'),
    ThaiVowel(char: 'โ-ย', phonetic: 'oj', length: 'krátka', position: 'okolo'),
    ThaiVowel(char: 'เ-า', phonetic: 'ao', length: 'krátka', position: 'okolo'),
    ThaiVowel(char: 'ำ', phonetic: 'am', length: 'krátka', position: 'nad a za'),
    ThaiVowel(char: 'ฤ', phonetic: 'rue', length: 'krátka', position: 'samostatná'),
    ThaiVowel(char: 'ฤๅ', phonetic: 'rue (dlhé)', length: 'dlhá', position: 'samostatná'),
    ThaiVowel(char: 'ฦ', phonetic: 'lue', length: 'krátka', position: 'samostatná'),
    ThaiVowel(char: 'ฦๅ', phonetic: 'lue (dlhé)', length: 'dlhá', position: 'samostatná'),
  ];
}
