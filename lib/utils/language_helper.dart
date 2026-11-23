import 'package:thajcina/data/database/app_database.dart';

class AppTexts {
  static bool isEnglish(String lang) => lang == 'en' || lang == 'enph';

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

  // Navigation
  static String tabAdventure(String lang) => _select(
        lang,
        sk: 'Dobrodružstvo',
        cz: 'Dobrodružství',
        en: 'Adventure',
        th: 'การผจญภัย',
      );

  static String tabAlphabet(String lang) => _select(
        lang,
        sk: 'Abeceda & Písanie',
        cz: 'Abeceda & Psaní',
        en: 'Alphabet & Writing',
        th: 'ตัวอักษร',
      );

  static String tabFlashcards(String lang) => _select(
        lang,
        sk: 'Kartičky & Prehľad',
        cz: 'Kartičky & Přehled',
        en: 'Flashcards & Overview',
        th: 'แฟลชการ์ด',
      );

  // App settings & About
  static String appearance(String lang) => _select(
        lang,
        sk: 'Vzhľad',
        cz: 'Vzhled',
        en: 'Appearance',
        th: 'ลักษณะที่ปรากฏ',
      );

  static String language(String lang) => _select(
        lang,
        sk: 'Jazyk',
        cz: 'Jazyk',
        en: 'Language',
        th: 'ภาษา',
      );

  static String themeSystem(String lang) => _select(
        lang,
        sk: 'Systém',
        cz: 'Systém',
        en: 'System',
        th: 'ระบบ',
      );

  static String themeLight(String lang) => _select(
        lang,
        sk: 'Svetlá',
        cz: 'Světlá',
        en: 'Light',
        th: 'สว่าง',
      );

  static String themeDark(String lang) => _select(
        lang,
        sk: 'Tmavá',
        cz: 'Tmavá',
        en: 'Dark',
        th: 'มืด',
      );

  static String soundEffectsToggle(String lang) => _select(
        lang,
        sk: 'Zvukové efekty',
        cz: 'Zvukové efekty',
        en: 'Sound effects',
        th: 'เอฟเฟกต์เสียง',
      );

  static String hapticsToggle(String lang) => _select(
        lang,
        sk: 'Vibrácie pri odpovedi',
        cz: 'Vibrace při odpovědi',
        en: 'Haptics on answer',
        th: 'การสั่นเมื่อตอบสนอง',
      );

  static String notificationsHeader(String lang) => _select(
        lang,
        sk: 'Upozornenia',
        cz: 'Upozornění',
        en: 'Notifications',
        th: 'การแจ้งเตือน',
      );

  static String notificationSettingsButton(String lang) => _select(
        lang,
        sk: 'Nastavenia upozornení',
        cz: 'Nastavení upozornění',
        en: 'Notification Settings',
        th: 'การตั้งค่าการแจ้งเตือน',
      );

  static String aboutApp(String lang) => _select(
        lang,
        sk: 'O aplikácii',
        cz: 'O aplikaci',
        en: 'About app',
        th: 'เกี่ยวกับแอป',
      );

  static String versionLabel(String lang) => _select(
        lang,
        sk: 'Verzia',
        cz: 'Verze',
        en: 'Version',
        th: 'เวอร์ชัน',
      );

  // Curriculum re-sync (TASK-003)
  static String dataHeader(String lang) => _select(
        lang,
        sk: 'Dáta',
        cz: 'Data',
        en: 'Data',
        th: 'ข้อมูล',
      );

  static String resyncCurriculumButton(String lang) => _select(
        lang,
        sk: 'Znova načítať osnovy z aplikácie',
        cz: 'Znovu načíst osnovy z aplikace',
        en: 'Re-sync curriculum from app',
        th: 'ซิงค์หลักสูตรใหม่จากแอป',
      );

  static String resyncCurriculumLoading(String lang) => _select(
        lang,
        sk: 'Prebieha synchronizácia osnov...',
        cz: 'Probíhá synchronizace osnov...',
        en: 'Syncing curriculum...',
        th: 'กำลังซิงค์หลักสูตร...',
      );

  static String resyncCurriculumSuccess(String lang) => _select(
        lang,
        sk: 'Osnovy boli úspešne synchronizované',
        cz: 'Osnovy byly úspěšně synchronizovány',
        en: 'Curriculum successfully re-synced',
        th: 'ซิงค์หลักสูตรสำเร็จแล้ว',
      );

  static String resyncCurriculumError(String lang) => _select(
        lang,
        sk: 'Synchronizácia osnov zlyhala',
        cz: 'Synchronizace osnov selhala',
        en: 'Failed to re-sync curriculum',
        th: 'การซิงค์หลักสูตรล้มเหลว',
      );

  static String resyncCurriculumReport(
    String lang, {
    required int chapters,
    required int words,
    required int sentences,
  }) =>
      _select(
        lang,
        sk: '$chapters kapitol, $words slov, $sentences viet',
        cz: '$chapters kapitol, $words slov, $sentences vět',
        en: '$chapters chapters, $words words, $sentences sentences',
        th: '$chapters บท, $words คำ, $sentences ประโยค',
      );

  // Feedback & Buttons
  static String correct(String lang) => _select(
        lang,
        sk: 'Správne!',
        cz: 'Správně!',
        en: 'Correct!',
        th: 'ถูกต้อง!',
      );

  static String wrong(String lang) => _select(
        lang,
        sk: 'Nesprávne',
        cz: 'Nesprávně',
        en: 'Wrong',
        th: 'ไม่ถูกต้อง',
      );

  static String checkButton(String lang) => _select(
        lang,
        sk: 'Skontrolovať',
        cz: 'Zkontrolovat',
        en: 'Check',
        th: 'ตรวจสอบ',
      );

  static String readSyllableButton(String lang) => _select(
        lang,
        sk: 'Prečítaj',
        cz: 'Přečti',
        en: 'Read',
        th: 'อ่าน',
      );

  static String greatJob(String lang) => _select(
        lang,
        sk: 'Skvelá práca!',
        cz: 'Skvělá práce!',
        en: 'Great job!',
        th: 'ทำได้ดีมาก!',
      );

  static String lessonCompleted(String lang) => _select(
        lang,
        sk: 'Lekcia dokončená',
        cz: 'Lekce dokončena',
        en: 'Lesson completed',
        th: 'บทเรียนเสร็จสิ้น',
      );

  static String node1(String lang) => _select(
        lang,
        sk: 'Nové slovíčka\n& Výslovnosť',
        cz: 'Nová slovíčka\n& Výslovnost',
        en: 'New words\n& Pronunciation',
        th: 'คำศัพท์ใหม่\n& การออกเสียง',
      );

  static String node2(String lang) => _select(
        lang,
        sk: 'Písmo\n& Slabiky',
        cz: 'Písmo\n& Slabiky',
        en: 'Script\n& Syllables',
        th: 'ตัวอักษร\n& พยางค์',
      );

  static String node3(String lang) => _select(
        lang,
        sk: 'Príbeh\n& Dialóg',
        cz: 'Příběh\n& Dialog',
        en: 'Story\n& Dialogue',
        th: 'เรื่องราว\n& บทสนทนา',
      );

  static String node3NoWriting(String lang) => _select(
        lang,
        sk: 'Párovanie\n& Stavba viet',
        cz: 'Párování\n& Stavba vět',
        en: 'Matching\n& Sentences',
        th: 'จับคู่\n& โครงสร้างประโยค',
      );

  static String node4(String lang) => _select(
        lang,
        sk: 'Posluch\n& Stavba viet',
        cz: 'Poslech\n& Stavba vět',
        en: 'Listening\n& Sentences',
        th: 'การฟัง\n& การเรียงประโยค',
      );

  static String newWordsNode(String lang) => _select(
        lang,
        sk: 'Nové slová',
        cz: 'Nová slova',
        en: 'New words',
        th: 'คำศัพท์ใหม่',
      );

  static String scriptSyllablesNode(String lang) => _select(
        lang,
        sk: 'Písmo a slabiky',
        cz: 'Písmo a slabiky',
        en: 'Script & Syllables',
        th: 'ตัวอักษร',
      );

  static String storyDialogueNode(String lang) => _select(
        lang,
        sk: 'Príbeh a dialóg',
        cz: 'Příběh a dialog',
        en: 'Story & Dialogue',
        th: 'เรื่องราว',
      );

  // Alphabet & Phonics
  static String consonants(String lang) => _select(
        lang,
        sk: 'Spoluhlásky',
        cz: 'Souhlásky',
        en: 'Consonants',
        th: 'พยัญชนะ',
      );

  static String vowels(String lang) => _select(
        lang,
        sk: 'Samohlásky',
        cz: 'Samohlásky',
        en: 'Vowels',
        th: 'สระ',
      );

  static String tones(String lang) => _select(
        lang,
        sk: 'Tóny',
        cz: 'Tóny',
        en: 'Tones',
        th: 'วรรณยุกต์',
      );

  static String rules(String lang) => _select(
        lang,
        sk: 'Pravidlá',
        cz: 'Pravidla',
        en: 'Rules',
        th: 'กฎ',
      );

  static String middleClass(String lang) => _select(
        lang,
        sk: 'Stredná trieda',
        cz: 'Střední třída',
        en: 'Middle class',
        th: 'อักษรกลาง',
      );

  static String highClass(String lang) => _select(
        lang,
        sk: 'Vysoká trieda',
        cz: 'Vysoká třída',
        en: 'High class',
        th: 'อักษรสูง',
      );

  static String lowClass(String lang) => _select(
        lang,
        sk: 'Nízka trieda',
        cz: 'Nízká třída',
        en: 'Low class',
        th: 'อักษรต่ำ',
      );

  // Study & SRS
  static String flipCard(String lang) => _select(
        lang,
        sk: 'Ťukni pre otočenie',
        cz: 'Klepni pro otočení',
        en: 'Tap to flip',
        th: 'แตะเพื่อพลิก',
      );

  static String wordBreakdown(String lang) => _select(
        lang,
        sk: 'Rozbor slova',
        cz: 'Rozbor slova',
        en: 'Word breakdown',
        th: 'แยกส่วนคำ',
      );

  static String noLessonsFound(String lang) => _select(
        lang,
        sk: 'Žiadne lekcie nenájdené',
        cz: 'Žádné lekce nenalezeny',
        en: 'No lessons found',
        th: 'ไม่พบบทเรียน',
      );

  static String tryAgain(String lang) => _select(
        lang,
        sk: 'Skúsiť znova',
        cz: 'Zkusit znovu',
        en: 'Try again',
        th: 'ลองอีกครั้ง',
      );

  static const Map<String, List<String>> kLookAlikePairs = {
    'บ': ['ป', 'ษ'],
    'ป': ['บ', 'ษ'],
    'ษ': ['บ', 'ป'],
    'ด': ['ค', 'ต'],
    'ค': ['ด', 'ต'],
    'ต': ['ด', 'ค'],
    'ข': ['ช', 'ซ'],
    'ช': ['ข', 'ซ'],
    'ซ': ['ข', 'ช'],
    'พ': ['ฟ', 'ผ', 'ฝ'],
    'ฟ': ['พ', 'ผ', 'ฝ'],
    'ผ': ['ฝ', 'พ', 'ฟ'],
    'ฝ': ['ผ', 'พ', 'ฟ'],
    'ถ': ['ภ', 'ฤ'],
    'ภ': ['ถ', 'ฤ'],
    'ฤ': ['ถ', 'ภ'],
  };

  static String lookAlikeAlert(String lang) => _select(
        lang,
        sk: 'Pozor na dvojníka!',
        cz: 'Pozor na dvojníka!',
        en: 'Beware of the look-alike!',
        th: 'ระวังตัวอักษรที่คล้ายกัน!',
      );

  static String liveSyllable(String lang) => _select(
        lang,
        sk: 'Živá slabika – Kham Pen',
        cz: 'Živá slabika – Kham Pen',
        en: 'Live Syllable – Kham Pen',
        th: 'คำเป็น',
      );

  static String deadSyllable(String lang) => _select(
        lang,
        sk: 'Mŕtva slabika – Kham Taai',
        cz: 'Mrtvá slabika – Kham Taai',
        en: 'Dead Syllable – Kham Taai',
        th: 'คำตาย',
      );

  static String liveSyllableTooltip(String lang) => _select(
        lang,
        sk: 'Končí na znelú spoluhlásku (m, n, ng, j, w) alebo dlhú samohlásku',
        cz: 'Končí na znělou souhlásku (m, n, ng, j, w) nebo dlouhou samohlásku',
        en: 'Ends with a sonorant consonant (m, n, ng, j, w) or a long vowel',
        th: 'ลงท้ายด้วยตัวสะกด (m, n, ng, j, w) หรือสระเสียงยาว',
      );

  static String deadSyllableTooltip(String lang) => _select(
        lang,
        sk: 'Končí na razenú spoluhlásku (k, p, t) alebo krátku samohlásku',
        cz: 'Končí na raženou souhlásku (k, p, t) nebo krátkou samohlásku',
        en: 'Ends with a stop consonant (k, p, t) or a short vowel',
        th: 'ลงท้ายด้วยตัวสะกดแม่ กก กบ กด (k, p, t) หรือสระเสียงสั้น',
      );

  static String errorLoadingCategories(String lang) => _select(
        lang,
        sk: 'Nedalo sa načítať kategórie',
        cz: 'Nelze načíst kategorie',
        en: 'Could not load categories',
        th: 'ไม่สามารถโหลดหมวดหมู่ได้',
      );

  static String searchHint(String lang) => _select(
        lang,
        sk: 'Hľadať...',
        cz: 'Hledat...',
        en: 'Search...',
        th: 'ค้นหา...',
      );

  static String wordsLabel(String lang) => _select(
        lang,
        sk: 'Slovíčka',
        cz: 'Slovíčka',
        en: 'Words',
        th: 'คำศัพท์',
      );

  static String noCategoriesYet(String lang) => _select(
        lang,
        sk: 'Zatiaľ žiadne kategórie.',
        cz: 'Zatím žádné kategorie.',
        en: 'No categories yet.',
        th: 'ยังไม่มีหมวดหมู่',
      );

  static String consonantsCount(String lang, int count) => _select(
        lang,
        sk: 'Spoluhlásky ($count)',
        cz: 'Souhlásky ($count)',
        en: 'Consonants ($count)',
        th: 'พยัญชนะ ($count)',
      );

  static String vowelsCount(String lang, int count) => _select(
        lang,
        sk: 'Samohlásky ($count)',
        cz: 'Samohlásky ($count)',
        en: 'Vowels ($count)',
        th: 'สระ ($count)',
      );

  static String studyWorkloadHeader(String lang) => _select(
        lang,
        sk: 'Záťaž učenia',
        cz: 'Zátěž učení',
        en: 'Study Workload',
        th: 'แผนการเรียน',
      );

  static String toReviewCount(String lang, int count) => _select(
        lang,
        sk: 'Na opakovanie ($count)',
        cz: 'Na opakování ($count)',
        en: 'To review ($count)',
        th: 'ต้องทบทวน ($count)',
      );

  static String newToLearnCount(String lang, int count) => _select(
        lang,
        sk: 'Nové na učenie ($count)',
        cz: 'Nové na učení ($count)',
        en: 'New to learn ($count)',
        th: 'เรียนรู้ใหม่ ($count)',
      );

  static String learnedToday(String lang) => _select(
        lang,
        sk: 'Dnes naučené',
        cz: 'Dnes naučeno',
        en: 'Learned today',
        th: 'เรียนรู้วันนี้',
      );

  static String thaiAlphabet(String lang) => _select(
        lang,
        sk: 'Thajská abeceda',
        cz: 'Thajská abeceda',
        en: 'Thai alphabet',
        th: 'ตัวอักษรไทย',
      );

