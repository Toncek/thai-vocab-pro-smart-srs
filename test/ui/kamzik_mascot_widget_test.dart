import 'dart:io';
import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/story_content_repository.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/story_service.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/widgets/games/multi_turn_dialogue_runner.dart';
import 'package:thajcina/ui/widgets/kamzik_mascot_widget.dart';
import 'package:thajcina/ui/widgets/travel_journal_sheet.dart';
import 'package:thajcina/utils/language_helper.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('KamzikMascotWidget & Mascot Integration Tests', () {
    testWidgets(
        'all 8 MascotState values map to assets/mascot/*.png with Image.color == null in light and dark themes',
        (tester) async {
      final expectedAssets = <MascotState, String>{
        MascotState.idle: 'assets/mascot/idle.png',
        MascotState.talking: 'assets/mascot/talking.png',
        MascotState.thinking: 'assets/mascot/thinking.png',
        MascotState.jumping: 'assets/mascot/talking.png',
        MascotState.bow: 'assets/mascot/bow.png',
        MascotState.celebration: 'assets/mascot/rare.png',
        MascotState.mistake: 'assets/mascot/mistake.png',
        MascotState.sleeping: 'assets/mascot/sleeping.png',
      };

      for (final isDark in [false, true]) {
        for (final showBadge in [true, false]) {
          for (final entry in expectedAssets.entries) {
            await tester.pumpWidget(
              MaterialApp(
                theme: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
                home: Scaffold(
                  body: Center(
                    child: KamzikMascotWidget(
                      key: ValueKey('${isDark}_${showBadge}_${entry.key.name}'),
                      state: entry.key,
                      showBadge: showBadge,
                    ),
                  ),
                ),
              ),
            );
            await tester.pump();

            final imageWidget = tester.widget<Image>(find.byType(Image));
            final assetImage = imageWidget.image as AssetImage;
            expect(
              assetImage.assetName,
              equals(entry.value),
              reason:
                  'State ${entry.key} (isDark=$isDark, showBadge=$showBadge) should map to ${entry.value}',
            );
            expect(
              imageWidget.color,
              isNull,
              reason:
                  'Image.color must be null for ${entry.key} so PNG colors are preserved',
            );
          }
        }
      }
    });

    testWidgets('idle cycles idle.png -> blink.png -> idle.png',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: Center(
              child: KamzikMascotWidget(state: MascotState.idle),
            ),
          ),
        ),
      );
      await tester.pump();

      String currentAsset() {
        final image = tester.widget<Image>(find.byType(Image));
        return (image.image as AssetImage).assetName;
      }

      // Initial forward cycle (_breathCycle = 0)
      expect(currentAsset(), equals('assets/mascot/idle.png'));

      // Advance past 2000ms so _idleController reverses (_breathCycle becomes 1) and value > 0.88
      await tester.pump(const Duration(milliseconds: 2050));
      expect(currentAsset(), equals('assets/mascot/blink.png'));

      // Advance so _idleController.value drops below 0.88
      await tester.pump(const Duration(milliseconds: 400));
      expect(currentAsset(), equals('assets/mascot/idle.png'));
    });

    testWidgets(
        'MultiTurnDialogueRunner question card switches Kamzík state thinking -> mistake / celebration',
        (tester) async {
      final repo = StoryContentRepository();
      final jsonString =
          File('assets/story_curriculum.json').readAsStringSync();
      await repo.load(jsonString: jsonString);
      final scene = repo.scenes.first;

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final storyService = StoryService(db, repo);

      try {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              storyContentRepositoryProvider.overrideWithValue(repo),
              storyServiceProvider.overrideWithValue(storyService),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: Scaffold(
                body: SingleChildScrollView(
                  child: MultiTurnDialogueRunner(
                    scene: scene,
                    chapterId: 1,
                    nodeIndex: 0,
                    onAnswer: (_) {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Step 0 -> Step 1 -> Question card
        await tester.tap(find.widgetWithText(
            ElevatedButton, AppTexts.continueButton('sk')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        await tester.tap(find.widgetWithText(
            ElevatedButton, AppTexts.continueButton('sk')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        final questionMascotFinder = find.descendant(
          of: find.byType(Card),
          matching: find.byType(KamzikMascotWidget),
        );
        expect(questionMascotFinder, findsOneWidget);
        expect(
          tester.widget<KamzikMascotWidget>(questionMascotFinder).state,
          equals(MascotState.thinking),
        );

        // Select wrong choice (ch01_q01_b)
        final wrongChoiceFinder = find.text('ลาก่อนครับ');
        await tester.ensureVisible(wrongChoiceFinder);
        await tester.tap(wrongChoiceFinder);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(
          tester.widget<KamzikMascotWidget>(questionMascotFinder).state,
          equals(MascotState.mistake),
        );

        // Retry -> back to thinking
        final retryFinder =
            find.widgetWithText(OutlinedButton, AppTexts.tryAgain('sk'));
        await tester.ensureVisible(retryFinder);
        await tester.tap(retryFinder);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(
          tester.widget<KamzikMascotWidget>(questionMascotFinder).state,
          equals(MascotState.thinking),
        );

        // Select right choice (ch01_q01_a)
        final rightChoiceFinder = find.text('ขอบคุณครับ');
        await tester.ensureVisible(rightChoiceFinder);
        await tester.tap(rightChoiceFinder);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(
          tester.widget<KamzikMascotWidget>(questionMascotFinder).state,
          equals(MascotState.celebration),
        );
      } finally {
        await db.close();
      }
    });

    testWidgets(
        'TravelJournalSheet renders 7 unlocked entries at 360x640 without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = StoryContentRepository();
      final jsonString =
          File('assets/story_curriculum.json').readAsStringSync();
      await repo.load(jsonString: jsonString);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.batch((batch) {
        batch.insertAll(
          db.chapters,
          List.generate(
            80,
            (i) => ChaptersCompanion.insert(
              id: Value(i + 1),
              orderIndex: i,
              name: 'Chapter ${i + 1}',
            ),
          ),
        );
      });

      final now = DateTime.now();
      for (final artifact in repo.curriculum!.journalArtifacts.take(7)) {
        await db.into(db.storyJournalEntries).insert(
              StoryJournalEntriesCompanion.insert(
                artifactId: artifact.id,
                chapterId: artifact.chapterId,
                actId: artifact.actId,
                unlockedAt: now,
              ),
            );
      }

      final storyService = StoryService(db, repo);

      try {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              storyContentRepositoryProvider.overrideWithValue(repo),
              storyServiceProvider.overrideWithValue(storyService),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const Scaffold(
                body: TravelJournalSheet(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(
          find.text('7 / ${repo.curriculum!.journalArtifacts.length}'),
          findsOneWidget,
        );
        expect(find.byIcon(Icons.verified), findsWidgets);
      } finally {
        await db.close();
      }
    });
  });
}
