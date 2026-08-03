enum LogLevel { debug, info, warning, error }

class DeveloperLogEntry {
  final String id;
  final DateTime timestamp;
  final String module;
  final LogLevel level;
  final String message;
  final Map<String, dynamic>? payload;
  final bool isSuccess;

  const DeveloperLogEntry({
    required this.id,
    required this.timestamp,
    required this.module,
    required this.level,
    required this.message,
    this.payload,
    this.isSuccess = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'module': module,
      'level': level.name.toUpperCase(),
      'message': message,
      'payload': payload,
      'isSuccess': isSuccess,
    };
  }

  factory DeveloperLogEntry.fromJson(Map<String, dynamic> json) {
    return DeveloperLogEntry(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      module: json['module'] as String,
      level: LogLevel.values.firstWhere(
        (l) => l.name.toUpperCase() == (json['level'] as String).toUpperCase(),
        orElse: () => LogLevel.info,
      ),
      message: json['message'] as String,
      payload: json['payload'] != null ? Map<String, dynamic>.from(json['payload'] as Map) : null,
      isSuccess: json['isSuccess'] as bool? ?? true,
    );
  }
}
