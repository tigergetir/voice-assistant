import '../../../../core/utils/logger/app_logger.dart';
import '../../../../features/permission/models/jarvis_permission.dart';
import '../../../../features/permission/models/jarvis_permission_status.dart';
import '../../../../features/permission/services/permission_engine.dart';
import '../entities/audio_stream_type.dart';
import '../entities/media_query_payload.dart';
import '../entities/media_result.dart';
import '../entities/media_state_entity.dart';
import '../parser/media_parser.dart';
import '../platform/media_platform_service.dart';
import '../repository/media_repository.dart';

class MediaEngineService {
  final MediaRepository repository;
  final MediaPlatformService platformService;
  final PermissionEngine permissionEngine;

  MediaEngineService({
    required this.repository,
    required this.platformService,
    required this.permissionEngine,
  });

  Future<void> init() async {
    AppLogger.info('MediaEngineService initialized.');
  }

  /// Processes media playback and volume control commands
  Future<MediaResult> processMediaCommand(String commandText) async {
    final stopwatch = Stopwatch()..start();

    // Check Notification listener permission for MediaSession access
    final permissionStatus = await permissionEngine.checkPermission(JarvisPermission.notification);
    if (permissionStatus != JarvisPermissionStatus.granted) {
      stopwatch.stop();
      return MediaResult.failure(
        responseMessage: 'Medya kontrolü yapabilmek için bildirim izni gereklidir.',
        errorMessage: 'Bildirim izni reddedildi.',
        executionTime: stopwatch.elapsed,
        status: 'PERMISSION_DENIED',
      );
    }

    final payload = MediaParser.parse(commandText);

    switch (payload.actionType) {
      case MediaActionType.play:
        return await play(stopwatch);
      case MediaActionType.pause:
      case MediaActionType.stop:
        return await pause(stopwatch);
      case MediaActionType.nextTrack:
        return await nextTrack(stopwatch);
      case MediaActionType.previousTrack:
        return await previousTrack(stopwatch);
      case MediaActionType.setVolume:
        return await setVolume(payload.targetVolumePercent ?? 50, payload.streamType, stopwatch);
      case MediaActionType.volumeUp:
        return await volumeUp(payload.streamType, stopwatch);
      case MediaActionType.volumeDown:
        return await volumeDown(payload.streamType, stopwatch);
      case MediaActionType.playApp:
        return await playApp(payload.targetApp ?? 'Spotify', stopwatch);
      case MediaActionType.getStatus:
        return await getMediaStatusResponse(stopwatch);
      case MediaActionType.unknown:
        stopwatch.stop();
        return MediaResult.failure(
          responseMessage: 'Medya komutu anlaşılamadı. Lütfen "Müziği durdur" veya "Sesi yüzde 50 yap" şeklinde belirtin.',
          errorMessage: 'Tanımlanamayan medya komutu.',
          executionTime: stopwatch.elapsed,
        );
    }
  }

  Future<MediaResult> play(Stopwatch stopwatch) async {
    await platformService.sendMediaKeyEvent('play');
    await repository.updatePlaybackState(true);
    stopwatch.stop();

    return MediaResult.successful(
      responseMessage: 'Müzik oynatılıyor.',
      executionTime: stopwatch.elapsed,
    );
  }

  Future<MediaResult> pause(Stopwatch stopwatch) async {
    await platformService.sendMediaKeyEvent('pause');
    await repository.updatePlaybackState(false);
    stopwatch.stop();

    return MediaResult.successful(
      responseMessage: 'Müzik duraklatıldı.',
      executionTime: stopwatch.elapsed,
    );
  }

  Future<MediaResult> nextTrack(Stopwatch stopwatch) async {
    await platformService.sendMediaKeyEvent('next');
    await repository.updateTrackMetadata(
      title: 'Sonraki Parça',
      artist: 'Medya Oynatıcı',
    );
    stopwatch.stop();

    return MediaResult.successful(
      responseMessage: 'Sonraki şarkıya geçildi.',
      executionTime: stopwatch.elapsed,
    );
  }

  Future<MediaResult> previousTrack(Stopwatch stopwatch) async {
    await platformService.sendMediaKeyEvent('previous');
    await repository.updateTrackMetadata(
      title: 'Önceki Parça',
      artist: 'Medya Oynatıcı',
    );
    stopwatch.stop();

    return MediaResult.successful(
      responseMessage: 'Önceki şarkıya dönüldü.',
      executionTime: stopwatch.elapsed,
    );
  }

  Future<MediaResult> setVolume(int percent, AudioStreamType streamType, Stopwatch stopwatch) async {
    final clamped = percent.clamp(0, 100);
    await platformService.setSystemVolume(clamped, streamType);
    await repository.updateVolume(clamped, streamType: streamType);
    stopwatch.stop();

    return MediaResult.successful(
      responseMessage: '${streamType.label} %$clamped olarak ayarlandı.',
      executionTime: stopwatch.elapsed,
    );
  }

  Future<MediaResult> volumeUp(AudioStreamType streamType, Stopwatch stopwatch) async {
    final current = await repository.getVolume(streamType);
    final target = (current + 15).clamp(0, 100);
    await platformService.setSystemVolume(target, streamType);
    await repository.updateVolume(target, streamType: streamType);
    stopwatch.stop();

    return MediaResult.successful(
      responseMessage: '${streamType.label} %$target seviyesine çıkarıldı.',
      executionTime: stopwatch.elapsed,
    );
  }

  Future<MediaResult> volumeDown(AudioStreamType streamType, Stopwatch stopwatch) async {
    final current = await repository.getVolume(streamType);
    final target = (current - 15).clamp(0, 100);
    await platformService.setSystemVolume(target, streamType);
    await repository.updateVolume(target, streamType: streamType);
    stopwatch.stop();

    return MediaResult.successful(
      responseMessage: '${streamType.label} %$target seviyesine indirildi.',
      executionTime: stopwatch.elapsed,
    );
  }

  Future<MediaResult> playApp(String appName, Stopwatch stopwatch) async {
    await platformService.sendMediaKeyEvent('play');
    await repository.updateTrackMetadata(
      title: '$appName Oynatılıyor',
      artist: appName,
      applicationName: appName,
    );
    await repository.updatePlaybackState(true);
    stopwatch.stop();

    return MediaResult.successful(
      responseMessage: '$appName üzerinden müzik oynatılıyor.',
      executionTime: stopwatch.elapsed,
    );
  }

  Future<MediaResult> getMediaStatusResponse(Stopwatch stopwatch) async {
    final state = await repository.getMediaState();
    stopwatch.stop();

    final statusText = state.isPlaying ? 'Oynatılıyor' : 'Duraklatıldı';
    return MediaResult.successful(
      responseMessage: '${state.applicationName}: "${state.title}" - ${state.artist} ($statusText, Ses: %${state.volume})',
      executionTime: stopwatch.elapsed,
    );
  }

  Future<MediaStateEntity> getCurrentMediaState() async {
    return await repository.getMediaState();
  }

  Future<void> dispose() async {}
}
