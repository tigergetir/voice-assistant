import '../../../../core/engine/base_engine.dart';
import 'contact_engine_service.dart';

class ContactEngine extends BaseEngine {
  final ContactEngineService service;

  ContactEngine(this.service)
      : super(id: 'engine_contact', name: 'Contact Engine');

  @override
  Future<void> onInitialize() async {
    await service.init();
  }

  @override
  Future<void> onDispose() async {
    await service.dispose();
  }
}
