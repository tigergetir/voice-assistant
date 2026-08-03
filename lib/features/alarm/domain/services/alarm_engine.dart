import '../../../../core/engine/base_engine.dart';
import 'alarm_engine_service.dart';

class AlarmEngine extends BaseEngine {
  final AlarmEngineService service;

  AlarmEngine(this.service)
      : super(id: 'engine_alarm', name: 'Alarm & Reminder Engine');

  @override
  Future<void> onInitialize() async {
    await service.init();
  }

  @override
  Future<void> onDispose() async {
    await service.dispose();
  }
}
