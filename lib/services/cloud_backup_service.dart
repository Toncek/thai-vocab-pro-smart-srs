import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/models/cloud_backup_model.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/google_auth_service.dart';

class BackupRestoreReport {
  final int restoredCount;
  final int skippedCount;
  final List<String> warnings;

  const BackupRestoreReport({
    required this.restoredCount,
    required this.skippedCount,
    this.warnings = const [],
  });

  @override
  String toString() =>
      'BackupRestoreReport(restoredCount: $restoredCount, skippedCount: $skippedCount, warnings: $warnings)';
}

final cloudBackupServiceProvider = Provider<CloudBackupService>((ref) {
  return CloudBackupService(
    ref.read(appDatabaseProvider),
    ref.read(googleAuthServiceProvider),
    ref,
  );
});

class GoogleAuthClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _client = http.Client();

  GoogleAuthClient(this._headers);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers.addAll(_headers);
    return _client.send(request);
  }
}

class CloudBackupService {
  final AppDatabase _db;
  final GoogleAuthService _authService;
  final Ref? _ref;
  static const String backupFileName = 'thai_vocab_pro_backup.json';
  static const String lastBackupKey = 'last_backup_timestamp';
  static const MethodChannel _channel = MethodChannel('com.thajcina/cloud_backup');

  CloudBackupService(this._db, this._authService, [this._ref]);

  Future<drive.DriveApi> _getDriveApi() async {
    final headers = await _authService.getAuthHeaders();
    final client = GoogleAuthClient(headers);
    return drive.DriveApi(client);
  }

  /// Builds a validated [CloudBackupModel] at schemaVersion 2.
  Future<CloudBackupModel> createBackupModel() async {
    // 1. Read Drift database progress
    final cardProgressRecords = await _db.select(_db.cardProgress).get();
    final sentenceProgressRecords =
        await _db.select(_db.sentenceProgress).get();
    final scriptProgressRecords = await _db.select(_db.scriptProgress).get();
    final storyProgressRecords = await _db.select(_db.storyProgress).get();
    final npcAffinityRecords = await _db.select(_db.npcAffinity).get();
    final journalRecords = await _db.select(_db.storyJournalEntries).get();

    final cardProgressJson =
        cardProgressRecords.map((c) => c.toJson()).toList();
    final sentenceProgressJson =
        sentenceProgressRecords.map((s) => s.toJson()).toList();
    final scriptProgressJson =
        scriptProgressRecords.map((s) => s.toJson()).toList();
    final storyProgressJson =
        storyProgressRecords.map((st) => st.toJson()).toList();
    final npcAffinityJson = npcAffinityRecords.map((a) => a.toJson()).toList();
    final journalJson = journalRecords.map((j) => j.toJson()).toList();

    // 2. Read SharedPreferences using canonical keys
    final prefs = await SharedPreferences.getInstance();

    final streakCount = prefs.getInt('streak_count') ?? 0;
    final lastStudyDate = prefs.getString('last_study_date') ?? '';
    final cardsToday = prefs.getInt('cards_today') ?? 0;
    final cardsTodayDate = prefs.getString('cards_today_date') ?? '';
    final streakMap = {
      'streak_count': streakCount,
      'last_study_date': lastStudyDate,
      'cards_today': cardsToday,
      'cards_today_date': cardsTodayDate,
    };

    final autoPlay = prefs.getBool(AppSettingsState.autoPlayKey) ?? true;
    final showPhonetics =
        prefs.getBool(AppSettingsState.showPhoneticsKey) ?? true;
    final reverseCard =
        prefs.getBool(AppSettingsState.reverseCardDirectionKey) ?? false;
    final soundEffects =
        prefs.getBool(AppSettingsState.soundEffectsKey) ?? true;
    final haptics = prefs.getBool(AppSettingsState.hapticsKey) ?? true;
    final writingGames =
        prefs.getBool(AppSettingsState.writingGamesKey) ?? true;
    final completedNodes =
        prefs.getStringList(AppSettingsState.completedNodesKey) ?? [];

    final settingsMap = {
      AppSettingsState.autoPlayKey: autoPlay,
      AppSettingsState.showPhoneticsKey: showPhonetics,
      AppSettingsState.reverseCardDirectionKey: reverseCard,
      AppSettingsState.soundEffectsKey: soundEffects,
      AppSettingsState.hapticsKey: haptics,
      AppSettingsState.writingGamesKey: writingGames,
      AppSettingsState.completedNodesKey: completedNodes,
    };

    return CloudBackupModel(
      schemaVersion: 2,
      timestamp: DateTime.now().toIso8601String(),
      cardProgress: cardProgressJson,
      sentenceProgress: sentenceProgressJson,
      scriptProgress: scriptProgressJson,
      storyProgress: storyProgressJson,
      npcAffinity: npcAffinityJson,
      storyJournalEntries: journalJson,
      streak: streakMap,
      settings: settingsMap,
    );
  }

