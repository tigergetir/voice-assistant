import '../../platform/media_session_platform_service.dart';
import '../base_media_handler.dart';
import '../../entities/media_result.dart';

class PreviousTrackHandler implements BaseMediaHandler {
  final MediaSessionPlatformService _platformService;

  PreviousTrackHandler([MediaSessionPlatformService? platformService])
      : _platformService = platformService ?? MediaSessionPlatformService();

  @override
  String get name => 'PreviousTrackHandler';

  @override
  Future<MediaResult> execute(Map<String, dynamic> params) async {
    final success = await _platformService.skipToPrevious();

    if (success) {
      return MediaResult(
        success: true,
        actionName: name,
        message: 'Önceki şarkıya dönüldü.',
        playbackState: 'PLAYING',
      );
    } else {
      return MediaResult.failure(
        actionName: name,
        error: 'Önceki şarkıya dönülemedi.',
      );
    }
  }
}
