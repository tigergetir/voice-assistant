import 'package:equatable/equatable.dart';

class MediaStateEntity extends Equatable {
  final String id;
  final String applicationName;
  final String packageName;
  final bool isPlaying;
  final String title;
  final String artist;
  final String? album;
  final Duration duration;
  final Duration position;
  final int volume; // 0..100 percentage
  final int maxVolume;
  final String? artwork;
  final DateTime lastUpdated;

  const MediaStateEntity({
    required this.id,
    this.applicationName = 'Medya Oynatıcı',
    this.packageName = 'com.android.music',
    this.isPlaying = false,
    this.title = 'Parça Çalınmıyor',
    this.artist = 'Bilinmeyen Sanatçı',
    this.album,
    this.duration = Duration.zero,
    this.position = Duration.zero,
    this.volume = 50,
    this.maxVolume = 100,
    this.artwork,
    required this.lastUpdated,
  });

  MediaStateEntity copyWith({
    String? id,
    String? applicationName,
    String? packageName,
    bool? isPlaying,
    String? title,
    String? artist,
    String? album,
    Duration? duration,
    Duration? position,
    int? volume,
    int? maxVolume,
    String? artwork,
    DateTime? lastUpdated,
  }) {
    return MediaStateEntity(
      id: id ?? this.id,
      applicationName: applicationName ?? this.applicationName,
      packageName: packageName ?? this.packageName,
      isPlaying: isPlaying ?? this.isPlaying,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      duration: duration ?? this.duration,
      position: position ?? this.position,
      volume: volume ?? this.volume,
      maxVolume: maxVolume ?? this.maxVolume,
      artwork: artwork ?? this.artwork,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [
        id,
        applicationName,
        packageName,
        isPlaying,
        title,
        artist,
        album,
        duration,
        position,
        volume,
        maxVolume,
        artwork,
        lastUpdated,
      ];
}
