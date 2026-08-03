import '../../../../core/engine/base_engine.dart';
import 'media_engine_service.dart';

class MediaEngine extends BaseEngine {
  final MediaEngineService service;

  MediaEngine(this.service)
      : super(id: 'engine_media', name: 'Media Engine');

  @override
  Future<void> onInitialize() async {
    await service.init();
  }

  @override
  Future<void> onDispose() async {
    await service.dispose();
  }
}
