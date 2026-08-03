import '../../../../core/engine/base_engine.dart';
import 'device_control_engine_service.dart';

class DeviceControlEngine extends BaseEngine {
  final DeviceControlEngineService service;

  DeviceControlEngine(this.service)
      : super(id: 'engine_device_control', name: 'Device Control Engine');

  @override
  Future<void> onInitialize() async {
    await service.init();
  }

  @override
  Future<void> onDispose() async {
    await service.dispose();
  }
}
