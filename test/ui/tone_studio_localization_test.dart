import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/ui/screens/tone_studio_screen.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/utils/language_helper.dart';

class _TestLanguageNotifier extends LanguageNotifier {
  final String _initialLang;
  _TestLanguageNotifier(this._initialLang);

  @override
  String build() => _initialLang;
}

void main() {
  Widget buildTestApp({String lang = 'sk'}) {
    return ProviderScope(
      overrides: [
        languageProvider.overrideWith(() => _TestLanguageNotifier(lang)),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const ToneStudioScreen(),
      ),
    );
  }

  group('TASK-015: ToneStudioScreen small viewport regression & localization', () {
    testWidgets('renders without overflow on small viewport (360x640) with scrollable tabs',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildTestApp(lang: 'sk'));
      await tester.pumpAndSettle();

      // Check TabBar properties
      final tabBarFinder = find.byType(TabBar);
      expect(tabBarFinder, findsOneWidget);
      final TabBar tabBar = tester.widget(tabBarFinder);
      expect(tabBar.isScrollable, isTrue);
      expect(tabBar.tabAlignment, TabAlignment.start);

      // Verify no RenderFlex overflow
      expect(tester.takeException(), isNull);

      // Verify default Slovak tabs & title
      expect(find.text(AppTexts.toneStudioTitle('sk')), findsOneWidget);
      expect(find.text(AppTexts.toneStudioTabCalculator('sk')), findsOneWidget);
      expect(find.text(AppTexts.toneStudioTabMatrix('sk')), findsOneWidget);
      expect(find.text(AppTexts.toneStudioTabPractice('sk')), findsOneWidget);
    });

    testWidgets('renders localized Czech text correctly', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildTestApp(lang: 'cz'));
      await tester.pumpAndSettle();

      expect(find.text('Tóny a pravidla'), findsOneWidget);
      expect(find.text('Kalkulačka'), findsOneWidget);
      expect(find.text('Matice pravidel'), findsOneWidget);
      expect(find.text('Cvičení tónů'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders localized English text correctly', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildTestApp(lang: 'en'));
      await tester.pumpAndSettle();

      expect(find.text('Tones & Rules'), findsOneWidget);
      expect(find.text('Calculator'), findsOneWidget);
      expect(find.text('Rule Matrix'), findsOneWidget);
      expect(find.text('Tone Practice'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('can switch to rule matrix tab on small viewport without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildTestApp(lang: 'sk'));
      await tester.pumpAndSettle();

      // Tap tab 2 (Matica pravidiel)
      await tester.ensureVisible(find.text(AppTexts.toneStudioTabMatrix('sk')));
      await tester.tap(find.text(AppTexts.toneStudioTabMatrix('sk')));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });

  group('TASK-015: AppTexts helper localization tests', () {
    test('Tone Studio score text formats cleanly', () {
      expect(AppTexts.toneStudioScore('sk', 3, 3), 'Výsledok: 3 / 3 správne!');
      expect(AppTexts.toneStudioScore('cz', 2, 3), 'Výsledek: 2 / 3 správně!');
      expect(AppTexts.toneStudioScore('en', 3, 3), 'Result: 3 / 3 correct!');
    });

    test('Dialogue Runner localized headers match expected strings', () {
      expect(AppTexts.dialogueContext('sk'), 'Kontext dialógu');
      expect(AppTexts.dialogueContext('cz'), 'Kontext dialogu');
      expect(AppTexts.dialogueContext('en'), 'Dialogue context');

      expect(AppTexts.dialogueSelectAnswer('sk'), 'Vyberte vhodnú odpoveď:');
      expect(AppTexts.dialogueSelectAnswer('cz'), 'Vyberte vhodnou odpověď:');
      expect(AppTexts.dialogueSelectAnswer('en'), 'Select the appropriate answer:');
    });

    test('Adventure map strings match expected locales', () {
      expect(AppTexts.mapJournalTooltip('sk'), 'Denník');
      expect(AppTexts.mapJournalTooltip('cz'), 'Deník');
      expect(AppTexts.mapJournalTooltip('en'), 'Journal');

      expect(AppTexts.close('sk'), 'Zavrieť');
      expect(AppTexts.close('cz'), 'Zavřít');
      expect(AppTexts.close('en'), 'Close');

      expect(
        AppTexts.mapMascotGreeting('sk'),
        'Kam skočíme dnes? Vyber si políčko!',
      );
      expect(
        AppTexts.mapMascotGreeting('en'),
        'Where should we jump today? Pick a spot!',
      );

      expect(
        AppTexts.mapPracticeWordPrompt('sk', 'น้ำ'),
        'Máš slovo na precvičenie: น้ำ',
      );
      expect(
        AppTexts.mapPracticeWordPrompt('cz', 'น้ำ'),
        'Máš slovo na procvičení: น้ำ',
      );
      expect(
        AppTexts.mapPracticeWordPrompt('en', 'น้ำ'),
        'You have a word to practice: น้ำ',
      );

      expect(AppTexts.mapError('sk', 'Chyba servera'), 'Chyba: Chyba servera');
      expect(AppTexts.mapError('en', 'Server error'), 'Error: Server error');
    });

    test('About screen Thai voice test strings match expected locales', () {
      expect(AppTexts.testThaiVoice('sk'), 'Otestovať thajský hlas');
      expect(AppTexts.testThaiVoice('cz'), 'Otestovat thajský hlas');
      expect(AppTexts.testThaiVoice('en'), 'Test Thai voice');

      expect(AppTexts.voiceTested('sk'), 'Hlas otestovaný!');
      expect(AppTexts.voiceTested('cz'), 'Hlas otestován!');
      expect(AppTexts.voiceTested('en'), 'Voice tested!');
    });
  });
}
