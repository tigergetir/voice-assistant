import '../bus/event_bus.dart';
import '../events/jarvis_event.dart';
import '../events/jarvis_event_type.dart';
import '../registry/engine_registry.dart';
import '../utils/logger/app_logger.dart';

class StartupManager {
  final EngineRegistry _registry;
  final EventBus _eventBus;

  StartupManager(this._registry, this._eventBus);

  Future<void> boot() async {
    AppLogger.info('--- JARVIS Application Kernel Boot Sequence Started ---');

    // 1. Logger is already active
    // 2. EventBus ready
    // 3. Initialize all registered engines in sequence
    for (final engine in _registry.registeredEngines) {
      AppLogger.info('Booting engine: ${engine.name}...');
      await engine.initialize();
      await engine.start();
    }

    // Publish ApplicationStarted event
    _eventBus.publish(
      JarvisEvent(
        sourceEngine: 'APPLICATION_KERNEL',
        targetEngine: 'ALL',
        eventType: JarvisEventType.applicationStarted,
        payload: {'status': 'READY', 'enginesCount': _registry.registeredEngines.length},
      ),
    );

    AppLogger.info('--- JARVIS Application Kernel Boot Sequence Complete ---');
  }
}
