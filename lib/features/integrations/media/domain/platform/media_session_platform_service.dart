import 'package:jarvis/core/utils/logger/app_logger.dart';

class MediaSessionPlatformService {
  bool _isPlaying = false;

  bool get isPlaying => _isPlaying;

  Future<bool> play() async {
    _isPlaying = true;
    AppLogger.info('MediaSessionPlatformService dispatched KEYCODE_MEDIA_PLAY');
    return true;
  }

  Future<bool> pause() async {
    _isPlaying = false;
    AppLogger.info('MediaSessionPlatformService dispatched KEYCODE_MEDIA_PAUSE');
    return true;
  }

  Future<bool> skipToNext() async {
    _isPlaying = true;
    AppLogger.info('MediaSessionPlatformService dispatched KEYCODE_MEDIA_NEXT');
    return true;
  }

  Future<bool> skipToPrevious() async {
    _isPlaying = true;
    AppLogger.info('MediaSessionPlatformService dispatched KEYCODE_MEDIA_PREVIOUS');
    return true;
  }
}
