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
  });
}
