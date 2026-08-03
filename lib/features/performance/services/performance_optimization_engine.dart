import 'dart:async';

import '../../../../core/bus/event_bus.dart';
import '../../../../core/engine/base_engine.dart';
import '../../../../core/events/jarvis_event.dart';
import '../../../../core/events/jarvis_event_type.dart';
import '../../../../core/utils/logger/app_logger.dart';
import '../domain/models/performance_metrics_model.dart';
import 'battery/battery_manager.dart';
import 'memory/memory_manager.dart';
import 'monitor/performance_monitor_service.dart';
import 'scheduler/task_scheduler.dart';

class PerformanceOptimizationEngine extends BaseEngine {
  final PerformanceMonitorService monitorService;
  final BatteryManager batteryManager;
  final MemoryManager memoryManager;
  final TaskScheduler taskScheduler;
  final EventBus? eventBus;

  Timer? _periodicMonitorTimer;

  PerformanceOptimizationEngine({
    required this.monitorService,
    required this.batteryManager,
    required this.memoryManager,
    required this.taskScheduler,
    this.eventBus,
  }) : super(
          id: 'engine_performance_optimization',
          name: 'Performance & Battery Optimization Engine',
        );

  @override
  Future<void> onInitialize() async {
    _startPeriodicMonitoring();
    AppLogger.info('PerformanceOptimizationEngine initialized successfully.');
  }

  void _startPeriodicMonitoring() {
    _periodicMonitorTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      evaluateAndOptimize();
    });
  }

  Future<PerformanceMetricsModel> evaluateAndOptimize() async {
    final metrics = await monitorService.collectMetrics(
      batteryLevel: batteryManager.batteryLevel,
      isCharging: batteryManager.isCharging,
      isPowerSaveMode: batteryManager.isPowerSaveMode,
    );

    if (memoryManager.isHighMemoryUsage(metrics.ramUsageMb)) {
      memoryManager.trimCache();
      eventBus?.publish(
        JarvisEvent(
          eventType: JarvisEventType.highMemoryUsage,
          sourceEngine: id,
          targetEngine: 'Kernel',
          payload: {'ramUsageMb': metrics.ramUsageMb, 'action': 'Cache Trimmed'},
        ),
      );
    }

    if (batteryManager.isLowBattery) {
      eventBus?.publish(
        JarvisEvent(
          eventType: JarvisEventType.batteryLow,
          sourceEngine: id,
          targetEngine: 'Kernel',
          payload: {'batteryLevel': metrics.batteryLevel, 'action': 'Throttling Active'},
        ),
      );
    }

    return metrics;
  }

  Map<String, dynamic> generatePerformanceReport() {
    final current = monitorService.currentSnapshot;
    return {
      'engine': name,
      'cpu': '${current.cpuUsagePercent}%',
      'ram': '${current.ramUsageMb} MB',
      'battery': '${current.batteryLevel}% (Charging: ${current.isCharging})',
      'powerSaveMode': current.isPowerSaveMode,
      'commandLatency': '${current.lastCommandDurationMs} ms',
      'workflowDuration': '${current.lastWorkflowDurationMs} ms',
      'activeServices': current.activeServiceCount,
      'queuedTasks': taskScheduler.queueLength,
      'suggestions': batteryManager.getOptimizationSuggestions(),
    };
  }

  @override
  Future<void> onDispose() async {
    _periodicMonitorTimer?.cancel();
    taskScheduler.cancelAllPendingTasks();
    AppLogger.info('PerformanceOptimizationEngine disposed.');
  }
}
