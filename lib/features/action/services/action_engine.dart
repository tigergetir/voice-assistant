import '../../../core/engine/base_engine.dart';
import 'action_engine_service.dart';

class ActionEngine extends BaseEngine {
  final ActionEngineService service;

  ActionEngine(this.service)
      : super(id: 'engine_action', name: 'Action Engine');

  @override
  Future<void> onInitialize() async {
    await service.init();
  }

  @override
  Future<void> onDispose() async {
    await service.dispose();
  }
}
