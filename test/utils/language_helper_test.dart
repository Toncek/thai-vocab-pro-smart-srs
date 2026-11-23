import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/utils/language_helper.dart';

void main() {
  group('AppTexts Onboarding', () {
    test('onboarding texts for sk', () {
      const lang = 'sk';
      expect(AppTexts.onboarding1Title(lang), 'Vitaj v Thajčine');
      expect(AppTexts.onboarding1Desc(lang), contains('Slovákov a Čechov'));
      expect(AppTexts.nextButton(lang), 'Ďalej');
      expect(AppTexts.onboardingExampleMeaning(lang), 'Ahoj / Dobrý deň');
    });

    test('onboarding texts for cs', () {
      const lang = 'cs';
      expect(AppTexts.onboarding1Title(lang), 'Vítej v Thajštině');
      expect(AppTexts.onboarding1Desc(lang), contains('Čechy a Slováky'));
      expect(AppTexts.nextButton(lang), 'Dále');
      expect(AppTexts.onboardingExampleMeaning(lang), 'Ahoj / Dobrý den');
    });

    test('onboarding choose language texts for sk, cs, en, and th', () {
      const expected = {
        'sk': (
          title: 'Predvolený jazyk',
          hint: 'Jazyk môžeš kedykoľvek zmeniť v nastaveniach.',
        ),
        'cs': (
          title: 'Výchozí jazyk',
          hint: 'Jazyk můžeš kdykoli změnit v nastavení.',
        ),
        'en': (
          title: 'Default language',
          hint: 'You can change the language anytime in Settings.',
        ),
        'th': (
          title: 'ภาษาเริ่มต้น',
          hint: 'คุณสามารถเปลี่ยนภาษาได้ทุกเมื่อในการตั้งค่า',
        ),
      };

      for (final entry in expected.entries) {
        final lang = entry.key;
        expect(AppTexts.onboardingChooseLanguage(lang), entry.value.title);
        expect(AppTexts.onboardingChooseLanguageHint(lang), entry.value.hint);
      }
    });
  });
}
