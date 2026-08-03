import '../health/health_state.dart';
import '../lifecycle/engine_lifecycle_state.dart';
import '../utils/logger/app_logger.dart';

abstract class BaseEngine {
  final String id;
  final String name;
  EngineLifecycleState _state = EngineLifecycleState.created;

  BaseEngine({
    required this.id,
    required this.name,
  });

  EngineLifecycleState get state => _state;

  void setState(EngineLifecycleState newState) {
    _state = newState;
    AppLogger.info('Engine [$name] lifecycle state changed to: ${newState.code}');
  }

  Future<void> initialize() async {
    setState(EngineLifecycleState.initializing);
    try {
      await onInitialize();
      setState(EngineLifecycleState.ready);
    } catch (e, stackTrace) {
      setState(EngineLifecycleState.error);
      AppLogger.error('Engine [$name] initialization failed', e, stackTrace);
      rethrow;
    }
  }

  Future<void> start() async {
    if (_state != EngineLifecycleState.ready && _state != EngineLifecycleState.paused) {
      return;
    }
    try {
      await onStart();
      setState(EngineLifecycleState.running);
    } catch (e, stackTrace) {
      setState(EngineLifecycleState.error);
      AppLogger.error('Engine [$name] start failed', e, stackTrace);
    }
  }

  Future<void> pause() async {
    if (_state == EngineLifecycleState.running) {
      await onPause();
      setState(EngineLifecycleState.paused);
    }
  }

  Future<void> resume() async {
    if (_state == EngineLifecycleState.paused) {
      await onResume();
      setState(EngineLifecycleState.running);
    }
  }

  Future<void> stop() async {
    if (_state == EngineLifecycleState.running || _state == EngineLifecycleState.paused) {
      await onStop();
      setState(EngineLifecycleState.stopped);
    }
  }

  Future<void> dispose() async {
    await stop();
    await onDispose();
    setState(EngineLifecycleState.disposed);
  }

  HealthState getHealth() {
    switch (_state) {
      case EngineLifecycleState.running:
      case EngineLifecycleState.ready:
        return HealthState.healthy;
      case EngineLifecycleState.paused:
        return HealthState.warning;
      case EngineLifecycleState.error:
        return HealthState.critical;
      case EngineLifecycleState.stopped:
      case EngineLifecycleState.disposed:
        return HealthState.offline;
      default:
        return HealthState.unknown;
    }
  }

  // Hook methods for subclass implementation
  Future<void> onInitialize();
  Future<void> onStart() async {}
  Future<void> onPause() async {}
  Future<void> onResume() async {}
  Future<void> onStop() async {}
  Future<void> onDispose() async {}
}