  static String filterAll(String lang) => _select(
        lang,
        sk: 'Všetky',
        cz: 'Všechny',
        en: 'All',
        th: 'ทั้งหมด',
      );

  static String filterKnown(String lang) => _select(
        lang,
        sk: 'Známe',
        cz: 'Známé',
        en: 'Known',
        th: 'รู้แล้ว',
      );

  static String filterLearning(String lang) => _select(
        lang,
        sk: 'Na učenie',
        cz: 'Na učení',
        en: 'Learning',
        th: 'กำลังเรียน',
      );

  static String filterNew(String lang) => _select(
        lang,
        sk: 'Nové',
        cz: 'Nové',
        en: 'New',
        th: 'ใหม่',
      );

  static String chapterDetailsHeader(String lang) => _select(
        lang,
        sk: 'Detail lekcie',
        cz: 'Detail lekce',
        en: 'Chapter Details',
        th: 'รายละเอียดบทเรียน',
      );

  static String chapterStatusNew(String lang) => _select(
        lang,
        sk: 'Nové',
        cz: 'Nové',
        en: 'New',
        th: 'ใหม่',
      );

  static String chapterStatusLearning(String lang) => _select(
        lang,
        sk: 'Učím sa',
        cz: 'Učím se',
        en: 'Learning',
        th: 'กำลังเรียน',
      );

  static String chapterStatusCompleted(String lang) => _select(
        lang,
        sk: 'Hotovo',
        cz: 'Hotovo',
        en: 'Completed',
        th: 'เสร็จสิ้น',
      );

  static String showHint(String lang) => _select(
        lang,
        sk: '💡 Ukázať nápovedu (kotva / prepis)',
        cz: '💡 Ukázat nápovědu (kotva / přepis)',
        en: '💡 Show hint (anchor / phonetics)',
        th: '💡 คำใบ้ (พยางค์ / คำอ่าน)',
      );

  static String settings(String lang) => _select(
        lang,
        sk: 'Nastavenia',
        cz: 'Nastavení',
        en: 'Settings',
        th: 'การตั้งค่า',
      );

  static String newCards(String lang) => _select(
        lang,
        sk: 'Nové',
        cz: 'Nová',
        en: 'New',
        th: 'ใหม่',
      );

  static String dueCards(String lang) => _select(
        lang,
        sk: 'Na opakovanie',
        cz: 'K opakování',
        en: 'Due',
        th: 'ถึงกำหนด',
      );

  static String learnedCards(String lang) => _select(
        lang,
        sk: 'Naučené',
        cz: 'Naučeno',
        en: 'Learned',
        th: 'เรียนรู้แล้ว',
      );

  static String ratingAgain(String lang) => _select(
        lang,
        sk: 'Znovu',
        cz: 'Znovu',
        en: 'Again',
        th: 'อีกครั้ง',
      );

  static String ratingHard(String lang) => _select(
        lang,
        sk: 'Náročné',
        cz: 'Náročné',
        en: 'Hard',
        th: 'ยาก',
      );

  static String ratingOk(String lang) => _select(
        lang,
        sk: 'OK',
        cz: 'OK',
        en: 'OK',
        th: 'พอใช้',
      );

  static String ratingEasy(String lang) => _select(
        lang,
        sk: 'Ľahké',
        cz: 'Snadné',
        en: 'Easy',
        th: 'ง่าย',
      );

  static String newWords(String lang) => _select(
        lang,
        sk: 'Nové slová',
        cz: 'Nová slova',
        en: 'New words',
        th: 'คำศัพท์ใหม่',
      );

  static String reviewedCards(String lang) => _select(
        lang,
        sk: 'Zopakované',
        cz: 'Zopakováno',
        en: 'Reviewed',
        th: 'ทบทวนแล้ว',
      );

  static String learnedCardsDetail(String lang) => _select(
        lang,
        sk: 'Naučené (Ľahké)',
        cz: 'Naučeno (Snadné)',
        en: 'Learned (Easy)',
        th: 'เรียนรู้แล้ว (ง่าย)',
      );

  static String scriptAndReading(String lang) => _select(
        lang,
        sk: 'Písmo a čítanie',
        cz: 'Písmo a čtení',
        en: 'Script and Reading',
        th: 'การอ่านและการเขียน',
      );

  static String primaryText(String lang, String sk, String cz, [String? en]) {
    switch (lang) {
      case 'th':
      case 'en':
      case 'enph':
        return (en != null && en.isNotEmpty) ? en : (sk.isNotEmpty ? sk : cz);
      case 'cz':
      case 'czph':
        return cz.isNotEmpty ? cz : sk;
      case 'sk':
      case 'skph':
      default:
        return sk.isNotEmpty ? sk : cz;
    }
  }

  static String secondaryText(String lang, String sk, String cz, [String? en]) {
    switch (lang) {
      case 'th':
      case 'en':
      case 'enph':
        return '';
      case 'sk':
      case 'skph':
        return cz;
      case 'cz':
      case 'czph':
      default:
        return sk;
    }
  }

  static const String _phoneticVowels =
      'aeiouyáéíóúůýäôüöàâǎèêěìîǐòǒùûǔAEIOUYÁÉÍÓÚŮÝÄÔÜÖÀÂǍÈÊĚÌÎǏÒǑÙÛǓ';
  static const String _phoneticConsonants =
      'bcdfghjklmnpqrstvwxzčšžňťďľřBCDFGHJKLMNPQRSTVWXZČŠŽŇŤĎĽŘ';

  static bool _isPhoneticVowel(String ch) => _phoneticVowels.contains(ch);

  static bool _isPhoneticConsonant(String ch) =>
      _phoneticConsonants.contains(ch);

  static const Map<String, String> _phoneticCharMap = {
    'č': 'ch',
    'Č': 'Ch',
    'š': 'sh',
    'Š': 'Sh',
    'ž': 'zh',
    'Ž': 'Zh',
    'ň': 'n',
    'Ň': 'N',
    'ť': 't',
    'Ť': 'T',
    'ď': 'd',
    'Ď': 'D',
    'ľ': 'l',
    'Ľ': 'L',
    'ř': 'r',
    'Ř': 'R',
    'v': 'w',
    'V': 'W',
    'á': 'aa',
    'Á': 'Aa',
    'é': 'ee',
    'É': 'Ee',
    'í': 'ii',
    'Í': 'Ii',
    'ó': 'oo',
    'Ó': 'Oo',
    'ú': 'uu',
    'Ú': 'Uu',
    'ů': 'uu',
    'Ů': 'Uu',
    'ý': 'ii',
    'Ý': 'Ii',
    'ä': 'ae',
    'Ä': 'Ae',
    'ô': 'uo',
    'Ô': 'Uo',
    'ü': 'ue',
    'Ü': 'Ue',
    'ö': 'oe',
    'Ö': 'Oe',
    'à': 'a',
    'À': 'A',
    'â': 'a',
    'Â': 'A',
    'ǎ': 'a',
    'Ǎ': 'A',
    'è': 'e',
    'È': 'E',
    'ê': 'e',
    'Ê': 'E',
    'ě': 'e',
    'Ě': 'E',
    'ì': 'i',
    'Ì': 'I',
    'î': 'i',
    'Î': 'I',
    'ǐ': 'i',
    'Ǐ': 'I',
    'ò': 'o',
    'Ò': 'O',
    'ǒ': 'o',
    'Ǒ': 'O',
    'ù': 'u',
    'Ù': 'U',
    'û': 'u',
    'Û': 'U',
    'ǔ': 'u',
    'Ǔ': 'U',
  };

  /// Converts Slovak/Czech phonetic transcription into English-friendly phonetics.
  static String toEnglishPhonetic(String text) {
    if (text.isEmpty) return '';
    final buffer = StringBuffer();
    var i = 0;
    while (i < text.length) {
      if (i + 1 < text.length &&
          (text[i] == 'd' || text[i] == 'D') &&
          (text[i + 1] == 'ž' || text[i + 1] == 'Ž')) {
        buffer.write(text[i] == 'D' ? 'J' : 'j');
        i += 2;
        continue;
      }

      final ch = text[i];
      if ((ch == 'ô' || ch == 'Ô') &&
          ((i + 1 < text.length && text[i + 1].toLowerCase() == 'o') ||
              (i > 0 && text[i - 1].toLowerCase() == 'o'))) {
        buffer.write(ch == 'Ô' ? 'O' : 'o');
        i++;
        continue;
      }

      if (ch == 'y' || ch == 'Y') {
        final prevIsConsonant =
            i > 0 && _isPhoneticConsonant(text[i - 1]);
        final nextIsVowel =
            i + 1 < text.length && _isPhoneticVowel(text[i + 1]);
        if (prevIsConsonant && !nextIsVowel) {
          buffer.write(ch == 'Y' ? 'I' : 'i');
        } else {
          buffer.write(ch);
        }
        i++;
        continue;
      }

      if (ch == 'j' || ch == 'J') {
        final nextIsVowel =
            i + 1 < text.length && _isPhoneticVowel(text[i + 1]);
        if (nextIsVowel) {
          buffer.write(ch == 'J' ? 'Y' : 'y');
        } else {
          buffer.write(ch == 'J' ? 'I' : 'i');
        }
        i++;
        continue;
      }

      buffer.write(_phoneticCharMap[ch] ?? ch);
      i++;
    }
    return buffer.toString();
  }

  static String phoneticFor(
    String lang, {
    required String skph,
    required String czph,
    String? enph,
  }) {
    switch (lang) {
      case 'en':
      case 'enph':
      case 'th':
        if (enph != null && enph.isNotEmpty) return enph;
        final base = skph.isNotEmpty ? skph : czph;
        return toEnglishPhonetic(base);
      case 'cs':
      case 'cz':
      case 'czph':
        return czph.isNotEmpty ? czph : skph;
      case 'sk':
      case 'skph':
      default:
        return skph.isNotEmpty ? skph : czph;
    }
  }

  static String wordPhonetic(String lang, Word word) =>
      phoneticFor(lang, skph: word.skph, czph: word.czph);

  static String sentencePhonetic(String lang, Sentence sentence) =>
      phoneticFor(lang, skph: sentence.skph, czph: sentence.czph);

  static const Map<int, String> chapterTitlesEn = {
    1: 'Greetings',
    2: 'Numbers 0-20',
    3: 'Colours',
    4: 'Family',
    5: 'Food and drink',
    6: 'Time and days',
    7: 'Transport',
    8: 'Body',
    9: 'Shopping',
    10: 'Nature and weather',
    11: 'Numbers',
    12: 'Pronouns',
    13: 'Verbs 1',
    14: 'Verbs 2',
    15: 'Adjectives I',
    16: 'Adjectives II',
    17: 'Conjunctions, prepositions',
    18: 'Adverbs',
    19: 'Colours',
    20: 'Time',
    21: 'Words with ใ (Mai Muan)',
    22: 'Alphabet - consonants',
    23: 'Alphabet - vowels',
    24: 'Calendar',
    25: 'Zodiac',
    26: 'Family, kinship',
    27: 'House',
    28: 'Apartment',
    29: 'Entry hall',
    30: 'Living room',
    31: 'Kitchen',
    32: 'Bedroom',
    33: 'Bathroom',
    34: 'Cleaning',
    35: 'Packaging',
    36: 'Hobbies, hobbies',
    37: 'Sport',
    38: 'Musical instruments',
    39: 'Weather',
    40: 'Clothes',
    41: 'Traditional Thai costume',
    42: 'Fruit',
    43: 'Vegetables',
    44: 'Restaurant I',
    45: 'Restaurant II',
    46: 'Shopping, business',
    47: 'Theater, cinema',
    48: 'City',
    49: 'Travel',
    50: 'Railway',
    51: 'Airport',
    52: 'Port',
    53: 'Human body - head, eye',
    54: 'Human body - hand, foot, organs',
    55: 'Human body - skeleton',
    56: 'Health care - hospitals',
    57: 'Health care - diseases, diseases',
    58: 'Health care - conditions, symptoms',
    59: 'Health care - in the office',
    60: 'Health care - medicines',
    61: 'Animals - reptiles, mammals',
    62: 'Animals - insects',
    63: 'Animals - birds, mammals',
    64: 'Occupation, profession',
    65: 'School',
    66: 'Postal office',
    67: 'Bank',
    68: 'Office',
    69: 'Authorities',
    70: 'Measures and Weights',
    71: 'Car - inside',
    72: 'Car - outside',
    73: 'Car - engine',
    74: 'Bike, motorcycle',
    75: 'Geography',
    76: 'World - continents, seas, bays',
    77: 'Mountains, Rivers and Cardinal Directions',
    78: 'Thailand - Province',
    79: 'Thai National Holidays',
    80: 'Religion',
  };

  static String chapterTitle(int chapterId, String fallbackName, String lang) {
    if (lang == 'en' || lang == 'enph' || lang == 'th') {
      return chapterTitlesEn[chapterId] ?? fallbackName;
    }
    return fallbackName;
  }

  // Paywall
  static String paywallTitle(String lang) => 'Premium';

  static String paywallUnlockAll(String lang) => _select(
        lang,
        sk: 'Odomknite všetok obsah',
        cz: 'Odemkněte veškerý obsah',
        en: 'Unlock all content',
        th: 'ปลดล็อกเนื้อหาทั้งหมด',
      );

  static String paywallDescription(String lang) => _select(
        lang,
        sk: 'Získajte prístup k Core a Premium lekciám a posuňte svoju thajčinu na vyššiu úroveň.',
        cz: 'Získejte přístup ke Core a Premium lekcím a posuňte svou thajštinu na vyšší úroveň.',
        en: 'Get access to Core and Premium lessons and take your Thai to the next level.',
        th: 'เข้าถึงบทเรียน Core และ Premium เพื่อพัฒนาทักษะภาษาไทยของคุณ',
      );

  static String coreTierName(String lang) => 'Core';
  static String coreTierDesc(String lang) => _select(
        lang,
        sk: 'Základná slovná zásoba',
        cz: 'Základní slovní zásoba',
        en: 'Basic vocabulary',
        th: 'คำศัพท์พื้นฐาน',
      );

  static String coreBenefit1(String lang) => _select(
        lang,
        sk: 'Lekcie 9-30',
        cz: 'Lekce 9-30',
        en: 'Lessons 9-30',
        th: 'บทเรียน 9-30',
      );

  static String coreBenefit2(String lang) => _select(
        lang,
        sk: 'Základy konverzácie',
        cz: 'Základy konverzace',
        en: 'Conversation basics',
        th: 'บทสนทนาเบื้องต้น',
      );

  static String premiumTierName(String lang) => 'Premium';
  static String premiumTierDesc(String lang) => _select(
        lang,
        sk: 'Kompletný kurz',
        cz: 'Kompletní kurz',
        en: 'Complete course',
        th: 'หลักสูตรเต็ม',
      );

  static String premiumBenefit1(String lang) => _select(
        lang,
        sk: 'Všetky lekcie (1-80)',
        cz: 'Všechny lekce (1-80)',
        en: 'All lessons (1-80)',
        th: 'ทุกบทเรียน (1-80)',
      );

  static String premiumBenefit2(String lang) => _select(
        lang,
        sk: 'Pokročilé fráze',
        cz: 'Pokročilé fráze',
        en: 'Advanced phrases',
        th: 'วลีระดับสูง',
      );

  static String premiumBenefit3(String lang) => _select(
        lang,
        sk: 'Všetky budúce aktualizácie',
        cz: 'Všechny budoucí aktualizace',
        en: 'All future updates',
        th: 'การอัปเดตในอนาคตทั้งหมด',
      );

  static String buyButton(String lang) => _select(
        lang,
        sk: 'Kúpiť',
        cz: 'Koupit',
        en: 'Buy',
        th: 'ซื้อ',
      );

