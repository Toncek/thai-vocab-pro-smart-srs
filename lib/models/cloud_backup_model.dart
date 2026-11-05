class CloudBackupModel {
  final int schemaVersion;
  final String timestamp;
  
  final List<Map<String, dynamic>> cardProgress;
  final List<Map<String, dynamic>> scriptProgress;
  final Map<String, dynamic> streak;
  final Map<String, dynamic> settings;

  CloudBackupModel({
    required this.schemaVersion,
    required this.timestamp,
    required this.cardProgress,
    required this.scriptProgress,
    required this.streak,
    required this.settings,
  });

  factory CloudBackupModel.fromJson(Map<String, dynamic> json) {
    return CloudBackupModel(
      schemaVersion: json['schemaVersion'] as int? ?? 1,
      timestamp: json['timestamp'] as String? ?? DateTime.now().toIso8601String(),
      cardProgress: List<Map<String, dynamic>>.from(json['cardProgress'] ?? []),
      scriptProgress: List<Map<String, dynamic>>.from(json['scriptProgress'] ?? []),
      streak: Map<String, dynamic>.from(json['streak'] ?? {}),
      settings: Map<String, dynamic>.from(json['settings'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'schemaVersion': schemaVersion,
      'timestamp': timestamp,
      'cardProgress': cardProgress,
      'scriptProgress': scriptProgress,
      'streak': streak,
      'settings': settings,
    };
  }
}
