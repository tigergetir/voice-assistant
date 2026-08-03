import '../../../core/engine/base_engine.dart';
import 'voice_service.dart';

class VoiceEngine extends BaseEngine {
  final VoiceService voiceService;

  VoiceEngine(this.voiceService)
      : super(id: 'engine_voice', name: 'Voice Engine');

  @override
  Future<void> onInitialize() async {
    await voiceService.init();
  }

  @override
  Future<void> onDispose() async {
    await voiceService.dispose();
  }
}
