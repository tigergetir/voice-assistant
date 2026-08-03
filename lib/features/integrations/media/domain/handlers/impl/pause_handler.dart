import '../../platform/media_session_platform_service.dart';
import '../base_media_handler.dart';
import '../../entities/media_result.dart';

class PauseHandler implements BaseMediaHandler {
  final MediaSessionPlatformService _platformService;

  PauseHandler([MediaSessionPlatformService? platformService])
      : _platformService = platformService ?? MediaSessionPlatformService();

  @override
  String get name => 'PauseHandler';

  @override
  Future<MediaResult> execute(Map<String, dynamic> params) async {
    final success = await _platformService.pause();

    if (success) {
      return MediaResult(
        success: true,
        actionName: name,
        message: 'Medya oynatma duraklatıldı.',
        playbackState: 'PAUSED',
      );
    } else {
      return MediaResult.failure(
        actionName: name,
        error: 'Duraklatma komutu gönderilemedi.',
      );
    }
  }
}
