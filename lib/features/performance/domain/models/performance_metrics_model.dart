import 'package:equatable/equatable.dart';

class PerformanceMetricsModel extends Equatable {
  final double cpuUsagePercent;
  final double ramUsageMb;
  final int batteryLevel;
  final bool isCharging;
  final bool isPowerSaveMode;
  final int lastCommandDurationMs;
  final int lastWorkflowDurationMs;
  final int activeServiceCount;
  final DateTime timestamp;

  const PerformanceMetricsModel({
    required this.cpuUsagePercent,
    required this.ramUsageMb,
    required this.batteryLevel,
    required this.isCharging,
    required this.isPowerSaveMode,
    required this.lastCommandDurationMs,
    required this.lastWorkflowDurationMs,
    required this.activeServiceCount,
    required this.timestamp,
  });

  factory PerformanceMetricsModel.initial() {
    return PerformanceMetricsModel(
      cpuUsagePercent: 12.4,
      ramUsageMb: 84.5,
      batteryLevel: 85,
      isCharging: false,
      isPowerSaveMode: false,
      lastCommandDurationMs: 45,
      lastWorkflowDurationMs: 120,
      activeServiceCount: 26,
      timestamp: DateTime.now(),
    );
  }

  PerformanceMetricsModel copyWith({
    double? cpuUsagePercent,
    double? ramUsageMb,
    int? batteryLevel,
    bool? isCharging,
    bool? isPowerSaveMode,
    int? lastCommandDurationMs,
    int? lastWorkflowDurationMs,
    int? activeServiceCount,
    DateTime? timestamp,
  }) {
    return PerformanceMetricsModel(
      cpuUsagePercent: cpuUsagePercent ?? this.cpuUsagePercent,
      ramUsageMb: ramUsageMb ?? this.ramUsageMb,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      isCharging: isCharging ?? this.isCharging,
      isPowerSaveMode: isPowerSaveMode ?? this.isPowerSaveMode,
      lastCommandDurationMs: lastCommandDurationMs ?? this.lastCommandDurationMs,
      lastWorkflowDurationMs: lastWorkflowDurationMs ?? this.lastWorkflowDurationMs,
      activeServiceCount: activeServiceCount ?? this.activeServiceCount,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  List<Object?> get props => [
        cpuUsagePercent,
        ramUsageMb,
        batteryLevel,
        isCharging,
        isPowerSaveMode,
        lastCommandDurationMs,
        lastWorkflowDurationMs,
        activeServiceCount,
        timestamp,
      ];
}
