import '../../../../core/engine/base_engine.dart';
import 'sms_engine_service.dart';

class SMSEngine extends BaseEngine {
  final SMSEngineService service;

  SMSEngine(this.service)
      : super(id: 'engine_sms', name: 'SMS Engine');

  @override
  Future<void> onInitialize() async {
    await service.init();
  }

  @override
  Future<void> onDispose() async {
    await service.dispose();
  }
}
