import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/chapter_with_stats.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/ui/screens/tabs/adventure_map_tab.dart';
import 'package:thajcina/ui/screens/game_lesson_screen.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';
import 'package:thajcina/ui/widgets/word_bottom_sheet.dart';
import 'package:thajcina/utils/language_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('AdventureMapTabWidget renders correctly when loading',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          homeChaptersProvider.overrideWith((ref) => Stream.value([])),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: AdventureMapTabWidget()),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text(AppTexts.noLessonsFound('sk')), findsOneWidget);
  });

  testWidgets(
      'AdventureMapTabWidget renders dynamic crowns and quick-jump button',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'completed_adventure_nodes': ['chapter_1_node_0', 'chapter_1_node_1'],
    });

    final mockChapter = ChapterWithStats(
      chapter: const Chapter(id: 1, name: 'Test Chapter', orderIndex: 1),
      newCount: 0,
      learningCount: 0,
      learnedCount: 0,
      dueCount: 0,
      totalCount: 10,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          homeChaptersProvider
              .overrideWith((ref) => Stream.value([mockChapter])),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: AdventureMapTabWidget()),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // Check for the completed nodes count in the header (2 nodes completed).
    expect(find.text('2'), findsWidgets);

    // Verify quick jump button is present
    expect(find.text('Pokračovať v ceste'), findsOneWidget);

    // Verify the floating action button can be tapped
    await tester.tap(find.text('Pokračovať v ceste'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(GameLessonScreen), findsOneWidget);
  });

  testWidgets(
      'Stepping stone node 0 and chapter header tap launches GameLessonScreen',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'completed_adventure_nodes': <String>[],
    });

    final mockChapter = ChapterWithStats(
      chapter: const Chapter(id: 1, name: 'Test Chapter', orderIndex: 1),
      newCount: 0,
      learningCount: 0,
      learnedCount: 0,
      dueCount: 0,
      totalCount: 10,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          homeChaptersProvider
              .overrideWith((ref) => Stream.value([mockChapter])),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: AdventureMapTabWidget()),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // Tap on the chapter badge play button
    final chapterBadgeFinder = find.text('1. Test Chapter');
    expect(chapterBadgeFinder, findsOneWidget);
    await tester.tap(chapterBadgeFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(GameLessonScreen), findsOneWidget);

    // Pop back to map via close button
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(GameLessonScreen), findsNothing);

    // Tap on node 0 stepping stone directly
    final node0Finder = find.text(AppTexts.node1('sk'));
    expect(node0Finder, findsOneWidget);
    await tester.tap(node0Finder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(GameLessonScreen), findsOneWidget);
  });

  testWidgets(
      'AdventureMapTabWidget renders WindingPathPainter and KamzikMascotWidget with badge',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    final mockChapter = ChapterWithStats(
      chapter: const Chapter(id: 1, name: 'Test Chapter', orderIndex: 1),
      newCount: 0,
      learningCount: 0,
      learnedCount: 0,
      dueCount: 0,
      totalCount: 10,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          homeChaptersProvider
              .overrideWith((ref) => Stream.value([mockChapter])),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: AdventureMapTabWidget()),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // Verify CustomPaint is present in the hierarchy for winding path
    expect(find.byType(CustomPaint), findsWidgets);

    // Check Kamzik mascot has its text
    expect(find.text('Kam skočíme dnes? Vyber si políčko!'), findsOneWidget);
  });

  testWidgets('WordBottomSheet rendering logic for Slovak',
      (WidgetTester tester) async {
    final mockWord = Word(
      id: 1,
      chapterId: 1,
      th: 'sabaidee',
      cz: 'ahoj_cz',
      sk: 'ahoj_sk',
      czph: 'sabaidee czph',
      skph: 'sabaidee skph',
      en: '',
    );

    SharedPreferences.setMockInitialValues({'language_preference': 'sk'});

    // Using localized ProviderScope mock for SK
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Consumer(builder: (context, ref, child) {
              return ElevatedButton(
                onPressed: () => WordBottomSheet.show(context, ref, mockWord),
                child: const Text('Show'),
              );
            }),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Show'));
    await tester.pumpAndSettle();

    // SK shouldn't have CZ translation visible
    expect(find.text('ahoj_sk'), findsOneWidget); // SK text is present
    expect(find.text('ahoj_cz'), findsNothing); // CZ text is absent
    // SK phonetics should be visible, NOT CZ
    expect(find.text('sabaidee skph'), findsOneWidget);
    expect(find.text('sabaidee czph'), findsNothing);
  });
}