  static String restorePurchases(String lang) => _select(
        lang,
        sk: 'Obnoviť nákupy',
        cz: 'Obnovit nákupy',
        en: 'Restore purchases',
        th: 'กู้คืนการซื้อ',
      );

  static String errorStoreCommunication(String lang) => _select(
        lang,
        sk: 'Chyba pri komunikácii s obchodom.',
        cz: 'Chyba při komunikaci s obchodem.',
        en: 'Error communicating with store.',
        th: 'เกิดข้อผิดพลาดในการเชื่อมต่อกับร้านค้า',
      );

  static String errorPurchaseFailed(String lang) => _select(
        lang,
        sk: 'Nákup sa nepodaril.',
        cz: 'Nákup se nezdařil.',
        en: 'Purchase failed.',
        th: 'การซื้อไม่สำเร็จ',
      );

  static String errorProductNotFound(String lang) => _select(
        lang,
        sk: 'Produkt nebol nájdený.',
        cz: 'Produkt nebyl nalezen.',
        en: 'Product not found.',
        th: 'ไม่พบสินค้า',
      );

  static String errorRestoreFailed(String lang) => _select(
        lang,
        sk: 'Obnovenie nákupov zlyhalo.',
        cz: 'Obnovení nákupů selhalo.',
        en: 'Restore purchases failed.',
        th: 'การกู้คืนการซื้อไม่สำเร็จ',
      );

  static String autoPlayThaiLabel(String lang) => _select(
        lang,
        sk: 'Automaticky prehrať thajskú výslovnosť pri otočení karty',
        cz: 'Automaticky přehrát thajskou výslovnost při otočení karty',
        en: 'Auto-play Thai pronunciation when flipping card',
        th: 'เล่นเสียงอ่านภาษาไทยอัตโนมัติเมื่อพลิกการ์ด',
      );

  static String reverseCardDirectionLabel(String lang) => _select(
        lang,
        sk: 'Otočený režim (Thajčina → preklad)',
        cz: 'Otočený režim (Thajština → překlad)',
        en: 'Reverse mode (Thai → translation)',
        th: 'โหมดสลับด้าน (ภาษาไทย → คำแปล)',
      );

  static String reverseCardDirectionSubtitle(String lang) => _select(
        lang,
        sk: 'Najskôr vidíš thajské slovo, potom preklad',
        cz: 'Nejdřív vidíš thajské slovo, potom překlad',
        en: 'First you see the Thai word, then the translation',
        th: 'คุณจะเห็นคำภาษาไทยก่อน จากนั้นจึงเห็นคำแปล',
      );

  static String writingGamesLabel(String lang) => _select(
        lang,
        sk: 'Precvičovanie písania',
        cz: 'Procvičování psaní',
        en: 'Writing exercises',
        th: 'แบบฝึกหัดการเขียน',
      );

  static String writingGamesSubtitle(String lang) => _select(
        lang,
        sk: 'Kreslenie a obkresľovanie thajských znakov v lekciách',
        cz: 'Kreslení a obkreslování thajských znaků v lekcích',
        en: 'Tracing and drawing Thai characters in lessons',
        th: 'การลากเส้นและวาดตัวอักษรไทยในบทเรียน',
      );

  static String learningHeader(String lang) => _select(
        lang,
        sk: 'Učenie',
        cz: 'Učení',
        en: 'Learning',
        th: 'การเรียนรู้',
      );

  // Onboarding
  static String onboarding1Title(String lang) => _select(
        lang,
        sk: 'Vitaj v Thajčine',
        cz: 'Vítej v Thajštině',
        en: 'Welcome to Thai',
        th: 'ยินดีต้อนรับสู่ภาษาไทย',
      );

  static String onboarding1Desc(String lang) => _select(
        lang,
        sk: 'Táto aplikácia je navrhnutá špeciálne pre Slovákov a Čechov. Uč sa thajčinu priamo, krok za krokom.',
        cz: 'Tato aplikace je navržena speciálně pro Čechy a Slováky. Uč se thajštinu přímo, krok za krokem.',
        en: 'This app is designed specifically for you. Learn Thai directly, step by step.',
        th: 'แอปนี้ออกแบบมาเพื่อคุณโดยเฉพาะ เรียนภาษาไทยได้อย่างง่ายดายทีละขั้นตอน',
      );

  static String onboarding2Title(String lang) => _select(
        lang,
        sk: 'Ako funguje učenie',
        cz: 'Jak funguje učení',
        en: 'How learning works',
        th: 'การเรียนรู้ทำงานอย่างไร',
      );

  static String onboarding2Desc(String lang) => _select(
        lang,
        sk: 'Využívame metódu kartičiek a rozloženého opakovania (SRS). Aplikácia ti pripomenie slovíčka práve vtedy, keď si ich potrebuješ zopakovať.',
        cz: 'Využíváme metodu kartiček a rozloženého opakování (SRS). Aplikace ti připomene slovíčka právě tehdy, když si je potřebuješ zopakovat.',
        en: 'We use flashcards and spaced repetition (SRS). The app reminds you of words exactly when you need to review them.',
        th: 'เราใช้แฟลชการ์ดและการทบทวนแบบเว้นระยะ (SRS) เพื่อช่วยให้คุณจำคำศัพท์ได้อย่างแม่นยำ',
      );

  static String onboarding3Title(String lang) => _select(
        lang,
        sk: 'Prepis a výslovnosť',
        cz: 'Přepis a výslovnost',
        en: 'Transcription and pronunciation',
        th: 'คำอ่านและการออกเสียง',
      );

  static String onboarding3Desc(String lang) => _select(
        lang,
        sk: 'Thajský prepis je robený prakticky, nie akademicky. Cieľom je, aby si sa vedel v Thajsku reálne dohovoriť.',
        cz: 'Thajský přepis je dělaný prakticky, ne akademicky. Cílem je, abys se věděl v Thajsku reálně domluvit.',
        en: 'Thai transcription is made practical, not academic. The goal is for you to communicate in Thailand in real life.',
        th: 'คำอ่านภาษาไทยเน้นการใช้งานจริง เพื่อให้คุณสามารถสื่อสารในชีวิตประจำวันได้',
      );

  static String onboarding4Title(String lang) => _select(
        lang,
        sk: 'Kapitoly a témy',
        cz: 'Kapitoly a témata',
        en: 'Chapters and topics',
        th: 'บทเรียนและหัวข้อ',
      );

  static String onboarding4Desc(String lang) => _select(
        lang,
        sk: 'Obsah je rozdelený do prehľadných kapitol. Môžeš si vybrať tie, ktoré ťa zaujímajú ako prvé.',
        cz: 'Obsah je rozdělen do přehledných kapitol. Můžeš si vybrat ty, které tě zajímají jako první.',
        en: 'The content is divided into clear chapters. You can choose those that interest you first.',
        th: 'เนื้อหาแบ่งออกเป็นบทเรียนที่ชัดเจน คุณสามารถเลือกเรียนเรื่องที่สนใจได้ก่อน',
      );

  static String nextButton(String lang) => _select(
        lang,
        sk: 'Ďalej',
        cz: 'Dále',
        en: 'Next',
        th: 'ถัดไป',
      );

  static String continueButton(String lang) => _select(
        lang,
        sk: 'Pokračovať',
        cz: 'Pokračovat',
        en: 'Continue',
        th: 'ดำเนินการต่อ',
      );

  static String retryButton(String lang) => _select(
        lang,
        sk: 'Zopakovať',
        cz: 'Zopakovat',
        en: 'Retry',
        th: 'ลองอีกครั้ง',
      );

  static String helpButton(String lang) => _select(
        lang,
        sk: 'Pomoc',
        cz: 'Nápověda',
        en: 'Help',
        th: 'ช่วยเหลือ',
      );

  static String lessonLoadError(String lang) => _select(
        lang,
        sk: 'Nepodarilo sa načítať lekciu. Skúste to prosím znova.',
        cz: 'Nepodařilo se načíst lekci. Zkuste to prosím znovu.',
        en: 'Could not load lesson. Please try again.',
        th: 'ไม่สามารถโหลดบทเรียนได้ กรุณาลองใหม่อีกครั้ง',
      );

  static String studyLoadError(String lang) => _select(
        lang,
        sk: 'Nepodarilo sa načítať študijnú reláciu. Skúste to prosím znova.',
        cz: 'Nepodařilo se načíst studijní relaci. Zkuste to prosím znovu.',
        en: 'Could not load study session. Please try again.',
        th: 'ไม่สามารถโหลดเซสชันการเรียนได้ กรุณาลองใหม่อีกครั้ง',
      );

  static String unsupportedLessonStep(String lang) => _select(
        lang,
        sk: 'Tento krok lekcie momentálne nie je k dispozícii.',
        cz: 'Tento krok lekce momentálně není k dispozici.',
        en: 'This lesson step is currently unavailable.',
        th: 'ขั้นตอนนี้ยังไม่พร้อมใช้งานในขณะนี้',
      );

  static String syllableBreakdownTitle(String lang) => _select(
        lang,
        sk: 'Rozklad slova',
        cz: 'Rozklad slova',
        en: 'Word Breakdown',
        th: 'การแยกพยางค์',
      );

  static String backButton(String lang) => _select(
        lang,
        sk: 'Späť',
        cz: 'Zpět',
        en: 'Back',
        th: 'ย้อนกลับ',
      );

  static String skipButton(String lang) => _select(
        lang,
        sk: 'Preskočiť',
        cz: 'Přeskočit',
        en: 'Skip',
        th: 'ข้าม',
      );

  static String startLearningButton(String lang) => _select(
        lang,
        sk: 'Začať učiť sa',
        cz: 'Začít se učit',
        en: 'Start learning',
        th: 'เริ่มเรียนรู้',
      );

  static String viewChaptersButton(String lang) => _select(
        lang,
        sk: 'Pozrieť kapitoly',
        cz: 'Prohlédnout kapitoly',
        en: 'View chapters',
        th: 'ดูบทเรียน',
      );

  static String onboardingExampleMeaning(String lang) => _select(
        lang,
        sk: 'Ahoj / Dobrý deň',
        cz: 'Ahoj / Dobrý den',
        en: 'Hello / Good day',
        th: 'สวัสดี',
      );

  static String onboardingChooseLanguage(String lang) => _select(
        lang,
        sk: 'Predvolený jazyk',
        cz: 'Výchozí jazyk',
        en: 'Default language',
        th: 'ภาษาเริ่มต้น',
      );

  static String onboardingChooseLanguageHint(String lang) => _select(
        lang,
        sk: 'Jazyk môžeš kedykoľvek zmeniť v nastaveniach.',
        cz: 'Jazyk můžeš kdykoli změnit v nastavení.',
        en: 'You can change the language anytime in Settings.',
        th: 'คุณสามารถเปลี่ยนภาษาได้ทุกเมื่อในการตั้งค่า',
      );

  // Games & Adventure
  static String matchPairsTitle(String lang) => _select(
        lang,
        sk: 'Spoj dvojice!',
        cz: 'Spoj dvojice!',
        en: 'Match pairs!',
        th: 'จับคู่!',
      );

  static String syllableLegoTitle(String lang) => _select(
        lang,
        sk: 'Zostav slabiku!',
        cz: 'Sestav slabiku!',
        en: 'Build syllable!',
        th: 'สร้างพยางค์!',
      );

  static String listenAndChooseMeaning(String lang) => _select(
        lang,
        sk: 'Počúvaj pozorne a vyber správny význam',
        cz: 'Poslouchej pozorně a vyber správný význam',
        en: 'Listen carefully and choose the right meaning',
        th: 'ตั้งใจฟังและเลือกความหมายที่ถูกต้อง',
      );

  static String arrangeWordsSentence(String lang) => _select(
        lang,
        sk: 'Zlož vetu',
        cz: 'Slož větu',
        en: 'Form a sentence',
        th: 'แต่งประโยค',
      );

  static String showHintGame(String lang) => _select(
        lang,
        sk: 'Zobraziť nápovedu',
        cz: 'Zobrazit nápovědu',
        en: 'Show hint',
        th: 'แสดงคำใบ้',
      );

  // Cloud Backup
  static String cloudBackup(String lang) => _select(
        lang,
        sk: 'Google účet a záloha v cloude',
        cz: 'Google účet a záloha v cloudu',
        en: 'Google Account & Cloud Backup',
        th: 'บัญชี Google และสำรองข้อมูล',
      );

  static String signInGoogle(String lang) => _select(
        lang,
        sk: 'Prihlásiť sa cez Google',
        cz: 'Přihlásit se přes Google',
        en: 'Sign in with Google',
        th: 'ลงชื่อเข้าใช้ด้วย Google',
      );

  static String signOut(String lang) => _select(
        lang,
        sk: 'Odhlásiť sa',
        cz: 'Odhlásit se',
        en: 'Sign Out',
        th: 'ออกจากระบบ',
      );

  static String lastBackup(String lang) => _select(
        lang,
        sk: 'Posledná záloha',
        cz: 'Poslední záloha',
        en: 'Last backup',
        th: 'สำรองข้อมูลล่าสุด',
      );

  static String backupToDrive(String lang) => _select(
        lang,
        sk: 'Zálohovať na Google Drive',
        cz: 'Zálohovat na Google Drive',
        en: 'Backup to Google Drive',
        th: 'สำรองข้อมูลไปยัง Google Drive',
      );

  static String restoreFromDrive(String lang) => _select(
        lang,
        sk: 'Obnoviť z Google Drive',
        cz: 'Obnovit z Google Drive',
        en: 'Restore from Google Drive',
        th: 'กู้คืนจาก Google Drive',
      );

  static String restoreConfirmation(String lang) => _select(
        lang,
        sk: 'Ste si istí, že chcete obnoviť dáta? Toto prepíše váš aktuálny postup.',
        cz: 'Jste si jisti, že chcete obnovit data? Toto přepíše váš aktuální postup.',
        en: 'Are you sure you want to restore? This will overwrite current progress.',
        th: 'คุณแน่ใจหรือไม่ว่าต้องการกู้คืนข้อมูล? ซึ่งจะเขียนทับความคืบหน้าปัจจุบันของคุณ',
      );

  static String cancel(String lang) => _select(
        lang,
        sk: 'Zrušiť',
        cz: 'Zrušit',
        en: 'Cancel',
        th: 'ยกเลิก',
      );

  static String restore(String lang) => _select(
        lang,
        sk: 'Obnoviť',
        cz: 'Obnovit',
        en: 'Restore',
        th: 'กู้คืน',
      );

  static String backupSuccess(String lang) => _select(
        lang,
        sk: 'Záloha úspešná',
        cz: 'Záloha úspěšná',
        en: 'Backup successful',
        th: 'สำรองข้อมูลสำเร็จ',
      );

  static String backupError(String lang) => _select(
        lang,
        sk: 'Chyba pri zálohovaní',
        cz: 'Chyba při zálohování',
        en: 'Backup failed',
        th: 'เกิดข้อผิดพลาดในการสำรองข้อมูล',
      );

  static String restoreSuccess(String lang) => _select(
        lang,
        sk: 'Obnova úspešná',
        cz: 'Obnova úspěšná',
        en: 'Restore successful',
        th: 'กู้คืนข้อมูลสำเร็จ',
      );

  static String restoreError(String lang) => _select(
        lang,
        sk: 'Chyba pri obnove',
        cz: 'Chyba při obnově',
        en: 'Restore failed',
        th: 'เกิดข้อผิดพลาดในการกู้คืนข้อมูล',
      );

  static String listeningEarsTitle(String lang) => _select(
        lang,
        sk: 'Ucho Kamzíka',
        cz: 'Ucho Kamzíka',
        en: 'Kamzik\'s Ear',
        th: 'หูของคัมซีก',
      );

