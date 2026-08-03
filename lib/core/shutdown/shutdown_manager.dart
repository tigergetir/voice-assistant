import '../bus/event_bus.dart';
import '../events/jarvis_event.dart';
import '../events/jarvis_event_type.dart';
import '../registry/engine_registry.dart';
import '../utils/logger/app_logger.dart';

class ShutdownManager {
  final EngineRegistry _registry;
  final EventBus _eventBus;

  ShutdownManager(this._registry, this._eventBus);

  Future<void> shutdown() async {
    AppLogger.info('--- JARVIS Application Kernel Safe Shutdown Sequence Started ---');

    _eventBus.publish(
      JarvisEvent(
        sourceEngine: 'APPLICATION_KERNEL',
        targetEngine: 'ALL',
        eventType: JarvisEventType.applicationStopped,
      ),
    );

    // Stop and dispose registered engines in reverse order
    final engines = _registry.registeredEngines.reversed.toList();
    for (final engine in engines) {
      AppLogger.info('Shutting down engine: ${engine.name}...');
      await engine.dispose();
    }

    _registry.clear();
    _eventBus.dispose();

    AppLogger.info('--- JARVIS Application Kernel Safe Shutdown Complete ---');
  }
}
