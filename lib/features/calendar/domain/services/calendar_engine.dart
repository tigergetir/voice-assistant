import '../../../../core/engine/base_engine.dart';
import 'calendar_engine_service.dart';

class CalendarEngine extends BaseEngine {
  final CalendarEngineService service;

  CalendarEngine(this.service)
      : super(id: 'engine_calendar', name: 'Calendar Engine');

  @override
  Future<void> onInitialize() async {
    await service.init();
  }

  @override
  Future<void> onDispose() async {
    await service.dispose();
  }
}