  static String syllableSlotInitial(String lang) => _select(
        lang,
        sk: 'Začiatočná',
        cz: 'Počáteční',
        en: 'Initial',
        th: 'พยัญชนะต้น',
      );

  static String syllableSlotVowel(String lang) => _select(
        lang,
        sk: 'Samohláska',
        cz: 'Samohláska',
        en: 'Vowel',
        th: 'สระ',
      );

  static String syllableSlotFinal(String lang) => _select(
        lang,
        sk: 'Koncová',
        cz: 'Koncová',
        en: 'Final',
        th: 'ตัวสะกด',
      );

  static String syllableSlotTone(String lang) => _select(
        lang,
        sk: 'Tón',
        cz: 'Tón',
        en: 'Tone',
        th: 'วรรณยุกต์',
      );

  static String syllableProgress(String lang, int current, int total) => _select(
        lang,
        sk: 'Slabika $current/$total',
        cz: 'Slabika $current/$total',
        en: 'Syllable $current/$total',
        th: 'พยางค์ $current/$total',
      );

  static String tonesAndRules(String lang) => _select(
        lang,
        sk: 'Tóny & Pravidlá',
        cz: 'Tóny & Pravidla',
        en: 'Tones & Rules',
        th: 'วรรณยุกต์และกฎ',
      );

  static String toneStudioAndRules(String lang) => _select(
        lang,
        sk: 'Tónové štúdio & Pravidlá',
        cz: 'Tónové studio & Pravidla',
        en: 'Tone Studio & Rules',
        th: 'สตูดิโอเสียงวรรณยุกต์และกฎ',
      );

  static String pickRandomCharToPractice(String lang) => _select(
        lang,
        sk: 'Vyber si náhodný znak na precvičenie',
        cz: 'Vyber si náhodný znak k procvičení',
        en: 'Pick a random character to practice',
        th: 'สุ่มเลือกตัวอักษรเพื่อฝึกฝน',
      );

  static String randomCharacter(String lang) => _select(
        lang,
        sk: 'Náhodný znak',
        cz: 'Náhodný znak',
        en: 'Random character',
        th: 'สุ่มตัวอักษร',
      );

  static String readingQuiz(String lang) => _select(
        lang,
        sk: 'Kvíz čítania',
        cz: 'Kvíz čtení',
        en: 'Reading Quiz',
        th: 'แบบทดสอบการอ่าน',
      );

  static String incorrectCorrectAnswer(String lang, String correct) => _select(
        lang,
        sk: 'Nesprávne. Správne: $correct',
        cz: 'Nesprávně. Správně: $correct',
        en: 'Incorrect. Correct: $correct',
        th: 'ไม่ถูกต้อง คำตอบที่ถูกต้องคือ: $correct',
      );

  static String consonantClass(String lang) => _select(
        lang,
        sk: 'Trieda',
        cz: 'Třída',
        en: 'Class',
        th: 'วรรค',
      );

  static String initialSound(String lang) => _select(
        lang,
        sk: 'Začiatok',
        cz: 'Začátek',
        en: 'Initial',
        th: 'เสียงต้น',
      );

  static String finalSound(String lang) => _select(
        lang,
        sk: 'Koniec',
        cz: 'Konec',
        en: 'Final',
        th: 'เสียงท้าย',
      );

  static String pronunciation(String lang) => _select(
        lang,
        sk: 'Výslovnosť',
        cz: 'Výslovnost',
        en: 'Pronunciation',
        th: 'การออกเสียง',
      );

  static String explanation(String lang) => _select(
        lang,
        sk: 'Vysvetlenie',
        cz: 'Vysvětlení',
        en: 'Explanation',
        th: 'คำอธิบาย',
      );

  static String examples(String lang) => _select(
        lang,
        sk: 'Príklady:',
        cz: 'Příklady:',
        en: 'Examples:',
        th: 'ตัวอย่าง:',
      );

  static String whichSoundHasCharacter(String lang) => _select(
        lang,
        sk: 'Aký zvuk má tento znak?',
        cz: 'Jaký zvuk má tento znak?',
        en: 'What sound does this character make?',
        th: 'ตัวอักษรนี้ออกเสียงอย่างไร?',
      );

  static String chooseCorrectPronunciation(String lang) => _select(
        lang,
        sk: 'Vyber správnu výslovnosť:',
        cz: 'Vyberte správnou výslovnost:',
        en: 'Choose the correct pronunciation:',
        th: 'เลือกการออกเสียงที่ถูกต้อง:',
      );

  static String errorLoadingCurriculum(String lang) => _select(
        lang,
        sk: 'Nepodarilo sa načítať osnovy abecedy.',
        cz: 'Nepodařilo se načíst osnovy abecedy.',
        en: 'Failed to load alphabet curriculum.',
        th: 'ไม่สามารถโหลดหลักสูตรตัวอักษรได้',
      );

  static String victoryGoodJob(String lang) => _select(
        lang,
        sk: 'Skvelá práca!',
        cz: 'Skvělá práce!',
        en: 'Great job!',
        th: 'ทำได้ดีมาก!',
      );

  static String victorySubtext(String lang) => _select(
        lang,
        sk: 'Pozri sa, čo si sa dnes naučil',
        cz: 'Podívej se, co ses dnes naučil',
        en: 'See what you learned today',
        th: 'ดูสิ่งที่คุณได้เรียนรู้ในวันนี้',
      );

  static String newWordHeader(String lang) => _select(
        lang,
        sk: 'Nové slovo! Ťukni pre prehratie',
        cz: 'Nové slovo! Klepni pro přehrání',
        en: 'New word! Tap to play',
        th: 'คำใหม่! แตะเพื่อฟังเสียง',
      );

  static String howToWrite(String lang) => _select(
        lang,
        sk: 'Ako sa píše:',
        cz: 'Jak se píše:',
        en: 'How to write:',
        th: 'วิธีเขียน:',
      );

  static String continueJourney(String lang) => _select(
        lang,
        sk: 'Pokračovať v ceste',
        cz: 'Pokračovat v cestě',
        en: 'Continue journey',
        th: 'เดินทางต่อ',
      );

  static String practicedWordsCount(String lang, int count, int total) =>
      _select(
        lang,
        sk: '$count/$total precvičené',
        cz: '$count/$total procvičeno',
        en: '$count/$total practiced',
        th: 'ฝึกฝนแล้ว $count/$total',
      );

  static String strokeGuideTitle(String lang) => _select(
        lang,
        sk: 'Ako písať tento znak:',
        cz: 'Jak psát tento znak:',
        en: 'How to write this character:',
        th: 'วิธีเขียนตัวอักษรนี้:',
      );

  static String strokeGuideInstructions(String lang) => _select(
        lang,
        sk: 'Začni malým krúžkom (slučkou) v bode 1 a ťahaj plynulým ťahom v smere šípky.',
        cz: 'Začni malým kroužkem (smyčkou) v bodě 1 a táhni plynulým tahem ve směru šipky.',
        en: 'Start with a small circle (loop) at point 1 and draw a smooth stroke in the direction of the arrow.',
        th: 'เริ่มต้นด้วยวงกลมเล็ก ๆ ที่จุด 1 แล้วลากเส้นตามทิศทางของลูกศร',
      );

  static String strokeGuideVowelInstructions(String lang) => _select(
        lang,
        sk: 'Začni v bode 1 a ťahaj plynulým ťahom v smere šípky.',
        cz: 'Začni v bodě 1 a táhni plynulým tahem ve směru šipky.',
        en: 'Start at point 1 and draw a smooth stroke in the direction of the arrow.',
        th: 'เริ่มต้นที่จุด 1 แล้วลากเส้นตามทิศทางของลูกศร',
      );

  static String strokeGuideKoKaiInstructions(String lang) => _select(
        lang,
        sk: 'Začni vľavo dole v bode 1, ťahaj hore, vytvor zobáčik a oblúkom dole.',
        cz: 'Začni vlevo dole v bodě 1, táhni nahoru, vytvoř zobáček a obloukem dolů.',
        en: 'Start at the bottom left at point 1, draw upwards, create a beak and curve downwards.',
        th: 'เริ่มต้นจากด้านล่างซ้ายที่จุด 1 ลากขึ้น ทำจะงอยปาก แล้วโค้งลงมา',
      );

  static String strokeGuideBottomLeftLoopInstructions(String lang) => _select(
        lang,
        sk: 'Začni slučkou vľavo dole v bode 1 a ťahaj plynulým ťahom v smere šípky.',
        cz: 'Začni smyčkou vlevo dole v bodě 1 a táhni plynulým tahem ve směru šipky.',
        en: 'Start with a loop at the bottom left at point 1 and draw a smooth stroke in the direction of the arrow.',
        th: 'เริ่มต้นด้วยวงกลมที่ด้านล่างซ้ายที่จุด 1 แล้วลากเส้นตามทิศทางของลูกศร',
      );

  static String strokeGuideTopInnerLoopInstructions(String lang) => _select(
        lang,
        sk: 'Začni vnútornou slučkou v bode 1 a ťahaj plynulým ťahom v smere šípky.',
        cz: 'Začni vnitřní smyčkou v bodě 1 a táhni plynulým tahem ve směru šipky.',
        en: 'Start with an inner loop at point 1 and draw a smooth stroke in the direction of the arrow.',
        th: 'เริ่มต้นด้วยวงกลมด้านในที่จุด 1 แล้วลากเส้นตามทิศทางของลูกศร',
      );

  static String strokeGuideTopRightLoopInstructions(String lang) => _select(
        lang,
        sk: 'Začni slučkou vpravo hore v bode 1 a ťahaj plynulým ťahom v smere šípky.',
        cz: 'Začni smyčkou vpravo nahoře v bodě 1 a táhni plynulým tahem ve směru šipky.',
        en: 'Start with a top-right loop at point 1 and draw a smooth stroke in the direction of the arrow.',
        th: 'เริ่มต้นด้วยวงกลมที่ด้านบนขวาที่จุด 1 แล้วลากเส้นตามทิศทางของลูกศร',
      );

  static String strokeGuideRetryHint(String lang) => _select(
        lang,
        sk: 'Skús to znova. Začni v bode 1 a obkresli celý znak.',
        cz: 'Zkus to znovu. Začni v bodě 1 a obkresli celý znak.',
        en: 'Try again. Start at point 1 and trace the entire character.',
        th: 'ลองอีกครั้ง เริ่มต้นที่จุด 1 และลากเส้นตามตัวอักษรทั้งหมด',
      );

  static String characterTracingTitle(String lang) => _select(
        lang,
        sk: 'Obkresľovanie znakov',
        cz: 'Obkreslování znaků',
        en: 'Character Tracing',
        th: 'คัดลายมือตัวอักษร',
      );

  static String clearCanvasButton(String lang) => _select(
        lang,
        sk: 'Zmazať',
        cz: 'Smazat',
        en: 'Clear',
        th: 'ล้าง',
      );

  static String nextCharButton(String lang) => _select(
        lang,
        sk: 'Ďalší znak',
        cz: 'Další znak',
        en: 'Next character',
        th: 'ตัวอักษรต่อไป',
      );

  static String drawCharPrompt(String lang, String char) => _select(
        lang,
        sk: 'Nakresli znak: $char',
        cz: 'Nakresli znak: $char',
        en: 'Draw character: $char',
        th: 'วาดตัวอักษร: $char',
      );

  static String drawWordCharPrompt(String lang, String word) => _select(
        lang,
        sk: 'Nakresli znak pre slovo: $word',
        cz: 'Nakresli znak pro slovo: $word',
        en: 'Draw character for word: $word',
        th: 'วาดตัวอักษรสำหรับคำ: $word',
      );

  static String wrongAnswerWithDetail(String lang, String detail) => _select(
        lang,
        sk: 'Nesprávna odpoveď: $detail',
        cz: 'Nesprávná odpověď: $detail',
        en: 'Wrong answer: $detail',
        th: 'คำตอบที่ผิด: $detail',
      );

  static String questionProgress(String lang, int index, int total) => _select(
        lang,
        sk: 'Otázka $index z $total',
        cz: 'Otázka $index z $total',
        en: 'Question $index of $total',
        th: 'คำถาม $index จาก $total',
      );

  static String noQuestionsInLesson(String lang) => _select(
        lang,
        sk: 'Žiadne otázky v tejto lekcii.',
        cz: 'Žádné otázky v této lekci.',
        en: 'No questions in this lesson.',
        th: 'ไม่มีคำถามในบทเรียนนี้',
      );

  // Tone Studio (TASK-015)
  static String toneStudioTitle(String lang) => _select(
        lang,
        sk: 'Tóny a pravidlá',
        cz: 'Tóny a pravidla',
        en: 'Tones & Rules',
        th: 'วรรณยุกต์และกฎ',
      );

  static String toneStudioTabCalculator(String lang) => _select(
        lang,
        sk: 'Kalkulačka',
        cz: 'Kalkulačka',
        en: 'Calculator',
        th: 'เครื่องคิดเลข',
      );

  static String toneStudioTabMatrix(String lang) => _select(
        lang,
        sk: 'Matica pravidiel',
        cz: 'Matice pravidel',
        en: 'Rule Matrix',
        th: 'ตารางกฎ',
      );

  static String toneStudioTabPractice(String lang) => _select(
        lang,
        sk: 'Cvičenie tónov',
        cz: 'Cvičení tónů',
        en: 'Tone Practice',
        th: 'ฝึกวรรณยุกต์',
      );

  static String toneStudioScore(String lang, int score, int total) => _select(
        lang,
        sk: 'Výsledok: $score / $total správne!',
        cz: 'Výsledek: $score / $total správně!',
        en: 'Result: $score / $total correct!',
        th: 'ผลลัพธ์: $score / $total ถูกต้อง!',
      );

  // Dialogue Runner (TASK-015)
  static String dialogueContext(String lang) => _select(
        lang,
        sk: 'Kontext dialógu',
        cz: 'Kontext dialogu',
        en: 'Dialogue context',
        th: 'บริบทบทสนทนา',
      );

  static String dialogueSelectAnswer(String lang) => _select(
        lang,
        sk: 'Vyberte vhodnú odpoveď:',
        cz: 'Vyberte vhodnou odpověď:',
        en: 'Select the appropriate answer:',
        th: 'เลือกคำตอบที่เหมาะสม:',
      );

  // Map & Mascot (TASK-015, TASK-021)
  static String mapJournalTooltip(String lang) => _select(
        lang,
        sk: 'Denník',
        cz: 'Deník',
        en: 'Journal',
        th: 'สมุดบันทึก',
      );

  static String close(String lang) => _select(
        lang,
        sk: 'Zavrieť',
        cz: 'Zavřít',
        en: 'Close',
        th: 'ปิด',
      );

  static String mapMascotGreeting(String lang) => _select(
        lang,
        sk: 'Kam skočíme dnes? Vyber si políčko!',
        cz: 'Kam skočíme dnes? Vyber si políčko!',
        en: 'Where should we jump today? Pick a spot!',
        th: 'วันนี้เราจะไปไหนกันดี? เลือกช่องเลย!',
      );

  static String mapPracticeWordPrompt(String lang, String word) => _select(
        lang,
        sk: 'Máš slovo na precvičenie: $word',
        cz: 'Máš slovo na procvičení: $word',
        en: 'You have a word to practice: $word',
        th: 'คุณมีคำศัพท์ให้ฝึกฝน: $word',
      );

  static String mapError(String lang, Object err) => _select(
        lang,
        sk: 'Chyba: $err',
        cz: 'Chyba: $err',
        en: 'Error: $err',
        th: 'ข้อผิดพลาด: $err',
      );

  // About Screen Thai Voice Test (TASK-015)
  static String testThaiVoice(String lang) => _select(
        lang,
        sk: 'Otestovať thajský hlas',
        cz: 'Otestovat thajský hlas',
        en: 'Test Thai voice',
        th: 'ทดสอบเสียงภาษาไทย',
      );

