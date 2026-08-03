class PerformanceSnapshotModel {
  final double memoryUsageMb;
  final double cpuLoadPercentage;
  final int appUptimeMs;
  final int commandLatencyMs;
  final int intentResolutionMs;
  final int workflowLatencyMs;
  final int platformChannelLatencyMs;
  final DateTime timestamp;

  const PerformanceSnapshotModel({
    required this.memoryUsageMb,
    required this.cpuLoadPercentage,
    required this.appUptimeMs,
    required this.commandLatencyMs,
    required this.intentResolutionMs,
    required this.workflowLatencyMs,
    required this.platformChannelLatencyMs,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'memoryUsageMb': memoryUsageMb,
      'cpuLoadPercentage': cpuLoadPercentage,
      'appUptimeMs': appUptimeMs,
      'commandLatencyMs': commandLatencyMs,
      'intentResolutionMs': intentResolutionMs,
      'workflowLatencyMs': workflowLatencyMs,
      'platformChannelLatencyMs': platformChannelLatencyMs,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory PerformanceSnapshotModel.fromJson(Map<String, dynamic> json) {
    return PerformanceSnapshotModel(
      memoryUsageMb: (json['memoryUsageMb'] as num).toDouble(),
      cpuLoadPercentage: (json['cpuLoadPercentage'] as num).toDouble(),
      appUptimeMs: json['appUptimeMs'] as int,
      commandLatencyMs: json['commandLatencyMs'] as int,
      intentResolutionMs: json['intentResolutionMs'] as int,
      workflowLatencyMs: json['workflowLatencyMs'] as int,
      platformChannelLatencyMs: json['platformChannelLatencyMs'] as int,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}
