import '../engine/base_engine.dart';
import '../utils/logger/app_logger.dart';

class EngineRegistry {
  final Map<String, BaseEngine> _engines = {};

  List<BaseEngine> get registeredEngines => List.unmodifiable(_engines.values);

  void register(BaseEngine engine) {
    if (_engines.containsKey(engine.id)) {
      AppLogger.warning('Engine [${engine.name}] with id ${engine.id} is already registered. Overwriting.');
    }
    _engines[engine.id] = engine;
    AppLogger.info('EngineRegistry registered: ${engine.name} (id: ${engine.id})');
  }

  T? getEngine<T extends BaseEngine>(String id) {
    final engine = _engines[id];
    if (engine is T) return engine;
    return null;
  }

  void unregister(String id) {
    _engines.remove(id);
  }

  void clear() {
    _engines.clear();
  }
}
