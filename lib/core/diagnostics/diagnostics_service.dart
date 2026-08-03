import '../health/health_monitor.dart';
import '../health/health_state.dart';
import '../kernel/application_kernel.dart';

class SystemDiagnosticsModel {
  final int runningEnginesCount;
  final Map<String, String> engineStates;
  final HealthState overallHealth;
  final int totalEventsCount;
  final String lastEventSummary;
  final String appVersion;

  const SystemDiagnosticsModel({
    required this.runningEnginesCount,
    required this.engineStates,
    required this.overallHealth,
    required this.totalEventsCount,
    required this.lastEventSummary,
    required this.appVersion,
  });
}

class DiagnosticsService {
  final ApplicationKernel _kernel;
  final HealthMonitor _healthMonitor;

  DiagnosticsService(this._kernel) : _healthMonitor = HealthMonitor(_kernel);

  SystemDiagnosticsModel getDiagnosticsSnapshot() {
    final engines = _kernel.registry.registeredEngines;
    final engineStates = <String, String>{};

    for (final engine in engines) {
      engineStates[engine.name] = engine.state.code;
    }

    final lastEvent = _kernel.eventBus.lastEvent;
    final lastEventSummary = lastEvent != null
        ? '${lastEvent.eventType.code} (${lastEvent.sourceEngine})'
        : 'Henüz olay saptanmadı';

    return SystemDiagnosticsModel(
      runningEnginesCount: engines.length,
      engineStates: engineStates,
      overallHealth: _healthMonitor.checkOverallHealth(),
      totalEventsCount: _kernel.eventBus.eventCount,
      lastEventSummary: lastEventSummary,
      appVersion: 'JARVIS v1.0.0 (Build 1)',
    );
  }
}
