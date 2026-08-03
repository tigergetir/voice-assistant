import 'package:jarvis/core/engine/base_engine.dart';
import 'media_engine_service.dart';

class MediaIntegrationEngine extends BaseEngine {
  final MediaEngineService service;

  MediaIntegrationEngine(this.service)
      : super(
          id: 'engine_media_integration',
          name: 'Media Integration Engine',
        );

  @override
  Future<void> onInitialize() async {
    // Engine lifecycle initialization
  }

  @override
  Future<void> onDispose() async {
    // Engine lifecycle cleanup
  }
}
