import '../../../../core/engine/base_engine.dart';
import '../../../../core/utils/logger/app_logger.dart';
import 'intent_engine_service.dart';

class IntentEngine extends BaseEngine {
  final IntentEngineService _service;

  IntentEngine(this._service)
      : super(
          id: 'engine_intent',
          name: 'Intent Intelligence Engine',
        );

  IntentEngineService get service => _service;

  @override
  Future<void> onInitialize() async {
    AppLogger.info('IntentEngine initializing...');
    await _service.init();
  }

  @override
  Future<void> onStart() async {
    AppLogger.info('IntentEngine started.');
  }

  @override
  Future<void> onStop() async {
    AppLogger.info('IntentEngine stopped.');
  }

  @override
  Future<void> onDispose() async {
    await _service.dispose();
  }
}
