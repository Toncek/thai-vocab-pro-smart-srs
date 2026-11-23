import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart' show Value;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/data/repositories/story_content_repository.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/google_auth_service.dart';
import 'package:thajcina/services/script_mastery_service.dart';
import 'package:thajcina/services/chapter_selection_service.dart';
import 'package:thajcina/services/achievements_service.dart';
import 'package:thajcina/services/sound_effects_service.dart';
import 'package:thajcina/services/story_service.dart';
import 'package:thajcina/ui/widgets/toast_notification.dart';

class TrackingToastService extends ToastService {
  final List<ToastMessage> toasts = [];

  @override
  void showToast(ToastMessage toast) {
    toasts.add(toast);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ScriptMasteryService Unit Tests', () {
    late AppDatabase db;
    late VocabRepository repo;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase.forTesting(NativeDatabase.memory());
      repo = VocabRepository(db);

      // Seed dummy chapter
      await db.into(db.chapters).insert(
            const ChaptersCompanion(
              id: Value(1),
              name: Value('Chapter 1'),
              orderIndex: Value(1),
            ),
          );
    });

    tearDown(() async {
      await db.close();
    });

    test('isCharacterMastered validates both reading and writing thresholds', () {
      expect(ScriptMasteryService.isCharacterMastered(null), isFalse);

      final now = DateTime.now();

      // Only reading mastered (repetitions >= 2, writing not mastered)
      final readingOnlyProg = ScriptProgressData(
        charId: 'ก',
        readingEaseFactor: 2.5,
        readingInterval: 1,
        readingRepetitions: 2,
        readingNextReviewDate: now,
        writingEaseFactor: 2.5,
        writingInterval: 0,
        writingRepetitions: 0,
        writingNextReviewDate: now,
      );
      expect(ScriptMasteryService.isCharacterMastered(readingOnlyProg), isFalse);

      // Only writing mastered (writingRepetitions >= 1, reading not mastered)
      final writingOnlyProg = ScriptProgressData(
        charId: 'ก',
        readingEaseFactor: 2.5,
        readingInterval: 1,
        readingRepetitions: 1,
        readingNextReviewDate: now,
        writingEaseFactor: 2.5,
        writingInterval: 0,
        writingRepetitions: 1,
        writingNextReviewDate: now,
      );
      expect(ScriptMasteryService.isCharacterMastered(writingOnlyProg), isFalse);

      // Both mastered by repetitions (reading >= 2, writing >= 1)
      final repsMastered = ScriptProgressData(
        charId: 'ก',
        readingEaseFactor: 2.5,
        readingInterval: 1,
        readingRepetitions: 2,
        readingNextReviewDate: now,
        writingEaseFactor: 2.5,
        writingInterval: 0,
        writingRepetitions: 1,
        writingNextReviewDate: now,
      );
      expect(ScriptMasteryService.isCharacterMastered(repsMastered), isTrue);

      // Both mastered by intervals (readingInterval >= 3, writingInterval >= 1)
      final intervalsMastered = ScriptProgressData(
        charId: 'ก',
        readingEaseFactor: 2.5,
        readingInterval: 3,
        readingRepetitions: 0,
        readingNextReviewDate: now,
        writingEaseFactor: 2.5,
        writingInterval: 1,
        writingRepetitions: 0,
        writingNextReviewDate: now,
      );
      expect(ScriptMasteryService.isCharacterMastered(intervalsMastered), isTrue);

      // Hybrid mastery (reading interval >= 3, writing reps >= 1)
      final hybridMastered = ScriptProgressData(
        charId: 'ก',
        readingEaseFactor: 2.5,
        readingInterval: 4,
        readingRepetitions: 1,
        readingNextReviewDate: now,
        writingEaseFactor: 2.5,
        writingInterval: 0,
        writingRepetitions: 1,
        writingNextReviewDate: now,
      );
      expect(ScriptMasteryService.isCharacterMastered(hybridMastered), isTrue);
    });

    test('extractThaiScriptChars extracts consonants & vowels, ignoring tones/spaces', () {
      final chars = ScriptMasteryService.extractThaiScriptChars('ก้ า ABC 123');
      expect(chars, contains('ก'));
      expect(chars, contains('า'));
      expect(chars.contains(' '), isFalse);
      expect(chars.contains('้'), isFalse);
      expect(chars.contains('A'), isFalse);
      expect(chars.length, equals(2));
    });

    test('computeSupportLevel handles override, empty text, and ratio thresholds', () {
      final service = ScriptMasteryService(repo: repo, showPhoneticsOverride: false);
      final now = DateTime.now();

      final masteredKo = ScriptProgressData(
        charId: 'ก',
        readingEaseFactor: 2.5,
        readingInterval: 3,
        readingRepetitions: 2,
        readingNextReviewDate: now,
        writingEaseFactor: 2.5,
        writingInterval: 1,
        writingRepetitions: 1,
        writingNextReviewDate: now,
      );
      final map = <String, ScriptProgressData>{'ก': masteredKo};

      // Hard override always returns full
      expect(
        service.computeSupportLevel(
          thaiText: 'กา',
          progressMap: map,
          showPhoneticsOverride: true,
        ),
        equals(PhoneticSupportLevel.full),
      );

      // Empty / non-Thai text returns full
      expect(
        service.computeSupportLevel(
          thaiText: 'English 123',
          progressMap: map,
          showPhoneticsOverride: false,
        ),
        equals(PhoneticSupportLevel.full),
      );

      // 1 of 2 mastered (50%) -> reduced
      expect(
        service.computeSupportLevel(
          thaiText: 'กา',
          progressMap: map,
          showPhoneticsOverride: false,
        ),
        equals(PhoneticSupportLevel.reduced),
      );

      // 1 of 3 mastered (~33% < 50%) -> full
      expect(
        service.computeSupportLevel(
          thaiText: 'กิน',
          progressMap: map,
          showPhoneticsOverride: false,
        ),
        equals(PhoneticSupportLevel.full),
      );

      // All mastered (100% >= 99%) -> thaiOnly
      final masteredAa = ScriptProgressData(
        charId: 'า',
        readingEaseFactor: 2.5,
        readingInterval: 3,
        readingRepetitions: 2,
        readingNextReviewDate: now,
        writingEaseFactor: 2.5,
        writingInterval: 1,
        writingRepetitions: 1,
        writingNextReviewDate: now,
      );
      map['า'] = masteredAa;
      expect(
        service.computeSupportLevel(
          thaiText: 'กา',
          progressMap: map,
          showPhoneticsOverride: false,
        ),
        equals(PhoneticSupportLevel.thaiOnly),
      );
    });

    test('getSupportLevelForText & getSupportLevelForWord query database asynchronously', () async {
      final now = DateTime.now();
      // Record script progress into db for 'ก' and 'า'
      await db.into(db.scriptProgress).insert(
            ScriptProgressCompanion(
              charId: const Value('ก'),
              readingRepetitions: const Value(2),
              writingRepetitions: const Value(1),
              readingNextReviewDate: Value(now),
              writingNextReviewDate: Value(now),
            ),
          );
      await db.into(db.scriptProgress).insert(
            ScriptProgressCompanion(
              charId: const Value('า'),
              readingRepetitions: const Value(2),
              writingRepetitions: const Value(1),
              readingNextReviewDate: Value(now),
              writingNextReviewDate: Value(now),
            ),
          );

      final serviceNoOverride = ScriptMasteryService(repo: repo, showPhoneticsOverride: false);
      final levelText = await serviceNoOverride.getSupportLevelForText('กา');
      expect(levelText, equals(PhoneticSupportLevel.thaiOnly));

      final word = Word(
        id: 1,
        chapterId: 1,
        cz: 'vrána',
        sk: 'vrana',
        th: 'กา',
        czph: 'kaa',
        skph: 'kaa',
        en: 'crow',
      );
      final levelWord = await serviceNoOverride.getSupportLevelForWord(word);
      expect(levelWord, equals(PhoneticSupportLevel.thaiOnly));

      // With override enabled
      final serviceWithOverride = ScriptMasteryService(repo: repo, showPhoneticsOverride: true);
      expect(await serviceWithOverride.getSupportLevelForText('กา'), equals(PhoneticSupportLevel.full));
      expect(await serviceWithOverride.getSupportLevelForWord(word), equals(PhoneticSupportLevel.full));
    });
  });

  group('ChapterSelectionService & SelectedChaptersNotifier Unit Tests', () {
    late ChapterSelectionService selectionService;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      selectionService = ChapterSelectionService();
    });

    test('defaults to [1, 2] on first launch and persists/retrieves valid integer IDs', () async {
      // First launch default [1, 2] when key is unset
      expect(await selectionService.getSelectedIds(), equals([1, 2]));

      // Explicit empty list persists as []
      await selectionService.saveSelectedIds([]);
      expect(await selectionService.getSelectedIds(), isEmpty);

      // Save and retrieve
      await selectionService.saveSelectedIds([1, 4, 12]);
      expect(await selectionService.getSelectedIds(), equals([1, 4, 12]));

      // Ignores corrupted non-integer elements in storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('selected_chapter_ids', ['1', 'not_an_int', '5']);
      expect(await selectionService.getSelectedIds(), equals([1, 5]));
    });

    test('SelectedChaptersNotifier defaults to [1, 2], load, toggle, selectAll, deselectAll, and isSelected', () async {
      final container = ProviderContainer(
        overrides: [
          chapterSelectionServiceProvider.overrideWithValue(selectionService),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(selectedChapterIdsProvider.notifier);
      expect(container.read(selectedChapterIdsProvider), equals([1, 2]));
      await notifier.load();
      expect(container.read(selectedChapterIdsProvider), equals([1, 2]));

      // Explicit deselectAll clears to [] and persists []
      await notifier.deselectAll();
      expect(container.read(selectedChapterIdsProvider), isEmpty);
      expect(await selectionService.getSelectedIds(), isEmpty);

      // Toggle add 1
      await notifier.toggle(1);
      expect(container.read(selectedChapterIdsProvider), equals([1]));
      expect(notifier.isSelected(1), isTrue);
      expect(notifier.isSelected(2), isFalse);

      // Toggle add 2
      await notifier.toggle(2);
      expect(container.read(selectedChapterIdsProvider), equals([1, 2]));

      // Toggle remove 1
      await notifier.toggle(1);
      expect(container.read(selectedChapterIdsProvider), equals([2]));
      expect(notifier.isSelected(1), isFalse);

      // Select all
      await notifier.selectAll([1, 2, 3, 4]);
      expect(container.read(selectedChapterIdsProvider), equals([1, 2, 3, 4]));
      expect(await selectionService.getSelectedIds(), equals([1, 2, 3, 4]));

      // Deselect all (clear)
      await notifier.deselectAll();
      expect(container.read(selectedChapterIdsProvider), isEmpty);
      expect(await selectionService.getSelectedIds(), isEmpty);
    });
  });

  group('AchievementsService Unit Tests', () {
    late TrackingToastService toastService;
    late AchievementsService achievementsService;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      toastService = TrackingToastService();
      achievementsService = AchievementsService(toastService);
    });

    test('checkStreakMilestone unlocks milestone and avoids duplicate unlocks', () async {
      // Non-milestone streak
      await achievementsService.checkStreakMilestone(2);
      expect(toastService.toasts, isEmpty);

      // Milestone streak 3
      await achievementsService.checkStreakMilestone(3);
      expect(toastService.toasts.length, equals(1));
      expect(toastService.toasts.first.type, equals(ToastType.achievement));
      expect(toastService.toasts.first.title, contains('3-dňový streak!'));

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('unlocked_achievements'), contains('streak_3'));

      // Duplicate streak 3 check does not trigger another toast
      await achievementsService.checkStreakMilestone(3);
      expect(toastService.toasts.length, equals(1));

      // Milestone streak 7
      await achievementsService.checkStreakMilestone(7);
      expect(toastService.toasts.length, equals(2));
      expect(prefs.getStringList('unlocked_achievements'), containsAll(['streak_3', 'streak_7']));
    });

    test('checkCardsMastered unlocks threshold milestones without duplicate alerts', () async {
      // Under threshold
      await achievementsService.checkCardsMastered(5);
      expect(toastService.toasts, isEmpty);

      // Hits 10
      await achievementsService.checkCardsMastered(10);
      expect(toastService.toasts.length, equals(1));
      expect(toastService.toasts.first.title, contains('10 naučených slovíčok!'));

      // Subsequent call at 15 still has only 1 toast because 10 is already unlocked
      await achievementsService.checkCardsMastered(15);
      expect(toastService.toasts.length, equals(1));

      // Hits 50
      await achievementsService.checkCardsMastered(50);
      expect(toastService.toasts.length, equals(2));
      expect(toastService.toasts.last.title, contains('50 naučených slovíčok!'));

      // Hits 100 & 500
      await achievementsService.checkCardsMastered(500);
      // Both 100 and 500 should be added
      expect(toastService.toasts.length, equals(4));
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getStringList('unlocked_achievements'),
        containsAll(['mastered_10', 'mastered_50', 'mastered_100', 'mastered_500']),
      );
    });

    test('checkPerfectSession shows toast only when session is perfect', () async {
      await achievementsService.checkPerfectSession(false);
      expect(toastService.toasts, isEmpty);

      await achievementsService.checkPerfectSession(true);
      expect(toastService.toasts.length, equals(1));
      expect(toastService.toasts.first.title, equals('Perfektné sedenie! 🌟'));
      expect(toastService.toasts.first.type, equals(ToastType.achievement));
    });
  });

  group('StoryService Unit Tests', () {
    late AppDatabase db;
    late StoryContentRepository contentRepo;
    late StoryService storyService;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase.forTesting(NativeDatabase.memory());
      contentRepo = StoryContentRepository();

      // Seed chapters 1..5 for foreign key constraints
      await db.batch((batch) {
        batch.insertAll(
          db.chapters,
          List.generate(
            5,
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

    test('Node unlock progression traverses chapter 1 nodes 0 -> 1 -> 2 -> 3', () async {
      // Node 0
      final node0 = await storyService.startOrResumeNode(1, 0);
      expect(node0.chapterId, equals(1));
      expect(node0.nodeIndex, equals(0));
      expect(node0.status, equals('inProgress'));
      final comp0 = await storyService.completeNode(1, 0, defaultXp: 20);
      expect(comp0.isFirstCompletion, isTrue);
      expect((await storyService.getStoryProgress(1, 0))?.status, equals('completed'));

      // Node 1
      final node1 = await storyService.startOrResumeNode(1, 1);
      expect(node1.nodeIndex, equals(1));
      expect(node1.status, equals('inProgress'));
      final comp1 = await storyService.completeNode(1, 1, defaultXp: 20);
      expect(comp1.isFirstCompletion, isTrue);
      expect((await storyService.getStoryProgress(1, 1))?.status, equals('completed'));

      // Node 2
      final node2 = await storyService.startOrResumeNode(1, 2);
      expect(node2.nodeIndex, equals(2));
      final comp2 = await storyService.completeNode(1, 2, defaultXp: 20);
      expect(comp2.isFirstCompletion, isTrue);
      expect((await storyService.getStoryProgress(1, 2))?.status, equals('completed'));

      // Node 3
      final node3 = await storyService.startOrResumeNode(1, 3);
      expect(node3.nodeIndex, equals(3));
      final comp3 = await storyService.completeNode(1, 3, defaultXp: 20);
      expect(comp3.isFirstCompletion, isTrue);
      expect((await storyService.getStoryProgress(1, 3))?.status, equals('completed'));

      // Verify all 4 nodes are completed in DB
      for (int i = 0; i <= 3; i++) {
        final prog = await storyService.getStoryProgress(1, i);
        expect(prog, isNotNull);
        expect(prog!.status, equals('completed'));
      }
    });

    test('Dialogue turn advancement increments turn index with updated timestamp', () async {
      await storyService.startOrResumeNode(1, 0);
      expect((await storyService.getStoryProgress(1, 0))?.dialogueTurnIndex, equals(0));

      await storyService.advanceDialogueTurn(1, 0, 1);
      var progress = await storyService.getStoryProgress(1, 0);
      expect(progress?.dialogueTurnIndex, equals(1));

      await storyService.advanceDialogueTurn(1, 0, 3);
      progress = await storyService.getStoryProgress(1, 0);
      expect(progress?.dialogueTurnIndex, equals(3));
    });

    test('Choice recording resolves choice, stores story flags, and updates NPC affinity', () async {
      await storyService.startOrResumeNode(1, 0);

      final resolution = await storyService.resolveChoice(
        chapterId: 1,
        nodeIndex: 0,
        choiceId: 'ch01_q01_a',
      );

      expect(resolution.isCorrect, isTrue);
      expect(resolution.affinityDelta, equals(1));
      expect(resolution.choice?.id, equals('ch01_q01_a'));

      // Story flags stored in JSON
      final progress = await storyService.getStoryProgress(1, 0);
      expect(progress?.storyFlagsJson, contains('polite_response'));

      // NPC affinity created / updated
      final affinities = await storyService.getAllNpcAffinities();
      expect(affinities.length, equals(1));
      expect(affinities.first.npcId, equals('mali'));
      expect(affinities.first.score, equals(1));
      expect(affinities.first.relationshipStage, equals('stranger'));
    });

    test('XP and artifact unlock idempotency prevents duplicate rewards', () async {
      await storyService.startOrResumeNode(1, 0);

      // First completion awards XP & artifact
      final firstComp = await storyService.completeNode(1, 0, defaultXp: 25);
      expect(firstComp.isFirstCompletion, isTrue);
      expect(firstComp.xpAwarded, equals(25));
      expect(firstComp.unlockedArtifactId, equals('arrival_greeting_card'));

      final journalEntries1 = await storyService.getUnlockedJournalEntries();
      expect(journalEntries1.length, equals(1));
      expect(journalEntries1.first.artifactId, equals('arrival_greeting_card'));

      // Replay / duplicate completion must award 0 XP and no duplicate artifact
      final secondComp = await storyService.completeNode(1, 0, defaultXp: 25);
      expect(secondComp.isFirstCompletion, isFalse);
      expect(secondComp.xpAwarded, equals(0));
      expect(secondComp.unlockedArtifactId, isNull);

      final journalEntries2 = await storyService.getUnlockedJournalEntries();
      expect(journalEntries2.length, equals(1));
    });

    test('migrateLegacyCompletedNodes correctly imports nodes 0..3 from SharedPreferences', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('completed_adventure_nodes', [
        'chapter_1_node_0',
        'chapter_1_node_1',
        'chapter_1_node_2',
        'chapter_1_node_3',
        'invalid_format_node',
      ]);

      final migrated = await storyService.migrateLegacyCompletedNodes();
      expect(migrated, equals(4));

      for (int i = 0; i <= 3; i++) {
        final prog = await storyService.getStoryProgress(1, i);
        expect(prog, isNotNull);
        expect(prog!.status, equals('completed'));
      }

      // Re-running migration returns 0 migrated
      final reMigrated = await storyService.migrateLegacyCompletedNodes();
      expect(reMigrated, equals(0));
    });
  });

  group('SoundEffectsService Unit Tests', () {
    late ProviderContainer container;
    late List<MethodCall> platformCalls;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      platformCalls = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        platformCalls.add(call);
        return null;
      });
      container = ProviderContainer();
      await container.read(appSettingsStateProvider.future);
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
      container.dispose();
    });

    test('synthesizeJingleWav produces valid RIFF/WAVE header and exact byte length', () {
      final service = container.read(soundEffectsServiceProvider);
      final freqs = [523.25, 783.99];
      const noteDurationMs = 110;
      final wav = service.synthesizeJingleWav(freqs, noteDurationMs: noteDurationMs);

      final expectedSamplesPerNote = (44100 * noteDurationMs) ~/ 1000;
      final expectedTotalSamples = expectedSamplesPerNote * freqs.length;
      final expectedDataSize = expectedTotalSamples * 2;
      expect(wav.length, equals(44 + expectedTotalSamples * 2));

      final byteData = ByteData.sublistView(wav);
      // "RIFF"
      expect(String.fromCharCodes(wav.sublist(0, 4)), equals('RIFF'));
      expect(byteData.getUint32(4, Endian.little), equals(36 + expectedDataSize));
      // "WAVE"
      expect(String.fromCharCodes(wav.sublist(8, 12)), equals('WAVE'));
      // "fmt "
      expect(String.fromCharCodes(wav.sublist(12, 16)), equals('fmt '));
      expect(byteData.getUint32(16, Endian.little), equals(16)); // PCM subchunk size
      expect(byteData.getUint16(20, Endian.little), equals(1)); // PCM format
      expect(byteData.getUint16(22, Endian.little), equals(1)); // mono
      expect(byteData.getUint32(24, Endian.little), equals(44100)); // sample rate
      expect(byteData.getUint16(34, Endian.little), equals(16)); // bits per sample
      // "data"
      expect(String.fromCharCodes(wav.sublist(36, 40)), equals('data'));
      expect(byteData.getUint32(40, Endian.little), equals(expectedDataSize));
    });

    test('synthesizeJingleWav handles empty frequency list with 44-byte header only', () {
      final service = container.read(soundEffectsServiceProvider);
      final wav = service.synthesizeJingleWav(const []);
      expect(wav.length, equals(44));
      final byteData = ByteData.sublistView(wav);
      expect(byteData.getUint32(4, Endian.little), equals(36));
      expect(byteData.getUint32(40, Endian.little), equals(0));
    });

    test('playCorrect, playWrong, playVictory respect soundEffectsEnabled and hapticsEnabled', () async {
      final service = container.read(soundEffectsServiceProvider);
      final settingsNotifier = container.read(appSettingsStateProvider.notifier);

      int soundCount() =>
          platformCalls.where((c) => c.method == 'SystemSound.play').length;
      int hapticCount() =>
          platformCalls.where((c) => c.method == 'HapticFeedback.vibrate').length;

      // 1. Both enabled (default)
      service.playCorrect();
      expect(soundCount(), equals(1));
      expect(hapticCount(), equals(1));
      platformCalls.clear();

      service.playWrong();
      expect(soundCount(), equals(1));
      expect(hapticCount(), equals(1));
      platformCalls.clear();

      service.playVictory();
      expect(soundCount(), equals(1));
      expect(hapticCount(), equals(3));
      platformCalls.clear();

      // 2. Sound disabled, haptics enabled
      await settingsNotifier.setSoundEffectsEnabled(false);
      service.playCorrect();
      service.playWrong();
      service.playVictory();
      expect(soundCount(), equals(0));
      expect(hapticCount(), equals(5));
      platformCalls.clear();

      // 3. Sound enabled, haptics disabled
      await settingsNotifier.setSoundEffectsEnabled(true);
      await settingsNotifier.setHapticsEnabled(false);
      service.playCorrect();
      service.playWrong();
      service.playVictory();
      expect(soundCount(), equals(3));
      expect(hapticCount(), equals(0));
      platformCalls.clear();

      // 4. Both disabled
      await settingsNotifier.setSoundEffectsEnabled(false);
      service.playCorrect();
      service.playWrong();
      service.playVictory();
      expect(soundCount(), equals(0));
      expect(hapticCount(), equals(0));
    });
  });

  group('GoogleAuthService Unit Tests', () {
    const channel = MethodChannel('com.thajcina/cloud_backup');
    late GoogleAuthService authService;
    String? mockPickedEmail;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      mockPickedEmail = 'learner@example.com';
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'pickGoogleAccount') {
          return mockPickedEmail;
        }
        return null;
      });
      authService = GoogleAuthService();
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
      debugDefaultTargetPlatformOverride = null;
    });

    test('GoogleAccountUser stores fields and converts from GoogleSignInAccount', () {
      const user = GoogleAccountUser(
        email: 'test@example.com',
        displayName: 'Test User',
        photoUrl: 'https://example.com/avatar.png',
        id: 'uid-123',
      );
      expect(user.email, equals('test@example.com'));
      expect(user.displayName, equals('Test User'));
      expect(user.photoUrl, equals('https://example.com/avatar.png'));
      expect(user.id, equals('uid-123'));

      final fakeAccount = _FakeGoogleSignInAccount(
        email: 'fallback@example.com',
        displayName: null,
        photoUrl: null,
        id: 'uid-456',
      );
      final converted = GoogleAccountUser.fromGoogleSignIn(fakeAccount);
      expect(converted.email, equals('fallback@example.com'));
      expect(converted.displayName, equals('fallback@example.com'));
      expect(converted.id, equals('uid-456'));
    });

    test('signIn uses Android cloud_backup pickGoogleAccount channel, saves prefs, and emits stream event', () async {
      final emitted = <GoogleAccountUser?>[];
      final sub = authService.onCurrentUserChanged.listen(emitted.add);
      addTearDown(sub.cancel);

      final user = await authService.signIn();
      expect(user, isNotNull);
      expect(user!.email, equals('learner@example.com'));
      expect(authService.currentUser?.email, equals('learner@example.com'));

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('signed_in_google_email'), equals('learner@example.com'));

      await Future<void>.delayed(Duration.zero);
      expect(emitted.length, equals(1));
      expect(emitted.first?.email, equals('learner@example.com'));

      // Cancelled picker returns null
      mockPickedEmail = null;
      final cancelled = await authService.signIn();
      expect(cancelled, isNull);
    });

    test('signInSilently restores signed_in_google_email from SharedPreferences and emits stream event', () async {
      SharedPreferences.setMockInitialValues({
        'signed_in_google_email': 'cached@example.com',
      });
      final emitted = <GoogleAccountUser?>[];
      final sub = authService.onCurrentUserChanged.listen(emitted.add);
      addTearDown(sub.cancel);

      final user = await authService.signInSilently();
      expect(user, isNotNull);
      expect(user!.email, equals('cached@example.com'));
      expect(authService.currentUser?.email, equals('cached@example.com'));

      await Future<void>.delayed(Duration.zero);
      expect(emitted.map((u) => u?.email).toList(), equals(['cached@example.com']));
    });

    test('signOut clears currentUser, removes SharedPreferences key, and emits null', () async {
      await authService.signIn();
      expect(authService.currentUser, isNotNull);

      final emitted = <GoogleAccountUser?>[];
      final sub = authService.onCurrentUserChanged.listen(emitted.add);
      addTearDown(sub.cancel);

      await authService.signOut();
      expect(authService.currentUser, isNull);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('signed_in_google_email'), isNull);

      await Future<void>.delayed(Duration.zero);
      expect(emitted, equals([null]));
    });

    test('getAuthHeaders throws when user is unauthenticated', () async {
      await expectLater(
        authService.getAuthHeaders(),
        throwsA(isA<Exception>()),
      );
    });
  });
}

class _FakeGoogleSignInAccount implements GoogleSignInAccount {
  @override
  final String email;
  @override
  final String? displayName;
  @override
  final String? photoUrl;
  @override
  final String id;

  _FakeGoogleSignInAccount({
    required this.email,
    this.displayName,
    this.photoUrl,
    required this.id,
  });

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
