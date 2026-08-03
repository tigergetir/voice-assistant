import '../../../core/engine/base_engine.dart';
import 'jarvis_background_service.dart';

class BackgroundEngine extends BaseEngine {
  final JarvisBackgroundService service;

  BackgroundEngine(this.service)
      : super(id: 'engine_background', name: 'Background Service Engine');

  @override
  Future<void> onInitialize() async {
    await service.init();
  }

  @override
  Future<void> onDispose() async {
    await service.stopService();
    await service.dispose();
  }
}
