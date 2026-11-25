import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/story_content_repository.dart';
import 'package:thajcina/services/story_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late StoryContentRepository contentRepo;
  late StoryService storyService;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    contentRepo = StoryContentRepository();

    // Populate database with mock chapters 1..80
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

    final jsonString = File('assets/story_curriculum.json').readAsStringSync();
    await contentRepo.load(jsonString: jsonString);
    storyService = StoryService(db, contentRepo);
  });

  tearDown(() async {
    await db.close();
  });

  group('StoryContentRepository & Curriculum Data Integrity', () {
    test('Curriculum parses offline and meets curriculum scope requirements',
        () {
      final stopwatch = Stopwatch()..start();
      final curr = contentRepo.curriculum;
      stopwatch.stop();

      expect(curr, isNotNull);
      expect(contentRepo.isLoaded, isTrue);
      expect(contentRepo.acts.length, equals(8));
      expect(contentRepo.npcs.length, equals(9));
      expect(contentRepo.biomes.length, equals(8));
      expect(contentRepo.scenes.length, equals(320)); // 80 chapters * 4 nodes
      expect(contentRepo.populatedSceneCount, equals(320));
      expect(contentRepo.emptySceneCount, equals(0));

      // Parsing should be very fast (< 100ms)
      expect(stopwatch.elapsedMilliseconds, lessThan(100));
    });

    test(
        'All 80 live chapters are mapped across the 8 acts without gaps or duplicates',
        () {
      final expectedChapters = List.generate(80, (i) => i + 1).toSet();
      final validationErrors =
          contentRepo.validate(expectedChapterIds: expectedChapters);

      expect(validationErrors, isEmpty,
          reason:
              'Curriculum validation should find zero dangling references or chapter mapping errors');
    });

    test('All 9 canonical recurring NPCs exist and have valid properties', () {
      final expectedNpcIds = [
        'mali',
        'niran',
        'dao',
        'preecha',
        'kanya',
        'anong',
        'lek',
        'boonmee',
        'phra_arun',
      ];

      for (final id in expectedNpcIds) {
        final npc = contentRepo.getNpcById(id);
        expect(npc, isNotNull, reason: 'NPC $id should exist');
        expect(npc!.nameTh, isNotEmpty);
        expect(npc.displayName.cz, isNotEmpty);
        expect(npc.displayName.sk, isNotEmpty);
        expect(npc.portraitAsset, equals('assets/story/npcs/$id.webp'));
        expect(File(npc.portraitAsset).existsSync(), isTrue,
            reason: 'NPC portrait asset ${npc.portraitAsset} should exist on disk');
      }
    });

    test(
        'Chapter 1 multi-turn sample scene has full dialogue, choices, and artifact',
        () {
      final scene = contentRepo.getSceneForNode(1, 0);
      expect(scene, isNotNull);
      expect(scene!.chapterId, equals(1));
      expect(scene.nodeIndex, equals(0));
      expect(scene.openingLineIds, isNotEmpty);
      expect(scene.questionIds, isNotEmpty);
      expect(scene.journalArtifactId, isNotNull);

      final line = contentRepo.getDialogueLineById(scene.openingLineIds.first);
      expect(line, isNotNull);
      expect(line!.thai, isNotEmpty);
      expect(line.cz, isNotEmpty);
      expect(line.sk, isNotEmpty);

      final question = contentRepo.getQuestionById(scene.questionIds.first);
      expect(question, isNotNull);
      expect(question!.choiceIds.length, greaterThanOrEqualTo(2));
      expect(question.correctChoiceId, isNotEmpty);

      final artifact =
          contentRepo.getJournalArtifactById(scene.journalArtifactId!);
      expect(artifact, isNotNull);
      expect(artifact!.title.cz, isNotEmpty);
      expect(artifact.thaiContent, isNotEmpty);
    });

    test('Validator catches invalid NPC or Act references', () {
      final errors = contentRepo.validate();
      expect(errors, isEmpty);
    });
  });

  group('StoryService State Machine & Persistence', () {
    test('startOrResumeNode creates initial progress row and advances dialogue',
        () async {
      final initial = await storyService.startOrResumeNode(1, 0);
      expect(initial.chapterId, equals(1));
      expect(initial.nodeIndex, equals(0));
      expect(initial.status, equals('inProgress'));
      expect(initial.dialogueTurnIndex, equals(0));

      await storyService.advanceDialogueTurn(1, 0, 2);
      final updated = await storyService.getStoryProgress(1, 0);
      expect(updated?.dialogueTurnIndex, equals(2));
    });

    test('resolveChoice updates story flags and applies affinity delta',
        () async {
      await storyService.startOrResumeNode(1, 0);

      // Choice in ch01_q01: ch01_q01_a
      final resolution = await storyService.resolveChoice(
        chapterId: 1,
        nodeIndex: 0,
        choiceId: 'ch01_q01_a',
      );

      expect(resolution.isCorrect, isTrue);
      expect(resolution.affinityDelta, equals(1));

      final progress = await storyService.getStoryProgress(1, 0);
      expect(progress?.storyFlagsJson, contains('polite_response'));

      final affinities = await storyService.getAllNpcAffinities();
      expect(affinities.length, equals(1));
      expect(affinities.first.npcId, equals('mali'));
      expect(affinities.first.score, equals(1));
      expect(affinities.first.relationshipStage, equals('stranger'));
    });

    test('Affinity deltas clamp cleanly between 0 and 100 with stages',
        () async {
      // Lower bound clamping
      var score = await storyService.applyAffinityDelta('mali', -50);
      expect(score, equals(0));

      // Stage: stranger (0-24)
      score = await storyService.applyAffinityDelta('mali', 20);
      expect(score, equals(20));
      var aff = (await storyService.getAllNpcAffinities()).first;
      expect(aff.relationshipStage, equals('stranger'));

      // Stage: acquaintance (25-49)
      score = await storyService.applyAffinityDelta('mali', 15);
      expect(score, equals(35));
      aff = (await storyService.getAllNpcAffinities()).first;
      expect(aff.relationshipStage, equals('acquaintance'));

      // Stage: friend (50-74)
      score = await storyService.applyAffinityDelta('mali', 25);
      expect(score, equals(60));
      aff = (await storyService.getAllNpcAffinities()).first;
      expect(aff.relationshipStage, equals('friend'));

      // Stage: confidant (75-100)
      score = await storyService.applyAffinityDelta('mali', 20);
      expect(score, equals(80));
      aff = (await storyService.getAllNpcAffinities()).first;
      expect(aff.relationshipStage, equals('confidant'));

      // Upper bound clamping
      score = await storyService.applyAffinityDelta('mali', 50);
      expect(score, equals(100));
    });

    test('completeNode is strictly idempotent with XP and artifact unlocks',
        () async {
      await storyService.startOrResumeNode(1, 0);

      // First completion awards XP and unlocks artifact
      final result1 = await storyService.completeNode(1, 0, defaultXp: 25);
      expect(result1.isFirstCompletion, isTrue);
      expect(result1.xpAwarded, equals(25));
      expect(result1.unlockedArtifactId, equals('arrival_greeting_card'));

      final progress1 = await storyService.getStoryProgress(1, 0);
      expect(progress1?.status, equals('completed'));
      expect(progress1?.xpAwarded, equals(25));
      expect(progress1?.completedAt, isNotNull);

      final journalEntries = await storyService.getUnlockedJournalEntries();
      expect(journalEntries.length, equals(1));
      expect(journalEntries.first.artifactId, equals('arrival_greeting_card'));

      // Repeat completion (replay) must NOT re-award XP or duplicate artifact
      final result2 = await storyService.completeNode(1, 0, defaultXp: 25);
      expect(result2.isFirstCompletion, isFalse);
      expect(result2.xpAwarded, equals(0));
      expect(result2.unlockedArtifactId, isNull);

      final journalEntries2 = await storyService.getUnlockedJournalEntries();
      expect(journalEntries2.length, equals(1));
    });

    test(
        'getUnlockedJournalEntries reconciles chapters 1..7 across storyProgress, legacy nodes, and SRS words while keeping chapter 8 locked',
        () async {
      final now = DateTime.now();

      // Initially only chapters 1 and 6 exist in storyJournalEntries
      await db.into(db.storyJournalEntries).insert(StoryJournalEntriesCompanion(
            artifactId: const Value('arrival_greeting_card'),
            chapterId: const Value(1),
            actId: const Value('act_01_first_footsteps'),
            unlockedAt: Value(now),
          ));
      await db.into(db.storyJournalEntries).insert(StoryJournalEntriesCompanion(
            artifactId: const Value('ch06_artifact'),
            chapterId: const Value(6),
            actId: const Value('act_01_first_footsteps'),
            unlockedAt: Value(now),
          ));

      // Ch1: linked scene (1, 0) completed in storyProgress
      await db.into(db.storyProgress).insert(StoryProgressCompanion(
            chapterId: const Value(1),
            nodeIndex: const Value(0),
            status: const Value('completed'),
            completedAt: Value(now),
            updatedAt: Value(now),
          ));

      // Ch2: node 3 completed in storyProgress
      await db.into(db.storyProgress).insert(StoryProgressCompanion(
            chapterId: const Value(2),
            nodeIndex: const Value(3),
            status: const Value('completed'),
            completedAt: Value(now),
            updatedAt: Value(now),
          ));

      // Ch3: node 3 in completed_adventure_nodes; Ch4: all 4 nodes 0..3 in completed_adventure_nodes
      SharedPreferences.setMockInitialValues({
        'completed_adventure_nodes': [
          'chapter_3_node_3',
          'chapter_4_node_0',
          'chapter_4_node_1',
          'chapter_4_node_2',
          'chapter_4_node_3',
          'chapter_8_node_0',
          'chapter_8_node_1',
          'chapter_8_node_2',
        ],
      });

      // Ch5: SRS-completed (2 non-hidden rated words + 1 hidden unrated word)
      final ch5Word1 = await db.into(db.words).insert(WordsCompanion.insert(
            chapterId: 5,
            cz: 'jídlo',
            sk: 'jedlo',
            th: 'อาหาร',
            czph: 'á-hán',
            skph: 'á-hán',
          ));
      final ch5Word2 = await db.into(db.words).insert(WordsCompanion.insert(
            chapterId: 5,
            cz: 'voda',
            sk: 'voda',
            th: 'น้ำ',
            czph: 'nám',
            skph: 'nám',
          ));
      final ch5Hidden = await db.into(db.words).insert(WordsCompanion.insert(
            chapterId: 5,
            cz: 'skryté',
            sk: 'skryté',
            th: 'ซ่อน',
            czph: 'sôn',
            skph: 'sôn',
          ));
      await db.into(db.cardProgress).insert(CardProgressCompanion.insert(
            wordId: Value(ch5Word1),
            easeFactor: 2.5,
            interval: 1,
            repetitions: 1,
            nextReviewDate: now,
            lastRating: const Value(4),
          ));
      await db.into(db.cardProgress).insert(CardProgressCompanion.insert(
            wordId: Value(ch5Word2),
            easeFactor: 2.5,
            interval: 1,
            repetitions: 1,
            nextReviewDate: now,
            lastRating: const Value(3),
          ));
      await db.into(db.cardProgress).insert(CardProgressCompanion.insert(
            wordId: Value(ch5Hidden),
            easeFactor: 2.5,
            interval: 1,
            repetitions: 0,
            nextReviewDate: now,
            isHidden: const Value(true),
            lastRating: const Value(null),
          ));

      // Ch7: SRS-completed (1 non-hidden rated word)
      final ch7Word1 = await db.into(db.words).insert(WordsCompanion.insert(
            chapterId: 7,
            cz: 'auto',
            sk: 'auto',
            th: 'รถ',
            czph: 'rot',
            skph: 'rot',
          ));
      await db.into(db.cardProgress).insert(CardProgressCompanion.insert(
            wordId: Value(ch7Word1),
            easeFactor: 2.5,
            interval: 1,
            repetitions: 1,
            nextReviewDate: now,
            lastRating: const Value(4),
          ));

      // Ch8: partially SRS-completed (1 rated, 1 unrated) and node 3 not completed -> stays locked
      final ch8Word1 = await db.into(db.words).insert(WordsCompanion.insert(
            chapterId: 8,
            cz: 'tělo',
            sk: 'telo',
            th: 'ร่างกาย',
            czph: 'râng-káj',
            skph: 'râng-káj',
          ));
      await db.into(db.words).insert(WordsCompanion.insert(
            chapterId: 8,
            cz: 'hlava',
            sk: 'hlava',
            th: 'หัว',
            czph: 'hua',
            skph: 'hua',
          ));
      await db.into(db.cardProgress).insert(CardProgressCompanion.insert(
            wordId: Value(ch8Word1),
            easeFactor: 2.5,
            interval: 1,
            repetitions: 1,
            nextReviewDate: now,
            lastRating: const Value(3),
          ));

      final entries = await storyService.getUnlockedJournalEntries();
      final unlockedIds = entries.map((e) => e.artifactId).toSet();

      expect(
        unlockedIds,
        equals({
          'arrival_greeting_card',
          'ch02_artifact',
          'ch03_artifact',
          'ch04_artifact',
          'ch05_artifact',
          'ch06_artifact',
          'ch07_artifact',
        }),
      );
      expect(unlockedIds, isNot(contains('ch08_artifact')));
    });

    test(
        'replaying an already-completed node with missing artifact unlocks it while returning isFirstCompletion: false and xpAwarded: 0',
        () async {
      final now = DateTime.now();
      await db.into(db.storyProgress).insert(StoryProgressCompanion(
            chapterId: const Value(2),
            nodeIndex: const Value(3),
            status: const Value('completed'),
            completedAt: Value(now),
            xpAwarded: const Value(25),
            updatedAt: Value(now),
          ));

      // Verify ch02_artifact is initially missing
      final before = await db.select(db.storyJournalEntries).get();
      expect(before, isEmpty);

      final replayResult =
          await storyService.completeNode(2, 3, defaultXp: 25);
      expect(replayResult.isFirstCompletion, isFalse);
      expect(replayResult.xpAwarded, equals(0));
      expect(replayResult.unlockedArtifactId, isNull);

      final after = await db.select(db.storyJournalEntries).get();
      expect(after.map((e) => e.artifactId), contains('ch02_artifact'));
    });
  });
}
