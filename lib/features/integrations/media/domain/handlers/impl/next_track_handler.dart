import '../../platform/media_session_platform_service.dart';
import '../base_media_handler.dart';
import '../../entities/media_result.dart';

class NextTrackHandler implements BaseMediaHandler {
  final MediaSessionPlatformService _platformService;

  NextTrackHandler([MediaSessionPlatformService? platformService])
      : _platformService = platformService ?? MediaSessionPlatformService();

  @override
  String get name => 'NextTrackHandler';

  @override
  Future<MediaResult> execute(Map<String, dynamic> params) async {
    final success = await _platformService.skipToNext();

    if (success) {
      return MediaResult(
        success: true,
        actionName: name,
        message: 'Sonraki şarkıya geçildi.',
        playbackState: 'PLAYING',
      );
    } else {
      return MediaResult.failure(
        actionName: name,
        error: 'Sonraki şarkıya geçilemedi.',
      );
    }
  }
}
