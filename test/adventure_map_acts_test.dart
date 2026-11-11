import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/chapter_with_stats.dart';
import 'package:thajcina/data/repositories/story_content_repository.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/models/access_tier.dart';
import 'package:thajcina/services/chapter_access_service.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/story_service.dart';
import 'package:thajcina/ui/screens/tabs/adventure_map_tab.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';
import 'package:thajcina/ui/widgets/world_scenery_painter.dart';

class TestLanguageNotifier extends LanguageNotifier {
  final String _initial;
  TestLanguageNotifier(this._initial);

  @override
  String build() => _initial;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late StoryContentRepository storyRepo;
  late StoryService storyService;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'completed_adventure_nodes': [
        'chapter_1_node_0',
        'chapter_1_node_1',
        'chapter_1_node_2',
        'chapter_2_node_0',
      ],
    });

    db = AppDatabase.forTesting(NativeDatabase.memory());
    storyRepo = StoryContentRepository();
    final jsonString = File('assets/story_curriculum.json').readAsStringSync();
    await storyRepo.load(jsonString: jsonString);
    storyService = StoryService(db, storyRepo);
  });

  tearDown(() async {
    await db.close();
  });

  group('T08: Act Mapping & Biome Scenery', () {
    test('All 80 chapters map to exactly one of the 8 acts', () {
      final acts = storyRepo.acts;
      expect(acts.length, equals(8));

      final mappedChapters = <int>{};
      for (final act in acts) {
        expect(act.chapterIds.isNotEmpty, isTrue);
        for (final ch in act.chapterIds) {
          final isNew = mappedChapters.add(ch);
          expect(isNew, isTrue,
              reason: 'Chapter $ch mapped more than once across acts');
        }
      }

      expect(mappedChapters.length, equals(80));
      for (int i = 1; i <= 80; i++) {
        expect(mappedChapters.contains(i), isTrue,
            reason: 'Chapter $i is missing from acts');
      }
    });

    test(
        'WorldSceneryPainter renders distinct palettes for light and dark modes',
        () {
      final painterLight = WorldSceneryPainter(
          chapterId: 1, biomeId: 'river_city', isDark: false);
      final painterDark = WorldSceneryPainter(
          chapterId: 1, biomeId: 'river_city', isDark: true);

      expect(painterLight.isDark, isFalse);
      expect(painterDark.isDark, isTrue);
      expect(painterLight.shouldRepaint(painterDark), isTrue);
    });
  });

  group('T08: SharedPreferences to StoryProgress Migration', () {
    test('Migrates existing completedAdventureNodes safely into StoryProgress',
        () async {
      final migratedCount = await storyService.migrateLegacyCompletedNodes();
      expect(migratedCount, equals(4));

      final p1_0 = await storyService.getStoryProgress(1, 0);
      expect(p1_0, isNotNull);
      expect(p1_0!.status, equals('completed'));

      final p1_1 = await storyService.getStoryProgress(1, 1);
      expect(p1_1?.status, equals('completed'));

      final p2_0 = await storyService.getStoryProgress(2, 0);
      expect(p2_0?.status, equals('completed'));

      // Node not in legacy list should remain null / uncompleted
      final p2_1 = await storyService.getStoryProgress(2, 1);
      expect(p2_1, isNull);

      // Re-running migration is idempotent
      final secondRun = await storyService.migrateLegacyCompletedNodes();
      expect(secondRun, equals(0));
    });
  });

  group('T08: NPC Affinity Bounds & Idempotency', () {
    test('Affinity deltas are clamped between 0 and 100 with stages', () async {
      final score1 = await storyService.applyAffinityDelta('mali', 40);
      expect(score1, equals(40));

      final score2 = await storyService.applyAffinityDelta('mali', 70);
      expect(score2, equals(100)); // clamped at 100

      final score3 = await storyService.applyAffinityDelta('mali', -150);
      expect(score3, equals(0)); // clamped at 0
    });
  });

  group('T08: ChapterAccessService Entitlements', () {
    test(
        'Can access representative chapters 1, 10, 20, 50, 80 as 100% free offline',
        () {
      final access = ChapterAccessService(AccessTier.free);
      for (final ch in [1, 10, 20, 50, 80]) {
        expect(access.canAccess(ch, AccessTier.free), isTrue);
        expect(access.getTierForChapter(ch), equals(AccessTier.free));
      }
    });
  });

  group('T08: AdventureMapTabWidget UI Integration', () {
    testWidgets('Renders Act regions and chapter nodes', (tester) async {
      final mockChapters = List.generate(
        10,
        (i) => ChapterWithStats(
          chapter: Chapter(id: i + 1, name: 'Kapitola ${i + 1}', orderIndex: i),
          newCount: 0,
          learningCount: 0,
          learnedCount: 0,
          dueCount: 0,
          totalCount: 5,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            storyContentRepositoryProvider.overrideWithValue(storyRepo),
            storyServiceProvider.overrideWithValue(storyService),
            homeChaptersProvider
                .overrideWith((ref) => Stream.value(mockChapters)),
            languageProvider.overrideWith(() => TestLanguageNotifier('sk')),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(body: AdventureMapTabWidget()),
          ),
        ),
      );

      // Pump to render
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      // Header title
      expect(find.text('🇹🇭 Thajčina'), findsOneWidget);

      // Act 1 banner should be rendered
      expect(find.text('Akt 1'), findsOneWidget);

      // Chapter 1 card should be rendered
      expect(find.text('1. Kapitola 1'), findsOneWidget);

      // Floating action button for resume journey
      expect(find.text('Pokračovať v ceste'), findsOneWidget);
    });
  });
}
