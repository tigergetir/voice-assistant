import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/kernel/application_kernel.dart';
import '../../domain/models/performance_metrics_model.dart';
import '../../repository/performance_repository.dart';
import '../../services/battery/battery_manager.dart';
import '../../services/memory/memory_manager.dart';
import '../../services/monitor/performance_monitor_service.dart';
import '../../services/performance_optimization_engine.dart';
import '../../services/scheduler/task_scheduler.dart';

final performanceRepositoryProvider = Provider<PerformanceRepository>((ref) {
  return PerformanceRepository();
});

final performanceMonitorServiceProvider = Provider<PerformanceMonitorService>((ref) {
  final repo = ref.watch(performanceRepositoryProvider);
  return PerformanceMonitorService(repository: repo);
});

final batteryManagerProvider = Provider<BatteryManager>((ref) {
  return BatteryManager();
});

final memoryManagerProvider = Provider<MemoryManager>((ref) {
  return MemoryManager();
});

final taskSchedulerProvider = Provider<TaskScheduler>((ref) {
  final kernel = ApplicationKernel();
  return TaskScheduler(eventBus: kernel.eventBus);
});

final performanceOptimizationEngineProvider =
    Provider<PerformanceOptimizationEngine>((ref) {
  final monitor = ref.watch(performanceMonitorServiceProvider);
  final battery = ref.watch(batteryManagerProvider);
  final memory = ref.watch(memoryManagerProvider);
  final scheduler = ref.watch(taskSchedulerProvider);
  final kernel = ApplicationKernel();

  return PerformanceOptimizationEngine(
    monitorService: monitor,
    batteryManager: battery,
    memoryManager: memory,
    taskScheduler: scheduler,
    eventBus: kernel.eventBus,
  );
});

class PerformanceOptimizationState {
  final PerformanceMetricsModel metrics;
  final Map<String, dynamic> report;
  final List<String> suggestions;

  const PerformanceOptimizationState({
    required this.metrics,
    this.report = const {},
    this.suggestions = const [],
  });

  PerformanceOptimizationState copyWith({
    PerformanceMetricsModel? metrics,
    Map<String, dynamic>? report,
    List<String>? suggestions,
  }) {
    return PerformanceOptimizationState(
      metrics: metrics ?? this.metrics,
      report: report ?? this.report,
      suggestions: suggestions ?? this.suggestions,
    );
  }
}

class PerformanceOptimizationController extends StateNotifier<PerformanceOptimizationState> {
  final PerformanceOptimizationEngine _engine;

  PerformanceOptimizationController(this._engine)
      : super(PerformanceOptimizationState(metrics: PerformanceMetricsModel.initial())) {
    refreshMetrics();
  }

  Future<void> refreshMetrics() async {
    final updated = await _engine.evaluateAndOptimize();
    final report = _engine.generatePerformanceReport();
    final suggestions = _engine.batteryManager.getOptimizationSuggestions();

    state = state.copyWith(
      metrics: updated,
      report: report,
      suggestions: suggestions,
    );
  }

  void trimMemoryCache() {
    _engine.memoryManager.trimCache();
    refreshMetrics();
  }
}

final performanceOptimizationControllerProvider = StateNotifierProvider<
    PerformanceOptimizationController, PerformanceOptimizationState>((ref) {
  final engine = ref.watch(performanceOptimizationEngineProvider);
  return PerformanceOptimizationController(engine);
});
