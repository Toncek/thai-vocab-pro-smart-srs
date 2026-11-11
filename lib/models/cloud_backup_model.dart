class CloudBackupModel {
  final int schemaVersion;
  final String timestamp;

  final List<Map<String, dynamic>> cardProgress;
  final List<Map<String, dynamic>> sentenceProgress;
  final List<Map<String, dynamic>> scriptProgress;
  final List<Map<String, dynamic>> storyProgress;
  final List<Map<String, dynamic>> npcAffinity;
  final List<Map<String, dynamic>> storyJournalEntries;
  final Map<String, dynamic> streak;
  final Map<String, dynamic> settings;

  CloudBackupModel({
    required this.schemaVersion,
    required this.timestamp,
    required this.cardProgress,
    this.sentenceProgress = const [],
    required this.scriptProgress,
    this.storyProgress = const [],
    this.npcAffinity = const [],
    this.storyJournalEntries = const [],
    required this.streak,
    required this.settings,
  });

  factory CloudBackupModel.fromJson(Map<String, dynamic> json) {
    return CloudBackupModel(
      schemaVersion: json['schemaVersion'] as int? ?? 1,
      timestamp:
          json['timestamp'] as String? ?? DateTime.now().toIso8601String(),
      cardProgress: List<Map<String, dynamic>>.from(json['cardProgress'] ?? []),
      sentenceProgress:
          List<Map<String, dynamic>>.from(json['sentenceProgress'] ?? []),
      scriptProgress:
          List<Map<String, dynamic>>.from(json['scriptProgress'] ?? []),
      storyProgress:
          List<Map<String, dynamic>>.from(json['storyProgress'] ?? []),
      npcAffinity: List<Map<String, dynamic>>.from(json['npcAffinity'] ?? []),
      storyJournalEntries:
          List<Map<String, dynamic>>.from(json['storyJournalEntries'] ?? []),
      streak: Map<String, dynamic>.from(json['streak'] ?? {}),
      settings: Map<String, dynamic>.from(json['settings'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'schemaVersion': schemaVersion,
      'timestamp': timestamp,
      'cardProgress': cardProgress,
      'sentenceProgress': sentenceProgress,
      'scriptProgress': scriptProgress,
      'storyProgress': storyProgress,
      'npcAffinity': npcAffinity,
      'storyJournalEntries': storyJournalEntries,
      'streak': streak,
      'settings': settings,
    };
  }
}
