import '../../platform/media_session_platform_service.dart';
import '../base_media_handler.dart';
import '../../entities/media_result.dart';

class PlayHandler implements BaseMediaHandler {
  final MediaSessionPlatformService _platformService;

  PlayHandler([MediaSessionPlatformService? platformService])
      : _platformService = platformService ?? MediaSessionPlatformService();

  @override
  String get name => 'PlayHandler';

  @override
  Future<MediaResult> execute(Map<String, dynamic> params) async {
    final success = await _platformService.play();

    if (success) {
      return MediaResult(
        success: true,
        actionName: name,
        message: 'Medya oynatma başlatıldı.',
        playbackState: 'PLAYING',
      );
    } else {
      return MediaResult.failure(
        actionName: name,
        error: 'Oynatma komutu gönderilemedi.',
      );
    }
  }
}
