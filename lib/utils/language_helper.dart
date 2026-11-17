class AppTexts {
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
        return sk.isNotEmpty ? sk : cz;
      case 'sk':
      case 'skph':
        return cz;
      case 'cz':
      case 'czph':
      default:
        return sk;
    }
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

  static String localizeConsonantExplanation(String text, String lang) {
    if (text.isEmpty) return '';
    String cleaned = text.split('|')[0].split('/')[0].trim();
    if (lang == 'en') return cleaned;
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
    if (lang == 'en') return cleaned;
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
}
