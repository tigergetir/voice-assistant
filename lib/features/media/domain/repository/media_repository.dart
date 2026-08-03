import '../entities/audio_stream_type.dart';
import '../entities/media_state_entity.dart';

abstract class MediaRepository {
  Future<MediaStateEntity> getMediaState();
  Future<void> updateMediaState(MediaStateEntity state);
  Future<void> updatePlaybackState(bool isPlaying);
  Future<void> updateTrackMetadata({
    required String title,
    required String artist,
    String? album,
    String? applicationName,
  });
  Future<void> updateVolume(int volumePercent, {AudioStreamType streamType = AudioStreamType.media});
  Future<int> getVolume(AudioStreamType streamType);
}
