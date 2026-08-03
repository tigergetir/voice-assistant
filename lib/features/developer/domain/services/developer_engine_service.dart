import 'package:jarvis/core/bus/event_bus.dart';
import 'package:jarvis/core/events/jarvis_event.dart';
import 'package:jarvis/core/events/jarvis_event_type.dart';
import 'package:jarvis/core/kernel/application_kernel.dart';
import 'package:jarvis/core/utils/logger/app_logger.dart';
import 'package:jarvis/features/developer/data/models/developer_log_entry.dart';
import 'package:jarvis/features/developer/data/models/engine_health_model.dart';
import 'package:jarvis/features/developer/data/models/performance_snapshot_model.dart';
import 'package:jarvis/features/developer/data/repository/developer_log_repository.dart';
import 'diagnostics/health_check_service.dart';
import 'export/log_exporter_service.dart';
import 'logger/event_logger.dart';
import 'logger/i_event_logger.dart';
import 'performance/performance_monitor_service.dart';

class DeveloperEngineService {
  final EventBus eventBus;
  final IEventLogger logger;
  final HealthCheckService healthCheckService;
  final PerformanceMonitorService performanceMonitor;
  final LogExporterService exporter;

  DeveloperEngineService(
    this.eventBus,
    ApplicationKernel kernel, [
    IEventLogger? customLogger,
    HealthCheckService? customHealthCheck,
    PerformanceMonitorService? customPerfMon,
    LogExporterService? customExporter,
  ])  : logger = customLogger ?? EventLogger(DeveloperLogRepository(), eventBus),
        healthCheckService = customHealthCheck ?? HealthCheckService(kernel),
        performanceMonitor = customPerfMon ?? PerformanceMonitorService(),
        exporter = customExporter ?? LogExporterService();

  List<EngineHealthModel> runHealthChecks() {
    final healthList = healthCheckService.checkAllEngines();
    eventBus.publish(JarvisEvent(
      eventType: JarvisEventType.diagnosticsCheckCompleted,
      sourceEngine: 'DEVELOPER_ENGINE',
      payload: {
        'totalEngines': healthList.length,
        'healthyEngines': healthList.where((h) => h.status == EngineHealthStatus.ok).length,
      },
    ));
    return healthList;
  }

  PerformanceSnapshotModel getPerformanceSnapshot() {
    return performanceMonitor.getSnapshot();
  }

  String exportLogs(List<DeveloperLogEntry> logs, ExportFormat format) {
    final exportedContent = exporter.exportLogs(logs, format);
    eventBus.publish(JarvisEvent(
      eventType: JarvisEventType.logsExported,
      sourceEngine: 'DEVELOPER_ENGINE',
      payload: {
        'format': format.name.toUpperCase(),
        'count': logs.length,
      },
    ));
    AppLogger.info('DeveloperEngineService exported ${logs.length} logs as ${format.name.toUpperCase()}');
    return exportedContent;
  }

  void addManualLog(String module, LogLevel level, String message, [Map<String, dynamic>? payload]) {
    final entry = DeveloperLogEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      timestamp: DateTime.now(),
      module: module,
      level: level,
      message: message,
      payload: payload,
    );
    logger.log(entry);
    eventBus.publish(JarvisEvent(
      eventType: JarvisEventType.developerLogCreated,
      sourceEngine: 'DEVELOPER_ENGINE',
      payload: {'logId': entry.id, 'module': module},
    ));
  }
}
