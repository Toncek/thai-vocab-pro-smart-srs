import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/models/cloud_backup_model.dart';
import 'package:thajcina/services/google_auth_service.dart';
import 'package:thajcina/services/app_settings_service.dart';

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
  final Ref _ref;
  static const String backupFileName = 'thai_vocab_pro_backup.json';
  static const String lastBackupKey = 'last_backup_timestamp';

  CloudBackupService(this._db, this._authService, this._ref);

  Future<drive.DriveApi> _getDriveApi() async {
    final headers = await _authService.getAuthHeaders();
    final client = GoogleAuthClient(headers);
    return drive.DriveApi(client);
  }

  Future<void> backupToDrive() async {
    final driveApi = await _getDriveApi();

    // 1. Read Drift database data
    final cardProgressRecords = await _db.select(_db.cardProgress).get();
    final scriptProgressRecords = await _db.select(_db.scriptProgress).get();

    final cardProgressJson = cardProgressRecords.map((c) => c.toJson()).toList();
    final scriptProgressJson = scriptProgressRecords.map((s) => s.toJson()).toList();

    // 2. Read SharedPreferences (streak & settings)
    final prefs = await SharedPreferences.getInstance();
    
    // Streak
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

    // Settings
    final autoPlayThai = prefs.getBool('auto_play_thai') ?? true;
    final showPhonetics = prefs.getBool('show_phonetics') ?? true;
    final reverseCard = prefs.getBool('reverse_card') ?? false;
    final soundEffects = prefs.getBool('sound_effects') ?? true;
    final haptics = prefs.getBool('haptics_enabled') ?? true;
    final completedNodesStr = prefs.getString('completed_adventure_nodes') ?? '[]';

    final settingsMap = {
      'auto_play_thai': autoPlayThai,
      'show_phonetics': showPhonetics,
      'reverse_card': reverseCard,
      'sound_effects': soundEffects,
      'haptics_enabled': haptics,
      'completed_adventure_nodes': completedNodesStr,
    };

    // 3. Create Model
    final backupTimestamp = DateTime.now().toIso8601String();
    final model = CloudBackupModel(
      schemaVersion: 1,
      timestamp: backupTimestamp,
      cardProgress: cardProgressJson,
      scriptProgress: scriptProgressJson,
      streak: streakMap,
      settings: settingsMap,
    );

    final fileContent = jsonEncode(model.toJson());

    // 4. Upload to Drive (AppData)
    final q = "name = '$backupFileName' and 'appDataFolder' in parents";
    final fileList = await driveApi.files.list(q: q, spaces: 'appDataFolder');
    
    final drive.File driveFile = drive.File()..name = backupFileName..parents = ['appDataFolder'];
    final media = drive.Media(
      Stream.value(utf8.encode(fileContent)),
      utf8.encode(fileContent).length,
    );

    if (fileList.files != null && fileList.files!.isNotEmpty) {
      final existingFileId = fileList.files!.first.id!;
      await driveApi.files.update(driveFile, existingFileId, uploadMedia: media);
    } else {
      await driveApi.files.create(driveFile, uploadMedia: media);
    }

    // 5. Save timestamp
    await prefs.setString(lastBackupKey, backupTimestamp);
  }

  Future<void> restoreFromDrive() async {
    final driveApi = await _getDriveApi();

    final q = "name = '$backupFileName' and 'appDataFolder' in parents";
    final fileList = await driveApi.files.list(q: q, spaces: 'appDataFolder');

    if (fileList.files == null || fileList.files!.isEmpty) {
      throw Exception('Backup file not found on Google Drive.');
    }

    final existingFileId = fileList.files!.first.id!;
    final response = await driveApi.files.get(existingFileId, downloadOptions: drive.DownloadOptions.fullMedia) as drive.Media;
    
    final List<int> bytes = [];
    await for (var chunk in response.stream) {
      bytes.addAll(chunk);
    }
    
    final fileContent = utf8.decode(bytes);
    final jsonMap = jsonDecode(fileContent) as Map<String, dynamic>;
    final model = CloudBackupModel.fromJson(jsonMap);

    // 1. Restore database progress
    await _db.batch((batch) {
      for (var cardJson in model.cardProgress) {
        batch.insert(_db.cardProgress, CardProgressData.fromJson(cardJson), mode: InsertMode.insertOrReplace);
      }
      for (var scriptJson in model.scriptProgress) {
        batch.insert(_db.scriptProgress, ScriptProgressData.fromJson(scriptJson), mode: InsertMode.insertOrReplace);
      }
    });

    // 2. Restore SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    
    // Streak
    if (model.streak.containsKey('streak_count')) await prefs.setInt('streak_count', model.streak['streak_count']);
    if (model.streak.containsKey('last_study_date')) await prefs.setString('last_study_date', model.streak['last_study_date']);
    if (model.streak.containsKey('cards_today')) await prefs.setInt('cards_today', model.streak['cards_today']);
    if (model.streak.containsKey('cards_today_date')) await prefs.setString('cards_today_date', model.streak['cards_today_date']);

    // Settings
    if (model.settings.containsKey('auto_play_thai')) await prefs.setBool('auto_play_thai', model.settings['auto_play_thai']);
    if (model.settings.containsKey('show_phonetics')) await prefs.setBool('show_phonetics', model.settings['show_phonetics']);
    if (model.settings.containsKey('reverse_card')) await prefs.setBool('reverse_card', model.settings['reverse_card']);
    if (model.settings.containsKey('sound_effects')) await prefs.setBool('sound_effects', model.settings['sound_effects']);
    if (model.settings.containsKey('haptics_enabled')) await prefs.setBool('haptics_enabled', model.settings['haptics_enabled']);
    if (model.settings.containsKey('completed_adventure_nodes')) await prefs.setString('completed_adventure_nodes', model.settings['completed_adventure_nodes']);

    await prefs.setString(lastBackupKey, model.timestamp);
    
    // Invalidate providers
    _ref.invalidate(appSettingsStateProvider);
  }
}