  static String voiceTested(String lang) => _select(
        lang,
        sk: 'Hlas otestovaný!',
        cz: 'Hlas otestován!',
        en: 'Voice tested!',
        th: 'ทดสอบเสียงเรียบร้อยแล้ว!',
      );

  static String localizeClass(String c, String lang) {
    final lower = c.toLowerCase();
    if (lower == 'mid' || lower == 'stredná' || lower == 'střední') {
      return _select(
        lang,
        sk: 'Stredná trieda (กลาง)',
        cz: 'Střední třída (กลาง)',
        en: 'Middle class (กลาง)',
        th: 'อักษรกลาง',
      );
    }
    if (lower == 'high' || lower == 'vysoká') {
      return _select(
        lang,
        sk: 'Vysoká trieda (สูง)',
        cz: 'Vysoká třída (สูง)',
        en: 'High class (สูง)',
        th: 'อักษรสูง',
      );
    }
    if (lower == 'low' || lower == 'nízka' || lower == 'nízká') {
      return _select(
        lang,
        sk: 'Nízka trieda (ต่ำ)',
        cz: 'Nízká třída (ต่ำ)',
        en: 'Low class (ต่ำ)',
        th: 'อักษรต่ำ',
      );
    }
    return c;
  }

  static const Map<String, String> _consonantExplanationsEn = {
    'Střední souhláska, čte se jako K.':
        'Mid-class consonant, pronounced as K.',
    'Vysoká souhláska, čte se jako KH (s přídechem).':
        'High-class consonant, pronounced as KH (aspirated).',
    'Zastaralá vysoká souhláska (nahrazena ข).':
        'Obsolete high-class consonant (replaced by ข).',
    'Nízká souhláska, čte se jako KH.':
        'Low-class consonant, pronounced as KH.',
    'Zastaralá nízká souhláska (nahrazena ค).':
        'Obsolete low-class consonant (replaced by ค).',
    'Nízká souhláska (zřídkavá), čte se jako KH.':
        'Low-class consonant (rare), pronounced as KH.',
    'Na začátku slabiky čteme jako G, na konci jako NG.':
        'At the start of a syllable pronounced as NG (soft G), at the end as NG.',
    'Střední souhláska, čte se jako DŽ na začátku a T na konci.':
        'Mid-class consonant, pronounced as J at the start and T at the end.',
    'Vysoká souhláska, čte se jako Č.':
        'High-class consonant, pronounced as CH.',
    'Nízká souhláska, čte se jako Č (T na konci).':
        'Low-class consonant, pronounced as CH (T at the end).',
    'Nízká souhláska, čte se jako S (T na konci).':
        'Low-class consonant, pronounced as S (T at the end).',
    'Zřídkavá nízká souhláska, čte se jako Č.':
        'Rare low-class consonant, pronounced as CH.',
    'Čte se jako J na začátku, N na konci.':
        'Pronounced as Y at the start, N at the end.',
    'Střední souhláska, čte se jako D (T na konci).':
        'Mid-class consonant, pronounced as D (T at the end).',
    'Střední souhláska, čte se jako T.':
        'Mid-class consonant, pronounced as T.',
    'Vysoká souhláska, čte se jako TH (T na konci).':
        'High-class consonant, pronounced as TH (T at the end).',
    'Nízká souhláska, TH nebo D.': 'Low-class consonant, TH or D.',
    'Nízká souhláska, TH.': 'Low-class consonant, TH.',
    'Nízká souhláska, N.': 'Low-class consonant, N.',
    'Střední souhláska, D (T na konci).':
        'Mid-class consonant, D (T at the end).',
    'Střední souhláska, T.': 'Mid-class consonant, T.',
    'Vysoká souhláska, TH (T na konci).':
        'High-class consonant, TH (T at the end).',
    'Nízká souhláska, naše T na začátku.':
        'Low-class consonant, aspirated T (TH) at the start.',
    'Nízká souhláska, TH (T na konci).':
        'Low-class consonant, TH (T at the end).',
    'Střední souhláska, B (P na konci).':
        'Mid-class consonant, B (P at the end).',
    'Střední souhláska, P.': 'Mid-class consonant, P.',
    'Vysoká souhláska, PH.': 'High-class consonant, PH.',
    'Vysoká souhláska, F.': 'High-class consonant, F.',
    'Nízká souhláska, PH.': 'Low-class consonant, PH.',
    'Nízká souhláska, F.': 'Low-class consonant, F.',
    'Nízká souhláska, M.': 'Low-class consonant, M.',
    'Nízká souhláska, J.': 'Low-class consonant, Y.',
    'Nízká souhláska, R (N na konci).':
        'Low-class consonant, R (N at the end).',
    'Nízká souhláska, L (N na konci).':
        'Low-class consonant, L (N at the end).',
    'Nízká souhláska, V (U na konci).':
        'Low-class consonant, W (U at the end).',
    'Vysoká souhláska, S.': 'High-class consonant, S.',
    'Vysoká souhláska, H (nečte se, pokud mění tón).':
        'High-class consonant, H (silent when modifying tone).',
    'Nízká souhláska, L.': 'Low-class consonant, L.',
    'Nízká souhláska, H.': 'Low-class consonant, H.',
    'Střední souhláska, tiché jako nosič samohlásky nebo Ó.':
        'Mid-class consonant, silent as a vowel carrier or OO.',
  };

  static const Map<String, String> _vowelExplanationsEn = {
    'Krátké A na konci': 'Short A at the end',
    'Krátké A uprostřed slabiky': 'Short A inside syllable',
    'Dlouhé Á': 'Long AA',
    'Krátké I': 'Short I',
    'Dlouhé Í': 'Long II',
    'Krátké U': 'Short U',
    'Dlouhé Ú': 'Long UU',
    'Krátké E': 'Short E',
    'Dlouhé É': 'Long EE',
    'Krátké O': 'Short O',
    'Dlouhé Ó': 'Long OO',
    'AM': 'AM',
    'AM (část)': 'AM (part)',
    'AJ': 'AI',
    'AO': 'AO',
    'Krátké IJA': 'Short IYA',
    'Dlouhé IA': 'Long IA',
    'Krátké UJA': 'Short UYA',
    'Dlouhé ÚA': 'Long UUA',
    'Ü': 'UE',
    'Krátké UA': 'Short UA',
    'UA (skryté)': 'UA (implicit)',
    'Ö': 'OE',
  };

  static String localizeConsonantExplanation(String text, String lang) {
    if (text.isEmpty) return '';
    String cleaned = text.split('|')[0].split('/')[0].trim();
    if (lang == 'en' || lang == 'enph' || lang == 'th') {
      final exact = _consonantExplanationsEn[cleaned] ??
          _consonantExplanationsEn['$cleaned.'];
      if (exact != null) return exact;
      return cleaned
          .replaceAll('Střední souhláska', 'Mid-class consonant')
          .replaceAll('Stredná spoluhláska', 'Mid-class consonant')
          .replaceAll('Vysoká souhláska', 'High-class consonant')
          .replaceAll('Vysoká spoluhláska', 'High-class consonant')
          .replaceAll('Nízká souhláska', 'Low-class consonant')
          .replaceAll('Nízka spoluhláska', 'Low-class consonant')
          .replaceAll('Zastaralá vysoká souhláska',
              'Obsolete high-class consonant')
          .replaceAll('Zastaralá nízká souhláska',
              'Obsolete low-class consonant')
          .replaceAll('Zastaralá', 'Obsolete')
          .replaceAll('Zastaraná', 'Obsolete')
          .replaceAll('zřídkavá', 'rare')
          .replaceAll('Zřídkavá', 'Rare')
          .replaceAll('zriedkavá', 'rare')
          .replaceAll('Zriedkavá', 'Rare')
          .replaceAll('souhláska', 'consonant')
          .replaceAll('spoluhláska', 'consonant')
          .replaceAll('čte se jako', 'pronounced as')
          .replaceAll('číta sa ako', 'pronounced as')
          .replaceAll('čte se', 'pronounced')
          .replaceAll('čteme jako', 'pronounced as')
          .replaceAll('čteme', 'pronounced')
          .replaceAll('na začátku', 'at the start')
          .replaceAll('Na začátku', 'At the start')
          .replaceAll('na začiatku', 'at the start')
          .replaceAll('na konci', 'at the end')
          .replaceAll('s přídechem', 'aspirated')
          .replaceAll('s prídychom', 'aspirated')
          .replaceAll('nahrazena', 'replaced by')
          .replaceAll('nahradená', 'replaced by')
          .replaceAll('nebo', 'or')
          .replaceAll('alebo', 'or')
          .replaceAll('samohlásky', 'vowel')
          .replaceAll('samohláska', 'vowel');
    }
    if (lang == 'sk') {
      cleaned = cleaned
          .replaceAll('Střední souhláska', 'Stredná spoluhláska')
          .replaceAll('Vysoká souhláska', 'Vysoká spoluhláska')
          .replaceAll('Nízká souhláska', 'Nízka spoluhláska')
          .replaceAll('Zastaralá', 'Zastaraná')
          .replaceAll('souhláska', 'spoluhláska')
          .replaceAll('čte se', 'číta sa')
          .replaceAll('čteme', 'čítame')
          .replaceAll('s přídechem', 's prídychom')
          .replaceAll('nahrazena', 'nahradená')
          .replaceAll('zřídkavá', 'zriedkavá')
          .replaceAll('Zřídkavá', 'Zriedkavá')
          .replaceAll('na začátku', 'na začiatku')
          .replaceAll('na konci', 'na konci')
          .replaceAll('nebo', 'alebo')
          .replaceAll('tiché jako nosič', 'tiché ako nosič')
          .replaceAll('samohlásky', 'samohlásky');
    } else {
      cleaned = cleaned
          .replaceAll('Stredná spoluhláska', 'Střední souhláska')
          .replaceAll('Vysoká spoluhláska', 'Vysoká souhláska')
          .replaceAll('Nízka spoluhláska', 'Nízká souhláska')
          .replaceAll('Zastaraná', 'Zastaralá')
          .replaceAll('spoluhláska', 'souhláska')
          .replaceAll('číta sa', 'čte se')
          .replaceAll('čítame', 'čteme')
          .replaceAll('s prídychom', 's přídechem')
          .replaceAll('nahradená', 'nahrazena')
          .replaceAll('zriedkavá', 'zřídkavá')
          .replaceAll('Zriedkavá', 'Zřídkavá')
          .replaceAll('na začiatku', 'na začátku')
          .replaceAll('alebo', 'nebo');
    }
    return cleaned;
  }

  static String localizeVowelExplanation(String text, String lang) {
    if (text.isEmpty) return '';
    String cleaned = text.split('|')[0].split('/')[0].trim();
    if (cleaned.endsWith('.')) {
      cleaned = cleaned.substring(0, cleaned.length - 1).trim();
    }
    if (lang == 'en' || lang == 'enph' || lang == 'th') {
      final exact = _vowelExplanationsEn[cleaned];
      if (exact != null) return exact;
      return cleaned
          .replaceAll('uprostřed slabiky', 'inside syllable')
          .replaceAll('uprostred slabiky', 'inside syllable')
          .replaceAll('na konci', 'at the end')
          .replaceAll('Krátké', 'Short')
          .replaceAll('Krátke', 'Short')
          .replaceAll('Dlouhé', 'Long')
          .replaceAll('Dlhé', 'Long')
          .replaceAll('část', 'part')
          .replaceAll('časť', 'part')
          .replaceAll('skryté', 'implicit')
          .replaceAll('samohláska', 'vowel')
          .replaceAll('pozícia', 'position')
          .replaceAll('pozice', 'position')
          .replaceAll('samostatne', 'standalone')
          .replaceAll('samostatně', 'standalone')
          .replaceAll('okolo', 'around')
          .replaceAll(RegExp(r'\bpred\b'), 'before')
          .replaceAll(RegExp(r'\bpřed\b'), 'before')
          .replaceAll(RegExp(r'\bpod\b'), 'below')
          .replaceAll(RegExp(r'\bnad\b'), 'above')
          .replaceAll(RegExp(r'\bza\b'), 'after');
    }
    if (lang == 'sk') {
      cleaned = cleaned
          .replaceAll('Krátké', 'Krátke')
          .replaceAll('Dlouhé', 'Dlhé')
          .replaceAll('uprostřed', 'uprostred')
          .replaceAll('dolní', 'dolné')
          .replaceAll('jako samohláska', 'ako samohláska')
          .replaceAll('spolu s tónem', 'spolu s tónom')
          .replaceAll('část', 'časť')
          .replaceAll('dlouhý ocásek', 'dlhý chvostík')
          .replaceAll('kroužek', 'krúžok')
          .replaceAll('přehlasované', 'prehlásené');
    } else {
      cleaned = cleaned
          .replaceAll('Krátke', 'Krátké')
          .replaceAll('Dlhé', 'Dlouhé')
          .replaceAll('uprostred', 'uprostřed')
          .replaceAll('dolné', 'dolní')
          .replaceAll('ako samohláska', 'jako samohláska')
          .replaceAll('spolu s tónom', 'spolu s tónem')
          .replaceAll('časť', 'část')
          .replaceAll('dlhý chvostík', 'dlouhý ocásek')
          .replaceAll('krúžok', 'kroužek')
          .replaceAll('prehlásené', 'přehlasované');
    }
    return cleaned;
  }

  static String traiyangMnemonicHint(String raw, String lang) {
    if (raw.isEmpty) return '';
    if (lang == 'en' || lang == 'enph' || lang == 'th') {
      if (raw.startsWith('Gai jik')) {
        return 'Gai jik dek taai bon paak oong – A chicken pecks a child on the rim of a jar';
      }
      if (raw.startsWith('Pǐi fàak')) {
        return 'Pǐi fàak thǔng khâaw-sǎan hâi chǎn – A ghost leaves a bag of rice for me';
      }
      if (raw.startsWith('Nguu yài')) {
        return 'Nguu yài noon yùu na wát mo-lii-lôok – A big snake sleeps at Wat Moli Lok temple';
      }
    }
    return raw;
  }

  // OBEC 4-Stage Gating & Gor Gai Anchors (TASK-011)
  static String obecStageBadge(String lang, int stage) => _select(
        lang,
        sk: 'Štádium $stage',
        cz: 'Stupeň $stage',
        en: 'Stage $stage',
        th: 'ขั้นที่ $stage',
      );

  static String obecStageTitle(String lang, int stage) {
    switch (stage.clamp(1, 4)) {
      case 1:
        return _select(
          lang,
          sk: '1. Základné kotvy (Stredná trieda)',
          cz: '1. Základní kotvy (Střední třída)',
          en: '1. Core Mid-Class Anchors',
          th: '1. อักษรกลางและสระพื้นฐาน',
        );
      case 2:
        return _select(
          lang,
          sk: '2. Akustické kontrasty & podobné znaky',
          cz: '2. Akustické kontrasty a podobné znaky',
          en: '2. Acoustic Contrasts & Look-Alikes',
          th: '2. เสียงคู่ตรงข้ามและอักษรคล้าย',
        );
      case 3:
        return _select(
          lang,
          sk: '3. Priestorová syntéza & zložky',
          cz: '3. Prostorová syntéza a složky',
          en: '3. Spatial Synthesis & Clusters',
          th: '3. สระประสมและตัวอักษรเสริม',
        );
      case 4:
      default:
        return _select(
          lang,
          sk: '4. Kontextová plynulosť & výnimky',
          cz: '4. Kontextová plynulost a výjimky',
          en: '4. Contextual Fluency & Rare Rules',
          th: '4. อักษรพิเศษและข้อยกเว้น',
        );
    }
  }

