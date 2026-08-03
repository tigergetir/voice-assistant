import '../../../../core/engine/base_engine.dart';
import 'notification_engine_service.dart';

class NotificationEngine extends BaseEngine {
  final NotificationEngineService service;

  NotificationEngine(this.service)
      : super(id: 'engine_notification', name: 'Notification Engine');

  @override
  Future<void> onInitialize() async {
    await service.init();
  }

  @override
  Future<void> onDispose() async {
    await service.dispose();
  }
}
