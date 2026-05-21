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

  static String learningHeader(String lang) => lang == 'sk' ? 'Učenie' : 'Učení';
}
