import '../../domain/entities/audio_stream_type.dart';
import '../../domain/entities/media_state_entity.dart';
import '../../domain/repository/media_repository.dart';
import '../../../../core/utils/logger/app_logger.dart';

class MediaRepositoryImpl implements MediaRepository {
  MediaStateEntity _currentState = MediaStateEntity(
    id: 'media_active',
    applicationName: 'Spotify',
    packageName: 'com.spotify.music',
    isPlaying: false,
    title: 'Çalınan Şarkı Yok',
    artist: 'Sanatçı',
    volume: 50,
    maxVolume: 100,
    lastUpdated: DateTime.now(),
  );

  final Map<AudioStreamType, int> _volumes = {
    AudioStreamType.media: 50,
    AudioStreamType.ring: 70,
    AudioStreamType.notification: 70,
    AudioStreamType.alarm: 80,
  };

  @override
  Future<MediaStateEntity> getMediaState() async {
    return _currentState;
  }

  @override
  Future<void> updateMediaState(MediaStateEntity state) async {
    _currentState = state;
    _volumes[AudioStreamType.media] = state.volume;
    AppLogger.info('Media State Updated: App="${state.applicationName}", Title="${state.title}", Playing=${state.isPlaying}, Vol=${state.volume}%');
  }

  @override
  Future<void> updatePlaybackState(bool isPlaying) async {
    _currentState = _currentState.copyWith(
      isPlaying: isPlaying,
      lastUpdated: DateTime.now(),
    );
    AppLogger.info('Media Playback State Updated: Playing=$isPlaying');
  }

  @override
  Future<void> updateTrackMetadata({
    required String title,
    required String artist,
    String? album,
    String? applicationName,
  }) async {
    _currentState = _currentState.copyWith(
      title: title,
      artist: artist,
      album: album ?? _currentState.album,
      applicationName: applicationName ?? _currentState.applicationName,
      lastUpdated: DateTime.now(),
    );
    AppLogger.info('Media Track Updated: "$title" by $artist');
  }

  @override
  Future<void> updateVolume(int volumePercent, {AudioStreamType streamType = AudioStreamType.media}) async {
    final clamped = volumePercent.clamp(0, 100);
    _volumes[streamType] = clamped;
    if (streamType == AudioStreamType.media) {
      _currentState = _currentState.copyWith(
        volume: clamped,
        lastUpdated: DateTime.now(),
      );
    }
    AppLogger.info('Media Volume Updated: Stream=${streamType.label}, Vol=$clamped%');
  }

  @override
  Future<int> getVolume(AudioStreamType streamType) async {
    return _volumes[streamType] ?? 50;
  }
}
