import '../../../core/engine/base_engine.dart';
import 'response_engine_service.dart';

class ResponseEngine extends BaseEngine {
  final ResponseEngineService service;

  ResponseEngine(this.service)
      : super(id: 'engine_response', name: 'Response Engine');

  @override
  Future<void> onInitialize() async {
    await service.init();
  }

  @override
  Future<void> onDispose() async {
    await service.dispose();
  }
}