  /// Restores progress from [model] with backwards-compatibility for schemaVersion 1
  /// and atomic FK-validated database transactions.
  Future<BackupRestoreReport> restoreFromBackupModel(
      CloudBackupModel model) async {
    int restoredCount = 0;
    int skippedCount = 0;
    final List<String> warnings = [];

    // 1. Restore database progress in an atomic transaction
    await _db.transaction(() async {
      final validWords =
          await (_db.selectOnly(_db.words)..addColumns([_db.words.id])).get();
      final validWordIds = validWords.map((r) => r.read(_db.words.id)!).toSet();

      final validSentences = await (_db.selectOnly(_db.sentences)
            ..addColumns([_db.sentences.id]))
          .get();
      final validSentenceIds =
          validSentences.map((r) => r.read(_db.sentences.id)!).toSet();

      final validChapters = await (_db.selectOnly(_db.chapters)
            ..addColumns([_db.chapters.id]))
          .get();
      final validChapterIds =
          validChapters.map((r) => r.read(_db.chapters.id)!).toSet();

      for (var rawCard in model.cardProgress) {
        try {
          final cardJson = Map<String, dynamic>.from(rawCard);
          cardJson['isSynced'] ??= false;
          cardJson['lapseCount'] ??= 0;
          cardJson['isHidden'] ??= false;
          final data = CardProgressData.fromJson(cardJson);
          if (validWordIds.isEmpty || validWordIds.contains(data.wordId)) {
            await _db.into(_db.cardProgress).insertOnConflictUpdate(data);
            restoredCount++;
          } else {
            skippedCount++;
            warnings.add(
                'Skipped cardProgress with invalid wordId: ${data.wordId}');
          }
        } catch (e) {
          skippedCount++;
          warnings.add('Failed to restore cardProgress record: $e');
        }
      }

      for (var rawSentence in model.sentenceProgress) {
        try {
          final sentenceJson = Map<String, dynamic>.from(rawSentence);
          sentenceJson['lapseCount'] ??= 0;
          sentenceJson['isHidden'] ??= false;
          sentenceJson['easeFactor'] ??= 2.5;
          sentenceJson['interval'] ??= 0;
          sentenceJson['repetitions'] ??= 0;
          final data = SentenceProgressData.fromJson(sentenceJson);
          if (validSentenceIds.isEmpty ||
              validSentenceIds.contains(data.sentenceId)) {
            await _db.into(_db.sentenceProgress).insertOnConflictUpdate(data);
            restoredCount++;
          } else {
            skippedCount++;
            warnings.add(
                'Skipped sentenceProgress with invalid sentenceId: ${data.sentenceId}');
          }
        } catch (e) {
          skippedCount++;
          warnings.add('Failed to restore sentenceProgress record: $e');
        }
      }

      for (var rawScript in model.scriptProgress) {
        try {
          final scriptJson = Map<String, dynamic>.from(rawScript);
          final data = ScriptProgressData.fromJson(scriptJson);
          await _db.into(_db.scriptProgress).insertOnConflictUpdate(data);
          restoredCount++;
        } catch (e) {
          skippedCount++;
          warnings.add('Failed to restore scriptProgress record: $e');
        }
      }

      for (var rawStory in model.storyProgress) {
        try {
          final storyJson = Map<String, dynamic>.from(rawStory);
          storyJson['status'] ??= 'locked';
          storyJson['dialogueTurnIndex'] ??= 0;
          storyJson['attemptCount'] ??= 0;
          storyJson['xpAwarded'] ??= 0;
          storyJson['updatedAt'] ??= DateTime.now().toIso8601String();
          final data = StoryProgressData.fromJson(storyJson);
          if (validChapterIds.isEmpty ||
              validChapterIds.contains(data.chapterId)) {
            await _db.into(_db.storyProgress).insertOnConflictUpdate(data);
            restoredCount++;
          } else {
            skippedCount++;
            warnings.add(
                'Skipped storyProgress with invalid chapterId: ${data.chapterId}');
          }
        } catch (e) {
          skippedCount++;
          warnings.add('Failed to restore storyProgress record: $e');
        }
      }

      for (var rawAffinity in model.npcAffinity) {
        try {
          final affJson = Map<String, dynamic>.from(rawAffinity);
          affJson['score'] ??= 0;
          affJson['relationshipStage'] ??= 'acquaintance';
          affJson['updatedAt'] ??= DateTime.now().toIso8601String();
          final data = NpcAffinityData.fromJson(affJson);
          await _db.into(_db.npcAffinity).insertOnConflictUpdate(data);
          restoredCount++;
        } catch (e) {
          skippedCount++;
          warnings.add('Failed to restore npcAffinity record: $e');
        }
      }

      for (var rawJournal in model.storyJournalEntries) {
        try {
          final jJson = Map<String, dynamic>.from(rawJournal);
          jJson['unlockedAt'] ??= DateTime.now().toIso8601String();
          final data = StoryJournalEntry.fromJson(jJson);
          if (validChapterIds.isEmpty ||
              validChapterIds.contains(data.chapterId)) {
            await _db
                .into(_db.storyJournalEntries)
                .insertOnConflictUpdate(data);
            restoredCount++;
          } else {
            skippedCount++;
            warnings.add(
                'Skipped storyJournalEntry with invalid chapterId: ${data.chapterId}');
          }
        } catch (e) {
          skippedCount++;
          warnings.add('Failed to restore storyJournalEntry record: $e');
        }
      }
    });

    // 2. Restore SharedPreferences
    final prefs = await SharedPreferences.getInstance();

    if (model.streak.containsKey('streak_count')) {
      await prefs.setInt('streak_count', model.streak['streak_count']);
    }
    if (model.streak.containsKey('last_study_date')) {
      await prefs.setString('last_study_date', model.streak['last_study_date']);
    }
    if (model.streak.containsKey('cards_today')) {
      await prefs.setInt('cards_today', model.streak['cards_today']);
    }
    if (model.streak.containsKey('cards_today_date')) {
      await prefs.setString(
          'cards_today_date', model.streak['cards_today_date']);
    }

    // Support both canonical v2 keys and legacy v1 keys
    final autoPlay = model.settings[AppSettingsState.autoPlayKey] ??
        model.settings['auto_play_thai'];
    if (autoPlay is bool) {
      await prefs.setBool(AppSettingsState.autoPlayKey, autoPlay);
    }

    final showPhonetics = model.settings[AppSettingsState.showPhoneticsKey] ??
        model.settings['show_phonetics'];
    if (showPhonetics is bool) {
      await prefs.setBool(AppSettingsState.showPhoneticsKey, showPhonetics);
    }

    final reverseCard =
        model.settings[AppSettingsState.reverseCardDirectionKey] ??
            model.settings['reverse_card'];
    if (reverseCard is bool) {
      await prefs.setBool(
          AppSettingsState.reverseCardDirectionKey, reverseCard);
    }

    final soundEffects = model.settings[AppSettingsState.soundEffectsKey] ??
        model.settings['sound_effects'];
    if (soundEffects is bool) {
      await prefs.setBool(AppSettingsState.soundEffectsKey, soundEffects);
    }

    final haptics = model.settings[AppSettingsState.hapticsKey] ??
        model.settings['haptics_enabled'];
    if (haptics is bool) {
      await prefs.setBool(AppSettingsState.hapticsKey, haptics);
    }

    final writingGames = model.settings[AppSettingsState.writingGamesKey] ??
        model.settings['writing_games_enabled'];
    if (writingGames is bool) {
      await prefs.setBool(AppSettingsState.writingGamesKey, writingGames);
    }

    // Completed nodes: list or legacy JSON string
    final rawNodes = model.settings[AppSettingsState.completedNodesKey] ??
        model.settings['completed_adventure_nodes'];
    List<String> parsedNodes = [];
    if (rawNodes is List) {
      parsedNodes = rawNodes.map((e) => e.toString()).toList();
    } else if (rawNodes is String && rawNodes.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawNodes);
        if (decoded is List) {
          parsedNodes = decoded.map((e) => e.toString()).toList();
        }
      } catch (e) {
        skippedCount++;
        warnings.add('Failed to parse completedNodes JSON: $e');
      }
    }
    if (parsedNodes.isNotEmpty) {
      await prefs.setStringList(
          AppSettingsState.completedNodesKey, parsedNodes);
    }

    await prefs.setString(lastBackupKey, model.timestamp);
    _ref?.invalidate(appSettingsStateProvider);

    return BackupRestoreReport(
      restoredCount: restoredCount,
      skippedCount: skippedCount,
      warnings: warnings,
    );
  }

  Future<void> backupToDrive() async {
    final user = _authService.currentUser;
    if (user == null) {
      throw Exception('User is not signed in.');
    }

    final model = await createBackupModel();
    final fileContent = jsonEncode(model.toJson());

    bool restSucceeded = false;
    try {
      final driveApi = await _getDriveApi();
      final q = "name = '$backupFileName' and 'appDataFolder' in parents";
      final fileList = await driveApi.files.list(q: q, spaces: 'appDataFolder');

      final drive.File driveFile = drive.File()
        ..name = backupFileName
        ..parents = ['appDataFolder'];
      final media = drive.Media(
        Stream.value(utf8.encode(fileContent)),
        utf8.encode(fileContent).length,
      );

      if (fileList.files != null && fileList.files!.isNotEmpty) {
        final existingFileId = fileList.files!.first.id!;
        await driveApi.files
            .update(driveFile, existingFileId, uploadMedia: media);
      } else {
        await driveApi.files.create(driveFile, uploadMedia: media);
      }
      restSucceeded = true;
    } catch (e) {
      debugPrint('Google Drive REST backup failed, falling back to channel: $e');
      restSucceeded = false;
    }

    if (!restSucceeded) {
      final result = await _channel.invokeMethod<bool>('saveCloudBackup', {
        'email': user.email,
        'fileName': backupFileName,
        'content': fileContent,
      });
      if (result != true) {
        throw Exception('Cloud backup was cancelled or failed.');
      }
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(lastBackupKey, model.timestamp);
  }

  Future<BackupRestoreReport> restoreFromDrive() async {
    final user = _authService.currentUser;
    if (user == null) {
      throw Exception('User is not signed in.');
    }

    String? fileContent;
    try {
      final driveApi = await _getDriveApi();
      final q = "name = '$backupFileName' and 'appDataFolder' in parents";
      final fileList = await driveApi.files.list(q: q, spaces: 'appDataFolder');

      if (fileList.files != null && fileList.files!.isNotEmpty) {
        final existingFileId = fileList.files!.first.id!;
        final response = await driveApi.files.get(
          existingFileId,
          downloadOptions: drive.DownloadOptions.fullMedia,
        ) as drive.Media;

        final List<int> bytes = [];
        await for (var chunk in response.stream) {
          bytes.addAll(chunk);
        }
        fileContent = utf8.decode(bytes);
      }
    } catch (e) {
      debugPrint('Google Drive REST restore failed, falling back to channel: $e');
      fileContent = null;
    }

    if (fileContent == null) {
      fileContent = await _channel.invokeMethod<String>('readCloudBackup', {
        'email': user.email,
      });
      if (fileContent == null || fileContent.isEmpty) {
        throw Exception('Backup file not found or operation cancelled.');
      }
    }

    final jsonMap = jsonDecode(fileContent) as Map<String, dynamic>;
    final model = CloudBackupModel.fromJson(jsonMap);

    return await restoreFromBackupModel(model);
  }
}
