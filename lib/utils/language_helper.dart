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
  static String paywallTitle(String lang) => lang == 'sk' ? 'Pokračuj ďalej v thajčine' : 'Pokračuj dál v thajštině';
  static String paywallSubheader(String lang) => lang == 'sk'
      ? '8 kapitol máš zadarmo. Odomkni ďalší obsah podľa toho, ako hlboko chceš ísť.'
      : '8 kapitol máš zdarma. Odemkni další obsah podle toho, jak hluboko chceš jít.';

  static String coreTitle(String lang) => 'Core';
  static String coreChapters(String lang) => lang == 'sk' ? 'Kapitoly 9–30' : 'Kapitoly 9–30';
  static String coreBullet1(String lang) => 'Pevný základ';
  static String coreBullet2(String lang) => lang == 'sk' ? '22 kapitol navyše' : '22 kapitol navíc';
  static String coreBullet3(String lang) => 'Smart SRS bez limitu';
  static String coreCTA(String lang) => lang == 'sk' ? 'Kúpiť Core' : 'Koupit Core';

  static String premiumTitle(String lang) => 'Full Premium';
  static String premiumChapters(String lang) => lang == 'sk' ? 'Kapitoly 9–80' : 'Kapitoly 9–80';
  static String premiumBullet1(String lang) => 'Celý kurz';
  static String premiumBullet2(String lang) => lang == 'sk' ? '72 kapitol' : '72 kapitol';
  static String premiumBullet3(String lang) => lang == 'sk' ? 'Všetok budúci obsah' : 'Veškerý budoucí obsah';
  static String premiumBullet4(String lang) => lang == 'sk' ? 'Najlepšia hodnota' : 'Nejlepší hodnota';
  static String premiumCTA(String lang) => lang == 'sk' ? 'Kúpiť Full Premium' : 'Koupit Full Premium';

  static String recommendedBadge(String lang) => lang == 'sk' ? 'Odporúčané' : 'Doporučeno';
  static String restorePurchase(String lang) => lang == 'sk' ? 'Už si kúpil? Obnoviť nákup' : 'Už jsi koupil? Obnovit nákup';
  static String paywallFooter(String lang) => lang == 'sk'
      ? 'Jednorazová platba · Bez predplatného · Bez skrytých poplatkov'
      : 'Jednorázová platba · Bez předplatného · Bez skrytých poplatků';
}
