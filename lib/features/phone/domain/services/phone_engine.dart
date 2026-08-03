import '../../../../core/engine/base_engine.dart';
import 'phone_engine_service.dart';

class PhoneEngine extends BaseEngine {
  final PhoneEngineService service;

  PhoneEngine(this.service)
      : super(id: 'engine_phone', name: 'Phone Engine');

  @override
  Future<void> onInitialize() async {
    await service.init();
  }

  @override
  Future<void> onDispose() async {
    await service.dispose();
  }
}
