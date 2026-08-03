import '../../../../core/engine/base_engine.dart';
import 'automation_engine_service.dart';

class AutomationEngine extends BaseEngine {
  final AutomationEngineService service;

  AutomationEngine(this.service)
      : super(id: 'engine_automation', name: 'Automation Engine');

  @override
  Future<void> onInitialize() async {
    await service.init();
  }

  @override
  Future<void> onDispose() async {
    await service.dispose();
  }
}