  static String allStagesLabel(String lang) => _select(
        lang,
        sk: 'Všetky',
        cz: 'Vše',
        en: 'All',
        th: 'ทั้งหมด',
      );

  static String unlockedUpToStage(String lang, int stage) => _select(
        lang,
        sk: 'Odomknuté po štádium $stage/4',
        cz: 'Odemčeno po stupeň $stage/4',
        en: 'Unlocked up to Stage $stage/4',
        th: 'ปลดล็อกถึงขั้นที่ $stage/4',
      );

  static String stageLockedNotice(String lang, int requiredStage) => _select(
        lang,
        sk: 'OBEC štádium $requiredStage – odomkne sa ďalšími kapitolami (môžeš si však pozrieť prehľad).',
        cz: 'OBEC stupeň $requiredStage – odemkne se dalšími kapitolami (můžeš si však prohlédnout přehled).',
        en: 'OBEC Stage $requiredStage – unlocks in later chapters (reference preview still available).',
        th: 'ขั้นที่ $requiredStage – ปลดล็อกในบทเรียนถัดไป',
      );

  static String gorGaiAnchorLabel(String lang) => _select(
        lang,
        sk: 'Kotva Gor Gai',
        cz: 'Kotva Gor Gai',
        en: 'Gor Gai Anchor',
        th: 'คำประจำตัวอักษร',
      );

  static String lookAlikeContrastTitle(String lang) => _select(
        lang,
        sk: 'Rozlíš podobné znaky',
        cz: 'Rozliš podobné znaky',
        en: 'Contrast Look-Alike Pairs',
        th: 'ฝึกแยกอักษรที่คล้ายกัน',
      );

  static String lookAlikeContrastSubtitle(String lang) => _select(
        lang,
        sk: 'Vyber správny znak podľa zvuku alebo kotvy',
        cz: 'Vyber správný znak podle zvuku nebo kotvy',
        en: 'Pick the matching character by sound or anchor',
        th: 'เลือกตัวอักษรที่ตรงกับเสียงหรือคำประจำตัว',
      );

  static String toneStudioTabLabel(String lang) => _select(
        lang,
        sk: 'Tóny',
        cz: 'Tóny',
        en: 'Tones',
        th: 'วรรณยุกต์',
      );

  static String tapToPeekHint(String lang) => _select(
        lang,
        sk: 'Ťukni pre fonetiku',
        cz: 'Klepni pro fonetiku',
        en: 'Tap to peek phonetics',
        th: 'แตะเพื่อดูคำอ่าน',
      );

  // Situational Dialogue (Adventure Node 2 Story & Dialogue)
  static String situationalObjective(String lang, [String? topic]) => _select(
        lang,
        sk: topic != null && topic.isNotEmpty
            ? 'Využi v dialógu: $topic'
            : 'Dokonči dialóg a odpovedz v správnom kontexte.',
        cz: topic != null && topic.isNotEmpty
            ? 'Využij v dialogu: $topic'
            : 'Dokonči dialog a odpověz ve správném kontextu.',
        en: topic != null && topic.isNotEmpty
            ? 'Use in dialogue: $topic'
            : 'Complete the dialogue and reply in the proper context.',
        th: topic != null && topic.isNotEmpty
            ? 'ใช้ในบทสนทนา: $topic'
            : 'ฝึกบทสนทนาและเลือกคำตอบที่ถูกต้องตามบริบท',
      );

  static String situationalReplyPrompt(String lang) => _select(
        lang,
        sk: 'Ako odpovieš v tejto situácii?',
        cz: 'Jak odpovíš v této situaci?',
        en: 'How will you reply in this situation?',
        th: 'คุณจะตอบอย่างไรในสถานการณ์นี้?',
      );

  static String situationalExplanation(String lang, [String? detail]) => _select(
        lang,
        sk: detail != null && detail.isNotEmpty
            ? 'Správna odpoveď je "$detail", ktorá prirodzene nadväzuje na dialóg.'
            : 'Táto odpoveď najlepšie zodpovedá kontextu a zdvorilosti situácie.',
        cz: detail != null && detail.isNotEmpty
            ? 'Správná odpověď je "$detail", která přirozeně navazuje na dialog.'
            : 'Tato odpověď nejlépe odpovídá kontextu a zdvořilosti situace.',
        en: detail != null && detail.isNotEmpty
            ? 'The correct answer is "$detail", fitting naturally into the dialogue.'
            : 'This reply best matches the context and politeness register of the situation.',
        th: detail != null && detail.isNotEmpty
            ? 'คำตอบที่ถูกต้องคือ "$detail" ซึ่งสอดคล้องกับบทสนทนาที่สุด'
            : 'คำตอบนี้เหมาะสมกับบริบทและความสุภาพของสถานการณ์ที่สุด',
      );

  // HomeScreen
  static String dueAndNewWordsSummary(
    String lang,
    int totalDue,
    int totalNew,
  ) =>
      _select(
        lang,
        sk: 'Máte $totalDue slov na zopakovanie a $totalNew nových slov.',
        cz: 'Máte $totalDue slov k opakování a $totalNew nových slov.',
        en: 'You have $totalDue words to review and $totalNew new words.',
        th: 'คุณมี $totalDue คำที่ต้องทบทวน และ $totalNew คำใหม่',
      );

  static String odysseyBannerTitle(String lang) => _select(
        lang,
        sk: 'Kamzíkova thajská odysea',
        cz: 'Kamzíkova thajská odysea',
        en: 'Kamzik\'s Thai Odyssey',
        th: 'การผจญภัยภาษาไทยของคัมซีก',
      );

  static String odysseyBannerSubtitle(String lang) => _select(
        lang,
        sk: '8 aktov, 80 kapitol a dialógy s postavami!',
        cz: '8 aktů, 80 kapitol a dialogy s postavami!',
        en: '8 acts, 80 chapters & character dialogues!',
        th: '8 องก์ 80 บทเรียน และบทสนทนากับตัวละคร!',
      );

  static String practiceTitle(String lang) => _select(
        lang,
        sk: 'Precvičiť',
        cz: 'Procvičit',
        en: 'Practice',
        th: 'ฝึกฝน',
      );

  static String categoriesHeader(String lang) => _select(
        lang,
        sk: 'Kategórie',
        cz: 'Kategorie',
        en: 'Categories',
        th: 'หมวดหมู่',
      );

  static String selectAll(String lang) => _select(
        lang,
        sk: 'Vybrať všetko',
        cz: 'Vybrat vše',
        en: 'Select all',
        th: 'เลือกทั้งหมด',
      );

  static String deselectAll(String lang) => _select(
        lang,
        sk: 'Zrušiť všetko',
        cz: 'Zrušit vše',
        en: 'Deselect all',
        th: 'ยกเลิกทั้งหมด',
      );

  static String streakDaysLabel(String lang, int streak) => _select(
        lang,
        sk: '$streak ${streak == 1 ? 'deň' : (streak >= 2 && streak <= 4 ? 'dni' : 'dní')}',
        cz: '$streak ${streak == 1 ? 'den' : (streak >= 2 && streak <= 4 ? 'dny' : 'dní')}',
        en: '$streak ${streak == 1 ? 'day' : 'days'}',
        th: '$streak วัน',
      );

  static String startLearningCount(String lang, int count) => _select(
        lang,
        sk: '🎯 Začať učenie ($count slov)',
        cz: '🎯 Začít učení ($count slov)',
        en: '🎯 Start learning ($count ${count == 1 ? 'word' : 'words'})',
        th: '🎯 เริ่มเรียนรู้ ($count คำ)',
      );

  static String practiceSelected(String lang) => _select(
        lang,
        sk: 'Precvičiť označené',
        cz: 'Procvičit označené',
        en: 'Practice selected',
        th: 'ฝึกฝนที่เลือก',
      );

  static String greetingText(String lang) => _select(
        lang,
        sk: 'Ahoj krub',
        cz: 'Ahoj krub',
        en: 'Hello krub',
        th: 'สวัสดีครับ',
      );

  static List<String> alternateGreetings(String lang) {
    if (isEnglish(lang) || lang == 'th') {
      return const [
        'Heydee',
        'Sawasdee!',
        'Hi krub',
        'Howdy krub',
        'Sawatdee!',
        'Yo krub',
        'Hello there',
        'Chaiyo!',
        'Buddy krub',
        'Heya krub',
        'Sawasdee ka',
        'Hello krub',
      ];
    }
    return const [
      'Ahojdee',
      'Čausawasdee',
      'Serusdee',
      'Nazdar krub',
      'Servusdee',
      'Čauwaddee',
      'Ahojwaddee',
      'Čaukydee',
      'Halodee',
      'Kámosawasdee',
      'Čágodee',
      'Ahojdee krub',
    ];
  }

  // StudyWorkloadWidget
  static String todaysOverview(String lang) => _select(
        lang,
        sk: 'Dnešný prehľad',
        cz: 'Dnešní přehled',
        en: 'Today\'s overview',
        th: 'ภาพรวมวันนี้',
      );

  static String toReviewLabel(String lang) => _select(
        lang,
        sk: 'Na opakovanie:',
        cz: 'K opakování:',
        en: 'To review:',
        th: 'ต้องทบทวน:',
      );

  static String newWordsLabel(String lang) => _select(
        lang,
        sk: 'Nové slová:',
        cz: 'Nová slova:',
        en: 'New words:',
        th: 'คำใหม่:',
      );

  static String learnedTodayLabel(String lang) => _select(
        lang,
        sk: 'Dnes naučené:',
        cz: 'Dnes naučeno:',
        en: 'Learned today:',
        th: 'เรียนรู้วันนี้:',
      );

  static String wordsCountLabel(String lang, int count) => _select(
        lang,
        sk: '$count ${count == 1 ? 'slovo' : (count >= 2 && count <= 4 ? 'slová' : 'slov')}',
        cz: '$count ${count == 1 ? 'slovo' : (count >= 2 && count <= 4 ? 'slova' : 'slov')}',
        en: '$count ${count == 1 ? 'word' : 'words'}',
        th: '$count คำ',
      );

  static String streakBannerLabel(String lang, int streakDays) => _select(
        lang,
        sk: 'Streak: 🔥 ${streakDaysLabel('sk', streakDays)}',
        cz: 'Streak: 🔥 ${streakDaysLabel('cs', streakDays)}',
        en: 'Streak: 🔥 ${streakDaysLabel('en', streakDays)}',
        th: 'ต่อเนื่อง: 🔥 $streakDays วัน',
      );

  // ChapterDetailScreen
  static String startReviewCount(String lang, int count) => _select(
        lang,
        sk: 'Spustiť opakovanie ($count)',
        cz: 'Spustit opakování ($count)',
        en: 'Start review ($count)',
        th: 'เริ่มทบทวน ($count)',
      );

  static String allReviewedMessage(String lang) => _select(
        lang,
        sk: 'Všetko zopakované 🎉',
        cz: 'Vše zopakováno 🎉',
        en: 'All reviewed 🎉',
        th: 'ทบทวนครบแล้ว 🎉',
      );

  static String practiceWholeCategory(String lang) => _select(
        lang,
        sk: 'Precvičiť celú kategóriu',
        cz: 'Procvičit celou kategorii',
        en: 'Practice whole category',
        th: 'ฝึกฝนทั้งหมวดหมู่',
      );

  static String statisticsHeader(String lang) => _select(
        lang,
        sk: 'Štatistiky',
        cz: 'Statistiky',
        en: 'Statistics',
        th: 'สถิติ',
      );

  static String hiddenLabel(String lang) => _select(
        lang,
        sk: 'Skryté',
        cz: 'Skryté',
        en: 'Hidden',
        th: 'ซ่อนอยู่',
      );

  static String noWordsInCategory(String lang) => _select(
        lang,
        sk: 'Žiadne slová v tejto kategórii.',
        cz: 'Žádná slova v této kategorii.',
        en: 'No words in this category.',
        th: 'ไม่มีคำศัพท์ในหมวดหมู่นี้',
      );

  static String restoreHiddenCardsTitle(String lang) => _select(
        lang,
        sk: 'Obnoviť skryté karty?',
        cz: 'Obnovit skryté karty?',
        en: 'Restore hidden cards?',
        th: 'กู้คืนการ์ดที่ซ่อนอยู่หรือไม่?',
      );

  static String restoreHiddenCardsBody(String lang) => _select(
        lang,
        sk: 'Tieto kartičky sa znovu zobrazia pri opakovaní.',
        cz: 'Tyto kartičky se znovu zobrazí při opakování.',
        en: 'These cards will appear again during reviews.',
        th: 'การ์ดเหล่านี้จะกลับมาแสดงในการทบทวนอีกครั้ง',
      );

  // SmartStudyScreen & StudyScreen
  static String smartStudyTitle(String lang) => _select(
        lang,
        sk: 'Smart Study',
        cz: 'Smart Study',
        en: 'Smart Study',
        th: 'เรียนรู้อัจฉริยะ',
      );

  static String hideTooltip(String lang) => _select(
        lang,
        sk: 'Skryť',
        cz: 'Skrýt',
        en: 'Hide',
        th: 'ซ่อน',
      );

  static String cardHiddenToast(String lang) => _select(
        lang,
        sk: 'Karta bola skrytá.',
        cz: 'Karta byla skryta.',
        en: 'Card hidden.',
        th: 'ซ่อนการ์ดแล้ว',
      );

  static String doingGreatBanner(String lang) => _select(
        lang,
        sk: 'Ide ti to skvele!',
        cz: 'Jde ti to skvěle!',
        en: 'You\'re doing great!',
        th: 'คุณทำได้ยอดเยี่ยมมาก!',
      );

  static String pauseReviewTitle(String lang) => _select(
        lang,
        sk: 'Prerušiť opakovanie?',
        cz: 'Přerušit opakování?',
        en: 'Pause review?',
        th: 'หยุดทบทวนชั่วคราวหรือไม่?',
      );

  static String pauseReviewBody(String lang) => _select(
        lang,
        sk: 'Môžeš uložiť svoj doterajší postup, alebo zahodiť zmeny a začať neskôr odznova.',
        cz: 'Můžeš uložit svůj dosavadní postup, nebo zahodit změny a začít později znovu.',
        en: 'You can save your progress so far, or discard changes and start over later.',
        th: 'คุณสามารถบันทึกความคืบหน้าหรือยกเลิกการเปลี่ยนแปลงแล้วเริ่มใหม่ภายหลัง',
      );

  static String discardChanges(String lang) => _select(
        lang,
        sk: 'Zahodiť zmeny',
        cz: 'Zahodit změny',
        en: 'Discard changes',
        th: 'ยกเลิกการเปลี่ยนแปลง',
      );

  static String saveAndExit(String lang) => _select(
        lang,
        sk: 'Uložiť a ukončiť',
        cz: 'Uložit a ukončit',
        en: 'Save and exit',
        th: 'บันทึกและออก',
      );

  static String hideThisCard(String lang) => _select(
        lang,
        sk: 'Skryť túto kartu',
        cz: 'Skrýt tuto kartu',
        en: 'Hide this card',
        th: 'ซ่อนการ์ดนี้',
      );

  static String resetProgress(String lang) => _select(
        lang,
        sk: 'Vynulovať progres',
        cz: 'Vynulovat pokrok',
        en: 'Reset progress',
        th: 'รีเซ็ตความคืบหน้า',
      );

  static String tenCardsMilestone(String lang) => _select(
        lang,
        sk: '10 kariet za vami.',
        cz: '10 karet za vámi.',
        en: '10 cards completed.',
        th: 'ผ่านไปแล้ว 10 การ์ด',
      );

  static String endStudyTitle(String lang) => _select(
        lang,
        sk: 'Ukončiť učenie?',
        cz: 'Ukončit učení?',
        en: 'End study session?',
        th: 'จบเซสชันการเรียนหรือไม่?',
      );

