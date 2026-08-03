import 'package:equatable/equatable.dart';
import 'audio_stream_type.dart';

enum MediaActionType {
  play,
  pause,
  stop,
  nextTrack,
  previousTrack,
  setVolume,
  volumeUp,
  volumeDown,
  getStatus,
  playApp,
  unknown,
}

class MediaQueryPayload extends Equatable {
  final MediaActionType actionType;
  final int? targetVolumePercent;
  final int volumeDelta; // e.g. +10 or -10
  final AudioStreamType streamType;
  final String? targetApp;

  const MediaQueryPayload({
    required this.actionType,
    this.targetVolumePercent,
    this.volumeDelta = 0,
    this.streamType = AudioStreamType.media,
    this.targetApp,
  });

  @override
  List<Object?> get props => [
        actionType,
        targetVolumePercent,
        volumeDelta,
        streamType,
        targetApp,
      ];
}
