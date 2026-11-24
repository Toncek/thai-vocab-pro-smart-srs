import 'dart:convert';
import 'dart:io';
import 'dart:ui';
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
        'WorldSceneryPainter renders distinct palettes for light and dark modes across all 8 biomes',
        () {
      const expectedBiomes = {
        'river_city',
        'learning_house',
        'chiang_mai_home',
        'city_rhythm',
        'southbound_detour',
        'coastal_nature',
        'life_on_move',
        'thai_atlas',
      };
      expect(WorldSceneryPainter.supportedBiomeIds, equals(expectedBiomes));

      final lightPalettes = <String>{};
      final darkPalettes = <String>{};

      for (final biomeId in WorldSceneryPainter.supportedBiomeIds) {
        final lightColors =
            WorldSceneryPainter.paletteForBiome(biomeId, isDark: false);
        final darkColors =
            WorldSceneryPainter.paletteForBiome(biomeId, isDark: true);

        expect(lightColors.length, greaterThanOrEqualTo(2));
        expect(darkColors.length, greaterThanOrEqualTo(2));
        expect(lightColors, isNot(equals(darkColors)),
            reason: 'Biome $biomeId light and dark palettes must differ');

        final lightKey = lightColors.map((c) => c.toARGB32()).join(',');
        final darkKey = darkColors.map((c) => c.toARGB32()).join(',');

        expect(lightPalettes.add(lightKey), isTrue,
            reason: 'Biome $biomeId light palette must be distinct');
        expect(darkPalettes.add(darkKey), isTrue,
            reason: 'Biome $biomeId dark palette must be distinct');
      }

      expect(lightPalettes.length, equals(8));
      expect(darkPalettes.length, equals(8));

      final painterLight = WorldSceneryPainter(
          chapterId: 1, biomeId: 'river_city', isDark: false);
      final painterDark = WorldSceneryPainter(
          chapterId: 1, biomeId: 'river_city', isDark: true);

      expect(painterLight.isDark, isFalse);
      expect(painterDark.isDark, isTrue);
      expect(painterLight.shouldRepaint(painterDark), isTrue);
    });

    test(
        'All 8 biomes validate cleanly with bundled assets and renderMode asset',
        () {
      final biomes = storyRepo.biomes;
      expect(biomes.length, equals(8));
      expect(WorldSceneryPainter.supportedBiomeIds.length, equals(8));

      for (final biome in biomes) {
        expect(biome.renderMode, equals('asset'));
        expect(biome.backgroundAsset,
            equals('assets/story/biomes/${biome.id}.webp'));
        expect(File(biome.backgroundAsset).existsSync(), isTrue,
            reason: 'Biome asset ${biome.backgroundAsset} should exist on disk');
        expect(WorldSceneryPainter.supportedBiomeIds.contains(biome.id), isTrue,
            reason: 'Biome ${biome.id} should be in supportedBiomeIds');
        expect(
            WorldSceneryPainter.supportedBiomeIds.contains(biome.paletteToken),
            isTrue,
            reason:
                'Biome paletteToken ${biome.paletteToken} should be supported');
      }

      final validationErrors = storyRepo.validate();
      expect(validationErrors, isEmpty,
          reason: 'Biomes in assets/story_curriculum.json must validate cleanly');

      for (final act in storyRepo.acts) {
        final biome = storyRepo.getBiomeById(act.biomeId);
        expect(biome, isNotNull,
            reason: 'Act ${act.id} must resolve to a valid biome');
        expect(
            WorldSceneryPainter.supportedBiomeIds.contains(biome!.paletteToken),
            isTrue);
      }
    });

    test(
        'StoryContentRepository.validate() catches unknown procedural biome IDs and unbundled assets',
        () async {
      final baseJson = File('assets/story_curriculum.json').readAsStringSync();
      final baseMap = jsonDecode(baseJson) as Map<String, dynamic>;

      // 1. Unknown procedural biome ID / palette token
      final badBiomeMap = Map<String, dynamic>.from(baseMap);
      badBiomeMap['biomes'] = [
        ...baseMap['biomes'],
        {
          'id': 'cyber_space',
          'paletteToken': 'cyber_space',
          'renderMode': 'procedural',
          'backgroundAsset': '',
        }
      ];
      final repoBadBiome = StoryContentRepository();
      await repoBadBiome.load(jsonString: jsonEncode(badBiomeMap));
      final errorsBadBiome = repoBadBiome.validate();
      expect(
          errorsBadBiome.any((e) =>
              e.contains('cyber_space') &&
              (e.contains('paletteToken') || e.contains('biome ID'))),
          isTrue,
          reason: 'Should reject unknown procedural biome');

      // 2. Procedural biome referencing background asset
      final danglingMap = Map<String, dynamic>.from(baseMap);
      danglingMap['biomes'] = [
        {
          'id': 'river_city',
          'paletteToken': 'river_city',
          'renderMode': 'procedural',
          'backgroundAsset': 'assets/story/biomes/river_city.webp',
        }
      ];
      final repoDangling = StoryContentRepository();
      await repoDangling.load(jsonString: jsonEncode(danglingMap));
      final errorsDangling = repoDangling.validate();
      expect(
          errorsDangling.any((e) => e.contains('unbundled background asset')),
          isTrue,
          reason: 'Should reject procedural biome with backgroundAsset');

      // 3. Asset biome referencing unbundled background asset
      final missingAssetMap = Map<String, dynamic>.from(baseMap);
      missingAssetMap['biomes'] = [
        {
          'id': 'river_city',
          'paletteToken': 'river_city',
          'renderMode': 'asset',
          'backgroundAsset': 'assets/story/biomes/missing_biome.webp',
        }
      ];
      final repoMissingAsset = StoryContentRepository();
      await repoMissingAsset.load(jsonString: jsonEncode(missingAssetMap));
      final errorsMissingAsset = repoMissingAsset.validate();
      expect(
          errorsMissingAsset
              .any((e) => e.contains('unbundled background asset')),
          isTrue,
          reason: 'Should reject asset biome with unbundled backgroundAsset');

      // 4. Act referencing missing biome
      final missingBiomeMap = Map<String, dynamic>.from(baseMap);
      final actsList = List<Map<String, dynamic>>.from((baseMap['acts'] as List)
          .map((a) => Map<String, dynamic>.from(a as Map)));
      actsList[0]['biomeId'] = 'ghost_biome';
      missingBiomeMap['acts'] = actsList;
      final repoMissing = StoryContentRepository();
      await repoMissing.load(jsonString: jsonEncode(missingBiomeMap));
      final errorsMissing = repoMissing.validate();
      expect(
          errorsMissing
              .any((e) => e.contains('references missing biome ghost_biome')),
          isTrue,
          reason: 'Should reject act referencing non-existent biome');
    });

    test(
        'WorldSceneryPainter paints on Canvas without errors across biomes and fallback chapters',
        () {
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder);
      const size = Size(320, 180);

      for (final biomeId in WorldSceneryPainter.supportedBiomeIds) {
        final painterLight =
            WorldSceneryPainter(chapterId: 1, biomeId: biomeId, isDark: false);
        painterLight.paint(canvas, size);

        final painterDark =
            WorldSceneryPainter(chapterId: 1, biomeId: biomeId, isDark: true);
        painterDark.paint(canvas, size);
      }

      // Test fallback resolution across Acts I..VIII
      for (int act = 1; act <= 8; act++) {
        final chapterId = (act - 1) * 10 + 1;
        final fallbackPainter =
            WorldSceneryPainter(chapterId: chapterId, biomeId: null);
        fallbackPainter.paint(canvas, size);
      }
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

    testWidgets(
        'AdventureMapTabWidget renders cleanly across Acts I-VIII with procedural biomes',
        (tester) async {
      // Representative chapters covering all 8 acts (Acts I-VIII)
      final repChapterIds = [1, 11, 21, 31, 41, 51, 61, 71];
      final mockChapters = repChapterIds
          .map(
            (id) => ChapterWithStats(
              chapter: Chapter(id: id, name: 'Kapitola $id', orderIndex: id - 1),
              newCount: 0,
              learningCount: 0,
              learnedCount: 0,
              dueCount: 0,
              totalCount: 5,
            ),
          )
          .toList();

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

      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Akt 1'), findsOneWidget);

      final foundActs = <String>{'Akt 1'};
      for (int step = 0; step < 12; step++) {
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
        await tester.pump(const Duration(milliseconds: 300));

        for (int actNum = 2; actNum <= 8; actNum++) {
          final actText = 'Akt $actNum';
          if (find.text(actText).evaluate().isNotEmpty) {
            foundActs.add(actText);
          }
        }
      }

      // Verify all Acts 1..8 were rendered cleanly
      for (int actNum = 1; actNum <= 8; actNum++) {
        expect(foundActs.contains('Akt $actNum'), isTrue,
            reason: 'Akt $actNum should have been rendered during scroll');
      }

      expect(tester.takeException(), isNull);
    });
  });
}
