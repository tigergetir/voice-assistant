import '../bus/event_bus.dart';
import '../engine/base_engine.dart';
import '../registry/engine_registry.dart';
import '../shutdown/shutdown_manager.dart';
import '../startup/startup_manager.dart';

class ApplicationKernel {
  static ApplicationKernel _instance = ApplicationKernel._internal();
  factory ApplicationKernel() => _instance;

  final EngineRegistry _registry;
  EventBus _eventBus;
  late StartupManager _startupManager;
  late ShutdownManager _shutdownManager;
  bool _isInitialized = false;

  ApplicationKernel._internal()
      : _registry = EngineRegistry(),
        _eventBus = EventBus() {
    _startupManager = StartupManager(_registry, _eventBus);
    _shutdownManager = ShutdownManager(_registry, _eventBus);
  }

  static void resetForTesting() {
    _instance = ApplicationKernel._internal();
  }

  EngineRegistry get registry => _registry;
  EventBus get eventBus => _eventBus;
  bool get isInitialized => _isInitialized;

  void registerEngine(BaseEngine engine) {
    _registry.register(engine);
  }

  Future<void> boot() async {
    if (_isInitialized) return;
    await _startupManager.boot();
    _isInitialized = true;
  }

  Future<void> shutdown() async {
    if (!_isInitialized) return;
    await _shutdownManager.shutdown();
    _isInitialized = false;
  }
}
