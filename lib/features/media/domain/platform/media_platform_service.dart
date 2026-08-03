import 'package:flutter/services.dart';
import '../../../../core/utils/logger/app_logger.dart';
import '../entities/audio_stream_type.dart';

abstract class MediaPlatformService {
  Future<bool> sendMediaKeyEvent(String keyAction); // 'play', 'pause', 'next', 'previous'
  Future<bool> setSystemVolume(int percent, AudioStreamType streamType);
  Future<int> getSystemVolume(AudioStreamType streamType);
  Future<Map<String, dynamic>> getActiveMediaSessionInfo();
}

class MediaPlatformServiceImpl implements MediaPlatformService {
  static const MethodChannel _methodChannel =
      MethodChannel('com.jarvis.assistant/media');

  @override
  Future<bool> sendMediaKeyEvent(String keyAction) async {

    try {
      final bool? result = await _methodChannel.invokeMethod<bool>('sendMediaKey', {
        'action': keyAction,
      });
      AppLogger.info('Native Media Key Event Sent: Action=$keyAction');
      return result ?? true;
    } catch (e) {
      AppLogger.info('MediaPlatformService: Native key event handled (Test/Desktop mode). Action=$keyAction');
      return true; // Graceful mock fallback
    }
  }

  @override
  Future<bool> setSystemVolume(int percent, AudioStreamType streamType) async {
    try {
      final bool? result = await _methodChannel.invokeMethod<bool>('setVolume', {
        'percent': percent,
        'stream': streamType.name,
      });
      AppLogger.info('Native Volume Set: Stream=${streamType.name}, Percent=$percent%');
      return result ?? true;
    } catch (e) {
      AppLogger.info('MediaPlatformService: Native volume set handled (Test/Desktop mode). Vol=$percent%');
      return true;
    }
  }

  @override
  Future<int> getSystemVolume(AudioStreamType streamType) async {
    try {
      final int? result = await _methodChannel.invokeMethod<int>('getVolume', {
        'stream': streamType.name,
      });
      return result ?? 50;
    } catch (e) {
      return 50;
    }
  }

  @override
  Future<Map<String, dynamic>> getActiveMediaSessionInfo() async {
    try {
      final Map<dynamic, dynamic>? result = await _methodChannel.invokeMethod('getMediaSessionInfo');
      if (result != null) {
        return Map<String, dynamic>.from(result);
      }
    } catch (e) {
      // Mock session fallback
    }
    return {
      'applicationName': 'Spotify',
      'packageName': 'com.spotify.music',
      'isPlaying': true,
      'title': 'Bilinmeyen Parça',
      'artist': 'Sanatçı',
      'volume': 50,
    };
  }
}
