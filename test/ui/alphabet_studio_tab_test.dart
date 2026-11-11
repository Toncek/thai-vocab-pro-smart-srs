import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/ui/screens/tabs/alphabet_studio_tab.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';
import 'package:thajcina/data/models/script_element.dart';

class MockVocabRepository implements VocabRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;

  @override
  Future<List<Word>> searchWords(String query) async {
    return [];
  }

  @override
  Future<Map<String, ScriptProgressData>> getAllScriptProgress() async {
    return {};
  }

  @override
  Future<void> recordScriptReadingPractice(String charId, {required bool isCorrect, DateTime? now}) async {}

  @override
  Future<void> recordScriptWritingPractice(String charId, {required bool isCorrect, DateTime? now}) async {}
}

void main() {
  testWidgets('AlphabetStudioTabWidget renders correctly with models',
      (WidgetTester tester) async {
    final mockCurriculum = ScriptCurriculum(
      consonants: [
        ScriptConsonant(
          char: 'ก',
          name: 'ก ไก่ (ko kai)',
          meaning: '',
          consonantClass: 'stredná',
          initial: 'k',
          finalSound: '-k',
          hint: 'tvrdé k',
          explanation: '',
          freq: 1,
        )
      ],
      vowels: [
        ScriptVowel(
          char: 'ะ',
          name: 'Sára a',
          type: 'vowel',
          transcription: 'a',
          explanation: 'krátke a',
          freq: 1,
        )
      ],
      scriptModules: [],
    );

    final mockRepo = MockVocabRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          scriptModulesProvider.overrideWith((ref) => mockCurriculum),
          vocabRepositoryProvider.overrideWith((ref) => mockRepo),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: AlphabetStudioTabWidget()),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Spoluhlásky (44)'), findsOneWidget);
    expect(find.text('Samohlásky (32)'), findsOneWidget);
    
    // Check consonant is rendered
    expect(find.text('ก'), findsOneWidget);
    
    // Tap on consonant
    await tester.tap(find.text('ก'));
    await tester.pumpAndSettle();
    
    expect(find.text('ก ไก่ (ko kai)'), findsOneWidget);
    
    // Dismiss bottom sheet
    await tester.ensureVisible(find.text('Pokračovať'));
    await tester.tap(find.text('Pokračovať'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    // Tap second tab
    await tester.tap(find.text('Samohlásky (32)'));
    await tester.pumpAndSettle();
    
    // Check vowel is rendered
    expect(find.text('ะ'), findsOneWidget);
  });
}