  static String endStudyBody(String lang) => _select(
        lang,
        sk: 'Chcete trvale uložiť progres z tohto sedenia, alebo ho zahodiť?',
        cz: 'Chcete trvale uložit pokrok z tohoto sezení, nebo ho zahodit?',
        en: 'Do you want to permanently save progress from this session, or discard it?',
        th: 'คุณต้องการบันทึกความคืบหน้าของเซสชันนี้หรือยกเลิก?',
      );

  static String discardProgressAndExit(String lang) => _select(
        lang,
        sk: 'Zahodiť progres a ukončiť',
        cz: 'Zahodit pokrok a ukončit',
        en: 'Discard progress & exit',
        th: 'ยกเลิกความคืบหน้าและออก',
      );

  static String cancelContinue(String lang) => _select(
        lang,
        sk: 'Zrušiť (Pokračovať)',
        cz: 'Zrušit (Pokračovat)',
        en: 'Cancel (Continue)',
        th: 'ยกเลิก (ทำต่อ)',
      );

  // SummaryScreen
  static String wellDoneTitle(String lang) => _select(
        lang,
        sk: 'Výborne!',
        cz: 'Výborně!',
        en: 'Well done!',
        th: 'เยี่ยมมาก!',
      );

  static String studySummarySubtitle(String lang) => _select(
        lang,
        sk: 'Zvládli ste to. Tu je zhrnutie vášho štúdia.',
        cz: 'Zvládli jste to. Tady je shrnutí vašeho studia.',
        en: 'You made it. Here is a summary of your study session.',
        th: 'คุณทำได้สำเร็จแล้ว นี่คือสรุปการเรียนของคุณ',
      );

  static String totalCardsLabel(String lang) => _select(
        lang,
        sk: 'Celkom kariet',
        cz: 'Celkem karet',
        en: 'Total cards',
        th: 'การ์ดทั้งหมด',
      );

  static String currentStreakLabel(String lang, int streak) => _select(
        lang,
        sk: 'Aktuálny streak: ${streakDaysLabel('sk', streak)}',
        cz: 'Aktuální streak: ${streakDaysLabel('cs', streak)}',
        en: 'Current streak: ${streakDaysLabel('en', streak)}',
        th: 'ต่อเนื่องปัจจุบัน: $streak วัน',
      );

  static String returnHome(String lang) => _select(
        lang,
        sk: 'Návrat domov',
        cz: 'Návrat domů',
        en: 'Return home',
        th: 'กลับหน้าหลัก',
      );

  // SearchScreen
  static String enterSearchQuery(String lang) => _select(
        lang,
        sk: 'Zadajte text pre vyhľadávanie',
        cz: 'Zadejte text pro vyhledávání',
        en: 'Enter text to search',
        th: 'พิมพ์ข้อความเพื่อค้นหา',
      );

  static String noSearchResults(String lang) => _select(
        lang,
        sk: 'Nenašli sa žiadne výsledky',
        cz: 'Nebyly nalezeny žádné výsledky',
        en: 'No results found',
        th: 'ไม่พบผลลัพธ์',
      );

  // TravelJournalSheet
  static String travelJournalTitle(String lang) => _select(
        lang,
        sk: 'Cestovateľský denník',
        cz: 'Cestovatelský deník',
        en: 'Travel Journal',
        th: 'สมุดบันทึกการเดินทาง',
      );

  static String noJournalEntries(String lang) => _select(
        lang,
        sk: 'Žiadne zápisky',
        cz: 'Žádné zápisky',
        en: 'No journal entries',
        th: 'ยังไม่มีบันทึก',
      );

  static String chapterShort(String lang, int chapterId) => _select(
        lang,
        sk: 'Kap. $chapterId',
        cz: 'Kap. $chapterId',
        en: 'Ch. $chapterId',
        th: 'บทที่ $chapterId',
      );

  static String unlocksAfterChapter(String lang, int chapterId) => _select(
        lang,
        sk: 'Odomkne sa po dokončení $chapterId. kapitoly',
        cz: 'Odemkne se po dokončení $chapterId. kapitoly',
        en: 'Unlocks after completing chapter $chapterId',
        th: 'ปลดล็อกหลังจากจบเรียบบทที่ $chapterId',
      );

  // NpcRapportSheet
  static String npcRapportTitle(String lang) => _select(
        lang,
        sk: 'Vzťahy s postavami',
        cz: 'Vztahy s postavami',
        en: 'Character Relationships',
        th: 'ความสัมพันธ์กับตัวละคร',
      );

  static String relationshipStageLabel(String lang, String stage) {
    switch (stage) {
      case 'confidant':
        return _select(
          lang,
          sk: 'Dôverník',
          cz: 'Důvěrník',
          en: 'Confidant',
          th: 'เพื่อนสนิทที่สุด',
        );
      case 'friend':
        return _select(
          lang,
          sk: 'Priateľ',
          cz: 'Přítel',
          en: 'Friend',
          th: 'เพื่อน',
        );
      case 'acquaintance':
        return _select(
          lang,
          sk: 'Známy',
          cz: 'Známý',
          en: 'Acquaintance',
          th: 'คนรู้จัก',
        );
      case 'stranger':
      default:
        return _select(
          lang,
          sk: 'Cudzinec',
          cz: 'Cizinec',
          en: 'Stranger',
          th: 'คนแปลกหน้า',
        );
    }
  }

  // MemoryEchoSheet
  static String memoryRefreshed(String lang) => _select(
        lang,
        sk: 'Spomienka osviežená!',
        cz: 'Vzpomínka osvěžena!',
        en: 'Memory refreshed!',
        th: 'ทบทวนความทรงจำแล้ว!',
      );

  static String memoryEchoTitle(String lang) => _select(
        lang,
        sk: 'Spomienková ozvena',
        cz: 'Vzpomínková ozvěna',
        en: 'Memory Echo',
        th: 'เสียงสะท้อนความทรงจำ',
      );

  static String lapsesCountLabel(String lang, int count) => _select(
        lang,
        sk: 'Chyby: $count',
        cz: 'Chyby: $count',
        en: 'Lapses: $count',
        th: 'ผิดพลาด: $count',
      );

  static String memoryEchoNpcPrompt(String lang, String npcName) => _select(
        lang,
        sk: '$npcName: „Pamätáš si ešte toto slovo? Často nám uniká...“',
        cz: '$npcName: „Pamatuješ si ještě toto slovo? Často nám uniká...“',
        en: '$npcName: "Do you still remember this word? It often slips away..."',
        th: '$npcName: "ยังจำคำนี้ได้ไหม? คำนี้มักจะลืมง่าย..."',
      );

  static String revealMeaning(String lang) => _select(
        lang,
        sk: 'Odhaliť význam',
        cz: 'Odhalit význam',
        en: 'Reveal meaning',
        th: 'เฉลยความหมาย',
      );

  static String howWellDidYouRemember(String lang) => _select(
        lang,
        sk: 'Ako si si spomenul?',
        cz: 'Jak sis vzpomněl?',
        en: 'How well did you remember?',
        th: 'คุณจำได้ดีแค่ไหน?',
      );

  // AdventureMapTabWidget
  static String adventureMapTitle(String lang) => _select(
        lang,
        sk: '🇹🇭 Thajčina',
        cz: '🇹🇭 Thajština',
        en: '🇹🇭 Thai Odyssey',
        th: '🇹🇭 ภาษาไทย',
      );

  static String charactersTooltip(String lang) => _select(
        lang,
        sk: 'Postavy',
        cz: 'Postavy',
        en: 'Characters',
        th: 'ตัวละคร',
      );

  static String reviveButton(String lang) => _select(
        lang,
        sk: 'Oživiť',
        cz: 'Oživit',
        en: 'Revive',
        th: 'ฟื้นฟู',
      );

  static String actLabel(String lang, int order) => _select(
        lang,
        sk: 'Akt $order',
        cz: 'Akt $order',
        en: 'Act $order',
        th: 'องก์ $order',
      );

  static String startButton(String lang) => _select(
        lang,
        sk: 'Začať',
        cz: 'Začít',
        en: 'Start',
        th: 'เริ่ม',
      );

  static String completeNodeToUnlock(String lang, int nodeIndex) => _select(
        lang,
        sk: 'Dokončite uzol $nodeIndex pre odomknutie tohto cvičenia.',
        cz: 'Dokončete uzel $nodeIndex pro odemknutí tohoto cvičení.',
        en: 'Complete node $nodeIndex to unlock this minigame.',
        th: 'ผ่านด่านที่ $nodeIndex เพื่อปลดล็อกมินิเกมนี้',
      );

  static String chapterLockedMessage(String lang) => _select(
        lang,
        sk: 'Táto kapitola je uzamknutá.',
        cz: 'Tato kapitola je uzamčena.',
        en: 'This chapter is locked.',
        th: 'บทเรียนนี้ถูกล็อกอยู่',
      );

  // ToneStudioScreen & ToneRuleMatrixWidget
  static String toneMid(String lang) => _select(
        lang,
        sk: 'Stredný',
        cz: 'Střední',
        en: 'Mid',
        th: 'เสียงสามัญ',
      );

  static String toneLow(String lang) => _select(
        lang,
        sk: 'Nízky',
        cz: 'Nízký',
        en: 'Low',
        th: 'เสียงเอก',
      );

  static String toneFalling(String lang) => _select(
        lang,
        sk: 'Klesavý',
        cz: 'Klesavý',
        en: 'Falling',
        th: 'เสียงโท',
      );

  static String toneHigh(String lang) => _select(
        lang,
        sk: 'Vysoký',
        cz: 'Vysoký',
        en: 'High',
        th: 'เสียงตรี',
      );

  static String toneRising(String lang) => _select(
        lang,
        sk: 'Stúpavý',
        cz: 'Stoupavý',
        en: 'Rising',
        th: 'เสียงจัตวา',
      );

  static String tonePair1Prompt(String lang) => _select(
        lang,
        sk: 'มา (prísť) vs ม่า (babička)',
        cz: 'มา (přijít) vs ม่า (babička)',
        en: 'มา (come) vs ม่า (grandma)',
        th: 'มา vs ม่า',
      );

  static String tonePair2Prompt(String lang) => _select(
        lang,
        sk: 'ขาว (biely) vs ข้าว (ryža)',
        cz: 'ขาว (bílý) vs ข้าว (rýže)',
        en: 'ขาว (white) vs ข้าว (rice)',
        th: 'ขาว vs ข้าว',
      );

  static String tonePair3Prompt(String lang) => _select(
        lang,
        sk: 'ไกล (ďaleko) vs ใกล้ (blízko)',
        cz: 'ไกล (daleko) vs ใกล้ (blízko)',
        en: 'ไกล (far) vs ใกล้ (near)',
        th: 'ไกล vs ใกล้',
      );

  static String toneClassHigh(String lang) => _select(
        lang,
        sk: 'Vysoká',
        cz: 'Vysoká',
        en: 'High',
        th: 'อักษรสูง',
      );

  static String toneClassMid(String lang) => _select(
        lang,
        sk: 'Stredná',
        cz: 'Střední',
        en: 'Mid',
        th: 'อักษรกลาง',
      );

  static String toneClassLow(String lang) => _select(
        lang,
        sk: 'Nízka',
        cz: 'Nízká',
        en: 'Low',
        th: 'อักษรต่ำ',
      );

  static String syllableLiveShort(String lang) => _select(
        lang,
        sk: 'Živá',
        cz: 'Živá',
        en: 'Live',
        th: 'คำเป็น',
      );

  static String syllableDeadShort(String lang) => _select(
        lang,
        sk: 'Mŕtva',
        cz: 'Mrtvá',
        en: 'Dead',
        th: 'คำตาย',
      );

  static String vowelShort(String lang) => _select(
        lang,
        sk: 'Krátka',
        cz: 'Krátká',
        en: 'Short',
        th: 'สระสั้น',
      );

  static String vowelLong(String lang) => _select(
        lang,
        sk: 'Dlhá',
        cz: 'Dlouhá',
        en: 'Long',
        th: 'สระยาว',
      );

  static String toneMarkNone(String lang) => _select(
        lang,
        sk: 'Žiadna',
        cz: 'Žádná',
        en: 'None',
        th: 'ไม่มีรูปวรรณยุกต์',
      );

  static String toneCalculatorTitle(String lang) => _select(
        lang,
        sk: 'Kalkulačka Tónov',
        cz: 'Kalkulačka Tónů',
        en: 'Tone Calculator',
        th: 'เครื่องคำนวณวรรณยุกต์',
      );

  static String resultingToneLabel(String lang) => _select(
        lang,
        sk: 'Výsledný tón:',
        cz: 'Výsledný tón:',
        en: 'Resulting Tone:',
        th: 'เสียงวรรณยุกต์ที่ได้:',
      );

  static String consonantClassLabel(String lang) => _select(
        lang,
        sk: 'Trieda Spoluhlásky',
        cz: 'Třída Souhlásky',
        en: 'Consonant Class',
        th: 'หมู่อักษร',
      );

  static String syllableTypeLabel(String lang) => _select(
        lang,
        sk: 'Typ Slabiky',
        cz: 'Typ Slabiky',
        en: 'Syllable Type',
        th: 'ประเภทพยางค์',
      );

  static String vowelLengthLabel(String lang) => _select(
        lang,
        sk: 'Dĺžka Samohlásky',
        cz: 'Délka Samohlásky',
        en: 'Vowel Length',
        th: 'ความยาวสระ',
      );

  static String toneMarkLabel(String lang) => _select(
        lang,
        sk: 'Tónová Značka',
        cz: 'Tónová Značka',
        en: 'Tone Mark',
        th: 'รูปวรรณยุกต์',
      );

  static String referenceMatrixTitle(String lang) => _select(
        lang,
        sk: 'Referenčná Tabuľka',
        cz: 'Referenční Tabulka',
        en: 'Reference Matrix',
        th: 'ตารางอ้างอิง',
      );

  static String matrixLiveHeader(String lang) => _select(
        lang,
        sk: 'Živá',
        cz: 'Živá',
        en: 'Live',
        th: 'เป็น',
      );

  static String matrixDeadShortHeader(String lang) => _select(
        lang,
        sk: 'Mŕtva (K)',
        cz: 'Mrtvá (K)',
        en: 'Dead (S)',
        th: 'ตาย (สั้น)',
      );

  static String matrixDeadLongHeader(String lang) => _select(
        lang,
        sk: 'Mŕtva (D)',
        cz: 'Mrtvá (D)',
        en: 'Dead (L)',
        th: 'ตาย (ยาว)',
      );

  static String matrixClassHeader(String lang) => _select(
        lang,
        sk: 'Trieda',
        cz: 'Třída',
        en: 'Class',
        th: 'อักษร',
      );

  // AboutScreen
  static String invalidFileFormat(String lang) => _select(
        lang,
        sk: 'Neplatný formát súboru',
        cz: 'Neplatný formát souboru',
        en: 'Invalid file format',
        th: 'รูปแบบไฟล์ไม่ถูกต้อง',
      );

  static String chapterLoadedSuccess(String lang, String name, int count) =>
      _select(
        lang,
        sk: '✅ Kapitola $name načítaná — $count slov',
        cz: '✅ Kapitola $name načtena — $count slov',
        en: '✅ Chapter $name loaded — $count words',
        th: '✅ โหลดบทเรียน $name แล้ว — $count คำ',
      );

  static String loadChaptersFromFile(String lang) => _select(
        lang,
        sk: 'Načítať kapitoly zo súboru',
        cz: 'Načíst kapitoly ze souboru',
        en: 'Load chapters from file',
        th: 'โหลดบทเรียนจากไฟล์',
      );

