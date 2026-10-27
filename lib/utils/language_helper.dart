class AppTexts {
  static String settings(String lang) => lang == 'sk' ? 'Nastavenia' : 'Nastavení';
  static String newCards(String lang) => lang == 'sk' ? 'Nové' : 'Nová';
  static String dueCards(String lang) => lang == 'sk' ? 'Na opakovanie' : 'K opakování';
  static String learnedCards(String lang) => lang == 'sk' ? 'Naučené' : 'Naučeno';

  static String ratingAgain(String lang) => 'Znovu';
  static String ratingHard(String lang) => 'Náročné';
  static String ratingOk(String lang) => 'OK';
  static String ratingEasy(String lang) => lang == 'sk' ? 'Ľahké' : 'Snadné';

  static String newWords(String lang) => lang == 'sk' ? 'Nové slová' : 'Nová slova';
  static String reviewedCards(String lang) => lang == 'sk' ? 'Zopakované' : 'Zopakováno';
  static String learnedCardsDetail(String lang) => lang == 'sk' ? 'Naučené (Ľahké)' : 'Naučeno (Snadné)';

  static String scriptAndReading(String lang) => lang == 'sk' ? 'Písmo a čítanie' : 'Písmo a čtení';
  static String thaiAlphabet(String lang) => lang == 'sk' ? 'Thajská abeceda' : 'Thajská abeceda';

  static String primaryText(String lang, String sk, String cz) {
    if (lang == 'sk') {
      return (sk.isNotEmpty) ? sk : cz;
    } else {
      return cz;
    }
  }

  static String secondaryText(String lang, String sk, String cz) {
    if (lang == 'sk') {
      return cz;
    } else {
      return sk;
    }
  }

  // Paywall
  static String paywallTitle(String lang) => 'Premium';
  static String paywallUnlockAll(String lang) => lang == 'sk' ? 'Odomknite všetok obsah' : 'Odemkněte veškerý obsah';
  static String paywallDescription(String lang) => lang == 'sk' ? 'Získajte prístup k Core a Premium lekciám a posuňte svoju thajčinu na vyššiu úroveň.' : 'Získejte přístup ke Core a Premium lekcím a posuňte svou thajštinu na vyšší úroveň.';

  static String coreTierName(String lang) => 'Core';
  static String coreTierDesc(String lang) => lang == 'sk' ? 'Základná slovná zásoba' : 'Základní slovní zásoba';
  static String coreBenefit1(String lang) => lang == 'sk' ? 'Lekcie 9-30' : 'Lekce 9-30';
  static String coreBenefit2(String lang) => lang == 'sk' ? 'Základy konverzácie' : 'Základy konverzace';

  static String premiumTierName(String lang) => 'Premium';
  static String premiumTierDesc(String lang) => lang == 'sk' ? 'Kompletný kurz' : 'Kompletní kurz';
  static String premiumBenefit1(String lang) => lang == 'sk' ? 'Všetky lekcie (1-80)' : 'Všechny lekce (1-80)';
  static String premiumBenefit2(String lang) => lang == 'sk' ? 'Pokročilé fráze' : 'Pokročilé fráze';
  static String premiumBenefit3(String lang) => lang == 'sk' ? 'Všetky budúce aktualizácie' : 'Všechny budoucí aktualizace';

  static String buyButton(String lang) => lang == 'sk' ? 'Kúpiť' : 'Koupit';
  static String restorePurchases(String lang) => lang == 'sk' ? 'Obnoviť nákupy' : 'Obnovit nákupy';

  static String errorStoreCommunication(String lang) => lang == 'sk' ? 'Chyba pri komunikácii s obchodom.' : 'Chyba při komunikaci s obchodem.';
  static String errorPurchaseFailed(String lang) => lang == 'sk' ? 'Nákup sa nepodaril.' : 'Nákup se nezdařil.';
  static String errorProductNotFound(String lang) => lang == 'sk' ? 'Produkt nebol nájdený.' : 'Produkt nebyl nalezen.';
  static String errorRestoreFailed(String lang) => lang == 'sk' ? 'Obnovenie nákupov zlyhalo.' : 'Obnovení nákupů selhalo.';

  static String autoPlayThaiLabel(String lang) => lang == 'sk'
      ? 'Automaticky prehrať thajskú výslovnosť pri otočení karty'
      : 'Automaticky přehrát thajskou výslovnost při otočení karty';

  static String reverseCardDirectionLabel(String lang) => lang == 'sk'
      ? 'Otočený režim (Thajčina → preklad)'
      : 'Otočený režim (Thajština → překlad)';

  static String reverseCardDirectionSubtitle(String lang) => lang == 'sk'
      ? 'Najskôr vidíš thajské slovo, potom preklad'
      : 'Nejdřív vidíš thajské slovo, potom překlad';

  static String learningHeader(String lang) => lang == 'sk' ? 'Učenie' : 'Učení';

  // Onboarding
  static String onboarding1Title(String lang) => lang == 'sk' ? 'Vitaj v Thajčine' : 'Vítej v Thajštině';
  static String onboarding1Desc(String lang) => lang == 'sk'
      ? 'Táto aplikácia je navrhnutá špeciálne pre Slovákov a Čechov. Uč sa thajčinu priamo zo slovenčiny, bez nutnosti ovládať angličtinu.'
      : 'Tato aplikace je navržena speciálně pro Čechy a Slováky. Uč se thajštinu přímo z češtiny, bez nutnosti ovládat angličtinu.';

  static String onboarding2Title(String lang) => lang == 'sk' ? 'Ako funguje učenie' : 'Jak funguje učení';
  static String onboarding2Desc(String lang) => lang == 'sk'
      ? 'Využívame metódu kartičiek a rozloženého opakovania (SRS). Aplikácia ti pripomenie slovíčka práve vtedy, keď si ich potrebuješ zopakovať, aby si si ich zapamätal navždy.'
      : 'Využíváme metodu kartiček a rozloženého opakování (SRS). Aplikace ti připomene slovíčka právě tehdy, když si je potřebuješ zopakovat, aby sis je zapamatoval navždy.';

  static String onboarding3Title(String lang) => lang == 'sk' ? 'Prepis a výslovnosť' : 'Přepis a výslovnost';
  static String onboarding3Desc(String lang) => lang == 'sk'
      ? 'Thajský prepis je robený prakticky pre Slovákov, nie akademicky. Cieľom je, aby si sa vedel v Thajsku reálne dohovoriť. Klikni na reproduktor a vypočuj si thajskú výslovnosť.'
      : 'Thajský přepis je dělaný prakticky pro Čechy, ne akademicky. Cílem je, abys se věděl v Thajsku reálně domluvit. Klikni na reproduktor a poslechni si thajskou výslovnost.';

  static String onboarding4Title(String lang) => lang == 'sk' ? 'Kapitoly a témy' : 'Kapitoly a témata';
  static String onboarding4Desc(String lang) => lang == 'sk'
      ? 'Obsah je rozdelený do prehľadných kapitol. Môžeš si vybrať tie, ktoré ťa zaujímajú ako prvé. Samotné označovanie kapitol prebieha v hlavnom zozname.'
      : 'Obsah je rozdělen do přehledných kapitol. Můžeš si vybrat ty, které tě zajímají jako první. Samotné označování kapitol probíhá v hlavním seznamu.';

  static String nextButton(String lang) => lang == 'sk' ? 'Ďalej' : 'Dále';
  static String continueButton(String lang) => lang == 'sk' ? 'Pokračovať' : 'Pokračovat';
  static String backButton(String lang) => lang == 'sk' ? 'Späť' : 'Zpět';
  static String skipButton(String lang) => lang == 'sk' ? 'Preskočiť' : 'Přeskočit';
  static String startLearningButton(String lang) => lang == 'sk' ? 'Začať učiť sa' : 'Začít se učit';
  static String viewChaptersButton(String lang) => lang == 'sk' ? 'Pozrieť kapitoly' : 'Prohlédnout kapitoly';

  static String onboardingExampleMeaning(String lang) => lang == 'sk' ? 'Ahoj / Dobrý deň' : 'Ahoj / Dobrý den';

  // Games & Adventure
  static String victoryGoodJob(String lang) => lang == 'sk' ? 'Skvelá práca!' : 'Skvělá práce!';
  static String victorySubtext(String lang) => lang == 'sk' ? 'Pozri sa, čo si sa dnes naučil' : 'Podívej se, co ses dnes naučil';
  static String newWordHeader(String lang) => lang == 'sk' ? 'Nové slovo! Ťukni pre prehratie' : 'Nové slovo! Klepni pro přehrání';
  static String howToWrite(String lang) => lang == 'sk' ? 'Ako sa píše:' : 'Jak se píše:';
  static String continueJourney(String lang) => lang == 'sk' ? 'Pokračovať v ceste' : 'Pokračovat v cestě';
  static String practicedWordsCount(String lang, int count, int total) =>
      lang == 'sk' ? '$count/$total precvičené' : '$count/$total procvičeno';
}
