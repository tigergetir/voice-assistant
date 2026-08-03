import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/bus/event_bus.dart';
import 'package:jarvis/features/performance/repository/performance_repository.dart';
import 'package:jarvis/features/performance/services/battery/battery_manager.dart';
import 'package:jarvis/features/performance/services/memory/memory_manager.dart';
import 'package:jarvis/features/performance/services/monitor/performance_monitor_service.dart';
import 'package:jarvis/features/performance/services/performance_optimization_engine.dart';
import 'package:jarvis/features/performance/services/scheduler/task_scheduler.dart';

void main() {
  late PerformanceOptimizationEngine engine;
  late PerformanceMonitorService monitorService;
  late BatteryManager batteryManager;
  late MemoryManager memoryManager;
  late TaskScheduler taskScheduler;
  late PerformanceRepository repository;
  late EventBus eventBus;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    eventBus = EventBus();
    repository = PerformanceRepository();
    monitorService = PerformanceMonitorService(repository: repository);
    batteryManager = BatteryManager();
    memoryManager = MemoryManager();
    taskScheduler = TaskScheduler(eventBus: eventBus);

    engine = PerformanceOptimizationEngine(
      monitorService: monitorService,
      batteryManager: batteryManager,
      memoryManager: memoryManager,
      taskScheduler: taskScheduler,
      eventBus: eventBus,
    );

    await engine.initialize();
  });

  tearDown(() async {
    await engine.dispose();
    eventBus.dispose();
  });

  test('PerformanceOptimizationEngine initializes with correct metadata', () {
    expect(engine.id, equals('engine_performance_optimization'));
    expect(engine.name, equals('Performance & Battery Optimization Engine'));
  });

  test('generatePerformanceReport returns comprehensive metric map', () {
    final report = engine.generatePerformanceReport();
    expect(report.containsKey('cpu'), isTrue);
    expect(report.containsKey('ram'), isTrue);
    expect(report.containsKey('battery'), isTrue);
    expect(report.containsKey('queuedTasks'), isTrue);
  });
}
