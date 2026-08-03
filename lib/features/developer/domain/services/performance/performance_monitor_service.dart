import 'package:jarvis/features/developer/data/models/performance_snapshot_model.dart';

class PerformanceMonitorService {
  final DateTime _startTime = DateTime.now();

  int _lastCommandLatencyMs = 45;
  int _lastIntentResolutionMs = 12;
  int _lastWorkflowLatencyMs = 180;
  int _lastPlatformChannelLatencyMs = 8;

  void recordCommandLatency(int ms) => _lastCommandLatencyMs = ms;
  void recordIntentResolution(int ms) => _lastIntentResolutionMs = ms;
  void recordWorkflowLatency(int ms) => _lastWorkflowLatencyMs = ms;
  void recordPlatformChannelLatency(int ms) => _lastPlatformChannelLatencyMs = ms;

  PerformanceSnapshotModel getSnapshot() {
    final uptimeMs = DateTime.now().difference(_startTime).inMilliseconds;
    // Simulated/estimated memory footprint (MB) based on uptime and loaded modules
    final memoryMb = 48.5 + ((uptimeMs / 60000.0) * 0.2).clamp(0.0, 32.0);

    return PerformanceSnapshotModel(
      memoryUsageMb: double.parse(memoryMb.toStringAsFixed(1)),
      cpuLoadPercentage: 2.4,
      appUptimeMs: uptimeMs,
      commandLatencyMs: _lastCommandLatencyMs,
      intentResolutionMs: _lastIntentResolutionMs,
      workflowLatencyMs: _lastWorkflowLatencyMs,
      platformChannelLatencyMs: _lastPlatformChannelLatencyMs,
      timestamp: DateTime.now(),
    );
  }
}