  static String aboutAppDescription(String lang) => _select(
        lang,
        sk: 'Táto aplikácia je navrhnutá pre efektívne učenie sa thajských slovíčok. Funguje plne offline a využíva metódu rozloženého opakovania (Spaced Repetition System - SRS), vďaka ktorej si slovíčka zapamätáte natrvalo.',
        cz: 'Tato aplikace je navržena pro efektivní učení thajských slovíček. Funguje plně offline a využívá metodu rozloženého opakování (Spaced Repetition System - SRS), díky které si slovíčka zapamatujete natrvalo.',
        en: 'This app is designed for efficient Thai vocabulary learning. It works fully offline and uses a Spaced Repetition System (SRS) to help you remember words permanently.',
        th: 'แอปนี้ออกแบบมาเพื่อการเรียนรู้คำศัพท์ภาษาไทยอย่างมีประสิทธิภาพ ทำงานแบบออฟไลน์เต็มรูปแบบและใช้ระบบทบทวนแบบเว้นระยะ (SRS)',
      );

  static String aboutAuthor(String lang) => _select(
        lang,
        sk: 'O autorovi',
        cz: 'O autorovi',
        en: 'About the author',
        th: 'เกี่ยวกับผู้พัฒนา',
      );

  static String showOnboardingIntro(String lang) => _select(
        lang,
        sk: 'Zobraziť úvodnú inštruktáž',
        cz: 'Zobrazit úvodní instruktáž',
        en: 'Show onboarding intro',
        th: 'แสดงคำแนะนำเริ่มต้น',
      );

  static String authorBio(String lang) => _select(
        lang,
        sk: 'Som nadšenec do jazykov, ktorý chcel vytvoriť modernú a rýchlu aplikáciu pre slovenskú a českú komunitu expatov a cestovateľov v Thajsku.',
        cz: 'Jsem nadšenec do jazyků, který chtěl vytvořit moderní a rychlou aplikaci pro slovenskou a českou komunitu expatů a cestovatelů v Thajsku.',
        en: 'I am a language enthusiast who wanted to create a modern and fast app for expats and travelers in Thailand.',
        th: 'ฉันเป็นผู้หลงใหลในภาษาที่ต้องการสร้างแอปที่ทันสมัยและรวดเร็วสำหรับผู้ที่เดินทางและพำนักในประเทศไทย',
      );

  static String easterEggMessage(String lang) => _select(
        lang,
        sk: 'Kódovanie, Thajsko a energia jazykového nerda. Vďaka, že používate aplikáciu! 🇹🇭',
        cz: 'Kódování, Thajsko a energie jazykového nerda. Díky, že používáte aplikaci! 🇹🇭',
        en: 'Coding, Thailand and the energy of a language nerd. Thanks for using the app! 🇹🇭',
        th: 'การเขียนโค้ด ประเทศไทย และพลังของคนรักภาษา ขอบคุณที่ใช้แอป! 🇹🇭',
      );

  // NotificationSettingsScreen
  static String dailyReminderTitle(String lang) => _select(
        lang,
        sk: 'Denné pripomenutie',
        cz: 'Denní připomenutí',
        en: 'Daily reminder',
        th: 'การแจ้งเตือนรายวัน',
      );

  static String dailyReminderSubtitle(String lang) => _select(
        lang,
        sk: 'Upozorní vás na štúdium každý deň',
        cz: 'Upozorní vás na studium každý den',
        en: 'Reminds you to study every day',
        th: 'แจ้งเตือนให้คุณเรียนทุกวัน',
      );

  static String notificationPermissionError(String lang) => _select(
        lang,
        sk: 'Nepodarilo sa získať povolenie na upozornenia',
        cz: 'Nepodařilo se získat oprávnění pro upozornění',
        en: 'Could not obtain notification permission',
        th: 'ไม่สามารถขอสิทธิ์การแจ้งเตือนได้',
      );

  static String reminderTimeLabel(String lang) => _select(
        lang,
        sk: 'Čas pripomenutia',
        cz: 'Čas připomenutí',
        en: 'Reminder time',
        th: 'เวลาแจ้งเตือน',
      );

  // NotificationService
  static String notifTimeToStudyTitle(String lang) => _select(
        lang,
        sk: 'Čas na štúdium! 📚',
        cz: 'Čas na studium! 📚',
        en: 'Time to study! 📚',
        th: 'ได้เวลาเรียนแล้ว! 📚',
      );

  static String notifNewWordsBody(String lang) => _select(
        lang,
        sk: 'Máte nové slovíčka na učenie.',
        cz: 'Máte nová slovíčka k učení.',
        en: 'You have new words to learn.',
        th: 'คุณมีคำศัพท์ใหม่รอให้เรียน',
      );

  static String notifDueWordsBody(String lang, int count) => _select(
        lang,
        sk: 'Máte $count slovíčok na opakovanie! 📚',
        cz: 'Máte $count slovíček k opakování! 📚',
        en: 'You have $count words due for review! 📚',
        th: 'คุณมี $count คำที่ต้องทบทวน! 📚',
      );

  static String notifKeepStreakBody(String lang, int streak) => _select(
        lang,
        sk: 'Udržte si svoj $streak-dňový streak! Naučte sa dnes nové slovíčka 🔥',
        cz: 'Udržte si svůj $streak-denní streak! Naučte se dnes nová slovíčka 🔥',
        en: 'Keep your $streak-day streak going! Learn new words today 🔥',
        th: 'รักษาสถิติต่อเนื่อง $streak วันของคุณ! เรียนคำศัพท์ใหม่วันนี้ 🔥',
      );

  static String notifStreakLostBody(String lang) => _select(
        lang,
        sk: 'Váš streak skončil. Začnite odznova ešte dnes! 💪',
        cz: 'Váš streak skončil. Začněte znovu ještě dnes! 💪',
        en: 'Your streak ended. Start fresh again today! 💪',
        th: 'สถิติต่อเนื่องของคุณสิ้นสุดลงแล้ว เริ่มต้นใหม่วันนี้เลย! 💪',
      );

  static String notifChannelDescription(String lang) => _select(
        lang,
        sk: 'Pripomenutie denného štúdia',
        cz: 'Připomenutí denního studia',
        en: 'Daily study reminder',
        th: 'การแจ้งเตือนการเรียนประจำวัน',
      );

  // AchievementsService
  static String achievementStreakTitle(String lang, int streak) => _select(
        lang,
        sk: '🔥 $streak-dňový streak!',
        cz: '🔥 $streak-denní streak!',
        en: '🔥 $streak-day streak!',
        th: '🔥 ต่อเนื่อง $streak วัน!',
      );

  static String achievementStreakBody(String lang, int streak) => _select(
        lang,
        sk: 'Učili ste sa $streak dní po sebe!',
        cz: 'Učili jste se $streak dní po sobě!',
        en: 'You studied $streak days in a row!',
        th: 'คุณเรียนต่อเนื่องครบ $streak วันแล้ว!',
      );

  static String achievementMasteredTitle(String lang, int count) => _select(
        lang,
        sk: '🏆 $count naučených slovíčok!',
        cz: '🏆 $count naučených slovíček!',
        en: '🏆 $count words mastered!',
        th: '🏆 จำได้แล้ว $count คำ!',
      );

  static String achievementMasteredBody(String lang) => _select(
        lang,
        sk: 'Gratulujeme k dosiahnutiu tohto míľnika!',
        cz: 'Gratulujeme k dosažení tohoto milníku!',
        en: 'Congratulations on reaching this milestone!',
        th: 'ยินดีด้วยที่คุณบรรลุเป้าหมายนี้!',
      );

  static String achievementPerfectSessionTitle(String lang) => _select(
        lang,
        sk: 'Perfektné sedenie! 🌟',
        cz: 'Perfektní sezení! 🌟',
        en: 'Perfect session! 🌟',
        th: 'เซสชันสมบูรณ์แบบ! 🌟',
      );

  static String achievementPerfectSessionBody(String lang) => _select(
        lang,
        sk: 'Všetky odpovede boli správne!',
        cz: 'Všechny odpovědi byly správné!',
        en: 'All answers were correct!',
        th: 'ตอบถูกทุกข้อเลย!',
      );

  // WelcomeSplashScreen
  static String loadingDictionary(String lang) => _select(
        lang,
        sk: 'Načítavam slovník...',
        cz: 'Načítám slovník...',
        en: 'Loading dictionary...',
        th: 'กำลังโหลดพจนานุกรม...',
      );

  // SmartStudyViewModel & main.dart
  static String unexpectedErrorRetry(String lang) => _select(
        lang,
        sk: 'Vyskytla sa neočakávaná chyba. Skúste to prosím znova.',
        cz: 'Vyskytla se neočekávaná chyba. Zkuste to prosím znovu.',
        en: 'An unexpected error occurred. Please try again.',
        th: 'เกิดข้อผิดพลาดที่ไม่คาดคิด กรุณาลองใหม่อีกครั้ง',
      );

  // Engagement, Levels, Daily Quests, Combo Fever & Mystery Chest
  static String levelRankTitle(String lang, int level) {
    if (level <= 2) {
      return _select(
        lang,
        sk: 'Začiatočník',
        cz: 'Začátečník',
        en: 'Beginner',
        th: 'ผู้เริ่มต้น',
      );
    }
    if (level <= 5) {
      return _select(
        lang,
        sk: 'Cestovateľ',
        cz: 'Cestovatel',
        en: 'Traveler',
        th: 'นักเดินทาง',
      );
    }
    if (level <= 9) {
      return _select(
        lang,
        sk: 'Rečník',
        cz: 'Řečník',
        en: 'Speaker',
        th: 'นักสนทนา',
      );
    }
    if (level <= 14) {
      return _select(
        lang,
        sk: 'Učenec',
        cz: 'Učenec',
        en: 'Scholar',
        th: 'ผู้เชี่ยวชาญ',
      );
    }
    return _select(
      lang,
      sk: 'Thajský majster',
      cz: 'Thajský mistr',
      en: 'Thai Master',
      th: 'ปรมาจารย์ภาษาไทย',
    );
  }

  static String levelLabel(String lang, int level) => _select(
        lang,
        sk: 'Úroveň $level',
        cz: 'Úroveň $level',
        en: 'Level $level',
        th: 'เลเวล $level',
      );

  static String xpToNextLevel(String lang, int xpNeeded, int nextLevel) =>
      _select(
        lang,
        sk: 'Ešte $xpNeeded XP do úrovne $nextLevel',
        cz: 'Ještě $xpNeeded XP do úrovně $nextLevel',
        en: '$xpNeeded XP to Level $nextLevel',
        th: 'อีก $xpNeeded XP สู่เลเวล $nextLevel',
      );

  static String dailyGoalProgress(String lang, int current, int target) =>
      _select(
        lang,
        sk: 'Denný cieľ: $current/$target',
        cz: 'Denní cíl: $current/$target',
        en: 'Daily goal: $current/$target',
        th: 'เป้าหมายวันนี้: $current/$target',
      );

  static String dailyGoalDone(String lang) => _select(
        lang,
        sk: 'Denný cieľ splnený!',
        cz: 'Denní cíl splněn!',
        en: 'Daily goal complete!',
        th: 'ทำเป้าหมายวันนี้สำเร็จแล้ว!',
      );

  static String streakFreezeCount(String lang, int count) => _select(
        lang,
        sk: 'Štít streaku: $count',
        cz: 'Štít streaku: $count',
        en: 'Streak shields: $count',
        th: 'โล่ป้องกันสถิติ: $count',
      );

  static String streakSavedByShield(String lang) => _select(
        lang,
        sk: 'Štít zachránil váš streak!',
        cz: 'Štít zachránil váš streak!',
        en: 'A shield saved your streak!',
        th: 'โล่ช่วยรักษาสถิติต่อเนื่องของคุณไว้แล้ว!',
      );

  static String dailyQuestsTitle(String lang) => _select(
        lang,
        sk: 'Denné úlohy',
        cz: 'Denní úkoly',
        en: 'Daily Quests',
        th: 'ภารกิจประจำวัน',
      );

  static String questDailyCards(String lang) => _select(
        lang,
        sk: 'Zopakuj si denné kartičky',
        cz: 'Zopakuj si denní kartičky',
        en: 'Review daily flashcards',
        th: 'ทบทวนบัตรคำประจำวัน',
      );

  static String questDailyLesson(String lang) => _select(
        lang,
        sk: 'Dokonči dnešnú lekciu',
        cz: 'Dokonči dnešní lekci',
        en: 'Complete today\'s lesson',
        th: 'เรียนบทเรียนวันนี้ให้จบ',
      );

  static String questDailyCombo(String lang) => _select(
        lang,
        sk: 'Dosiahni combo sériu',
        cz: 'Dosáhni combo série',
        en: 'Hit a combo streak',
        th: 'ทำคอมโบต่อเนื่อง',
      );

  static String comboFeverBanner(String lang, int combo, int bonusXp) =>
      _select(
        lang,
        sk: '🔥 COMBO HORÚČKA! $combo× (+$bonusXp XP)',
        cz: '🔥 COMBO HOREČKA! $combo× (+$bonusXp XP)',
        en: '🔥 COMBO FEVER! $combo× (+$bonusXp XP)',
        th: '🔥 คอมโบฟีเวอร์! $combo× (+$bonusXp XP)',
      );

  static String earnedXpLabel(String lang) => _select(
        lang,
        sk: 'Získané XP',
        cz: 'Získané XP',
        en: 'Earned XP',
        th: 'XP ที่ได้รับ',
      );

  static String bestComboLabel(String lang) => _select(
        lang,
        sk: 'Najlepšie combo',
        cz: 'Nejlepší combo',
        en: 'Best combo',
        th: 'คอมโบสูงสุด',
      );

  static String accuracyLabel(String lang) => _select(
        lang,
        sk: 'Presnosť',
        cz: 'Přesnost',
        en: 'Accuracy',
        th: 'ความแม่นยำ',
      );

  static String luckyChestTitle(String lang) => _select(
        lang,
        sk: 'Tajomná truhlica',
        cz: 'Tajemná truhla',
        en: 'Mystery Chest',
        th: 'หีบสมบัติลึกลับ',
      );

  static String luckyChestTapToOpen(String lang) => _select(
        lang,
        sk: 'Ťukni pre otvorenie',
        cz: 'Klepni pro otevření',
        en: 'Tap to open',
        th: 'แตะเพื่อเปิด',
      );

  static String luckyChestOpenedXp(String lang, int xp) => _select(
        lang,
        sk: 'Získal si +$xp bonusových XP!',
        cz: 'Získal jsi +$xp bonusových XP!',
        en: 'You got +$xp bonus XP!',
        th: 'คุณได้รับโบนัส +$xp XP!',
      );

  static String luckyChestOpenedShield(String lang, int xp) => _select(
        lang,
        sk: 'Získal si +$xp XP a štít streaku!',
        cz: 'Získal jsi +$xp XP a štít streaku!',
        en: 'You got +$xp XP and a streak shield!',
        th: 'คุณได้รับ +$xp XP และโล่ป้องกันสถิติ!',
      );

  static String nextLessonButton(String lang) => _select(
        lang,
        sk: 'Ďalšia lekcia',
        cz: 'Další lekce',
        en: 'Next lesson',
        th: 'บทเรียนถัดไป',
      );
}

extension WordPhoneticExt on Word {
  String get enph =>
      AppTexts.toEnglishPhonetic(skph.isNotEmpty ? skph : czph);

  String phoneticFor(String lang) => AppTexts.wordPhonetic(lang, this);
}

extension SentencePhoneticExt on Sentence {
  String get enph =>
      AppTexts.toEnglishPhonetic(skph.isNotEmpty ? skph : czph);

  String phoneticFor(String lang) => AppTexts.sentencePhonetic(lang, this);
}
