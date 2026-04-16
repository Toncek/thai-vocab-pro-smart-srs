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
}
