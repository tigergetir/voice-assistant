enum EngineHealthStatus { ok, warning, critical }

class EngineHealthModel {
  final String engineId;
  final String engineName;
  final EngineHealthStatus status;
  final String details;
  final DateTime lastCheckTime;

  const EngineHealthModel({
    required this.engineId,
    required this.engineName,
    required this.status,
    required this.details,
    required this.lastCheckTime,
  });

  Map<String, dynamic> toJson() {
    return {
      'engineId': engineId,
      'engineName': engineName,
      'status': status.name.toUpperCase(),
      'details': details,
      'lastCheckTime': lastCheckTime.toIso8601String(),
    };
  }

  factory EngineHealthModel.fromJson(Map<String, dynamic> json) {
    return EngineHealthModel(
      engineId: json['engineId'] as String,
      engineName: json['engineName'] as String,
      status: EngineHealthStatus.values.firstWhere(
        (s) => s.name.toUpperCase() == (json['status'] as String).toUpperCase(),
        orElse: () => EngineHealthStatus.ok,
      ),
      details: json['details'] as String,
      lastCheckTime: DateTime.parse(json['lastCheckTime'] as String),
    );
  }
}
