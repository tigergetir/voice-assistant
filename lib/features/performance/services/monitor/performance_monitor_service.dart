import 'dart:async';
import '../../domain/models/performance_metrics_model.dart';
import '../../domain/repositories/performance_repository_interface.dart';

class PerformanceMonitorService {
  final IPerformanceRepository _repository;
  PerformanceMetricsModel _currentSnapshot = PerformanceMetricsModel.initial();

  PerformanceMonitorService({required IPerformanceRepository repository})
      : _repository = repository;

  PerformanceMetricsModel get currentSnapshot => _currentSnapshot;

  Future<PerformanceMetricsModel> collectMetrics({
    double? cpu,
    double? ram,
    int? batteryLevel,
    bool? isCharging,
    bool? isPowerSaveMode,
    int? commandLatencyMs,
    int? workflowDurationMs,
    int? activeServices,
  }) async {
    _currentSnapshot = _currentSnapshot.copyWith(
      cpuUsagePercent: cpu ?? _currentSnapshot.cpuUsagePercent,
      ramUsageMb: ram ?? _currentSnapshot.ramUsageMb,
      batteryLevel: batteryLevel ?? _currentSnapshot.batteryLevel,
      isCharging: isCharging ?? _currentSnapshot.isCharging,
      isPowerSaveMode: isPowerSaveMode ?? _currentSnapshot.isPowerSaveMode,
      lastCommandDurationMs: commandLatencyMs ?? _currentSnapshot.lastCommandDurationMs,
      lastWorkflowDurationMs: workflowDurationMs ?? _currentSnapshot.lastWorkflowDurationMs,
      activeServiceCount: activeServices ?? _currentSnapshot.activeServiceCount,
      timestamp: DateTime.now(),
    );

    await _repository.saveSnapshot(_currentSnapshot);
    return _currentSnapshot;
  }
}
