import '../../domain/entities/media_state_entity.dart';

class MediaStateModel {
  final String id;
  final String applicationName;
  final String packageName;
  final bool isPlaying;
  final String title;
  final String artist;
  final String? album;
  final int durationMs;
  final int positionMs;
  final int volume;
  final int maxVolume;
  final String? artwork;
  final String lastUpdatedIso;

  const MediaStateModel({
    required this.id,
    required this.applicationName,
    required this.packageName,
    required this.isPlaying,
    required this.title,
    required this.artist,
    this.album,
    required this.durationMs,
    required this.positionMs,
    required this.volume,
    required this.maxVolume,
    this.artwork,
    required this.lastUpdatedIso,
  });

  factory MediaStateModel.fromEntity(MediaStateEntity entity) {
    return MediaStateModel(
      id: entity.id,
      applicationName: entity.applicationName,
      packageName: entity.packageName,
      isPlaying: entity.isPlaying,
      title: entity.title,
      artist: entity.artist,
      album: entity.album,
      durationMs: entity.duration.inMilliseconds,
      positionMs: entity.position.inMilliseconds,
      volume: entity.volume,
      maxVolume: entity.maxVolume,
      artwork: entity.artwork,
      lastUpdatedIso: entity.lastUpdated.toIso8601String(),
    );
  }

  MediaStateEntity toEntity() {
    return MediaStateEntity(
      id: id,
      applicationName: applicationName,
      packageName: packageName,
      isPlaying: isPlaying,
      title: title,
      artist: artist,
      album: album,
      duration: Duration(milliseconds: durationMs),
      position: Duration(milliseconds: positionMs),
      volume: volume,
      maxVolume: maxVolume,
      artwork: artwork,
      lastUpdated: DateTime.tryParse(lastUpdatedIso) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'applicationName': applicationName,
      'packageName': packageName,
      'isPlaying': isPlaying,
      'title': title,
      'artist': artist,
      'album': album,
      'durationMs': durationMs,
      'positionMs': positionMs,
      'volume': volume,
      'maxVolume': maxVolume,
      'artwork': artwork,
      'lastUpdatedIso': lastUpdatedIso,
    };
  }

  factory MediaStateModel.fromJson(Map<String, dynamic> json) {
    return MediaStateModel(
      id: json['id'] as String? ?? 'media_0',
      applicationName: json['applicationName'] as String? ?? 'Medya Oynatıcı',
      packageName: json['packageName'] as String? ?? 'com.android.music',
      isPlaying: json['isPlaying'] as bool? ?? false,
      title: json['title'] as String? ?? 'Parça Çalınmıyor',
      artist: json['artist'] as String? ?? 'Bilinmeyen Sanatçı',
      album: json['album'] as String?,
      durationMs: json['durationMs'] as int? ?? 0,
      positionMs: json['positionMs'] as int? ?? 0,
      volume: json['volume'] as int? ?? 50,
      maxVolume: json['maxVolume'] as int? ?? 100,
      artwork: json['artwork'] as String?,
      lastUpdatedIso: json['lastUpdatedIso'] as String? ?? DateTime.now().toIso8601String(),
    );
  }
}
