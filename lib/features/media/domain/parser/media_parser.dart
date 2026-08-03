import '../entities/audio_stream_type.dart';
import '../entities/media_query_payload.dart';

abstract final class MediaParser {
  /// Parses raw command string into MediaQueryPayload
  static MediaQueryPayload parse(String rawCommand) {
    if (rawCommand.trim().isEmpty) {
      return const MediaQueryPayload(actionType: MediaActionType.unknown);
    }

    final text = rawCommand.replaceAll('’', "'").replaceAll(RegExp(r'[.!?]+$'), '').trim();
    final lower = text.toLowerCase();

    // 1. Audio Stream Type Detection
    AudioStreamType streamType = AudioStreamType.media;
    if (lower.contains('zil sesi') || lower.contains('zil sesini')) {
      streamType = AudioStreamType.ring;
    } else if (lower.contains('bildirim sesi') || lower.contains('bildirim sesini')) {
      streamType = AudioStreamType.notification;
    } else if (lower.contains('alarm sesi') || lower.contains('alarm sesini')) {
      streamType = AudioStreamType.alarm;
    }

    // 2. Play / Pause / Next / Previous Action Detection
    if (lower.contains('durdur') || lower.contains('duraklat') || lower.contains('kapat') || lower.contains('kes')) {
      return MediaQueryPayload(actionType: MediaActionType.pause, streamType: streamType);
    }
    if (lower.contains('oynat') || lower.contains('başlat') || lower.contains('devam et') || lower.contains('çal')) {
      if (lower.contains('spotify')) {
        return MediaQueryPayload(actionType: MediaActionType.playApp, targetApp: 'Spotify', streamType: streamType);
      } else if (lower.contains('youtube')) {
        return MediaQueryPayload(actionType: MediaActionType.playApp, targetApp: 'YouTube', streamType: streamType);
      }
      return MediaQueryPayload(actionType: MediaActionType.play, streamType: streamType);
    }
    if (lower.contains('sonraki') || lower.contains('ilerlet') || lower.contains('diğer şarkı') || lower.contains('diğer parça')) {
      return MediaQueryPayload(actionType: MediaActionType.nextTrack, streamType: streamType);
    }
    if (lower.contains('önceki') || lower.contains('geriye') || lower.contains('geçmiş')) {
      return MediaQueryPayload(actionType: MediaActionType.previousTrack, streamType: streamType);
    }

    // 3. Volume Adjustments Detection
    if (lower.contains('sesi kıs') || lower.contains('sesini kıs') || lower.contains('azalt')) {
      return MediaQueryPayload(actionType: MediaActionType.volumeDown, volumeDelta: -15, streamType: streamType);
    }
    if (lower.contains('sesi aç') || lower.contains('sesini aç') || lower.contains('yükselt') || lower.contains('arttır')) {
      return MediaQueryPayload(actionType: MediaActionType.volumeUp, volumeDelta: 15, streamType: streamType);
    }

    // 4. Percentage Volume Setting
    final digitMatch = RegExp(r'(?:yüzde|%)\s*(\d{1,3})').firstMatch(lower);
    if (digitMatch != null) {
      final vol = int.tryParse(digitMatch.group(1)!);
      if (vol != null && vol >= 0 && vol <= 100) {
        return MediaQueryPayload(
          actionType: MediaActionType.setVolume,
          targetVolumePercent: vol,
          streamType: streamType,
        );
      }
    }

    // Turkish text word percentage parsing
    if (lower.contains('yüzde elli') || lower.contains('yüzde 50')) {
      return MediaQueryPayload(actionType: MediaActionType.setVolume, targetVolumePercent: 50, streamType: streamType);
    } else if (lower.contains('yüzde yüz') || lower.contains('yüzde 100') || lower.contains('tam ses')) {
      return MediaQueryPayload(actionType: MediaActionType.setVolume, targetVolumePercent: 100, streamType: streamType);
    } else if (lower.contains('yüzde yetmiş') || lower.contains('yüzde 70')) {
      return MediaQueryPayload(actionType: MediaActionType.setVolume, targetVolumePercent: 70, streamType: streamType);
    } else if (lower.contains('yüzde seksen') || lower.contains('yüzde 80')) {
      return MediaQueryPayload(actionType: MediaActionType.setVolume, targetVolumePercent: 80, streamType: streamType);
    } else if (lower.contains('yüzde otuz') || lower.contains('yüzde 30')) {
      return MediaQueryPayload(actionType: MediaActionType.setVolume, targetVolumePercent: 30, streamType: streamType);
    } else if (lower.contains('sessiz') || lower.contains('sessize al') || lower.contains('yüzde sıfır')) {
      return MediaQueryPayload(actionType: MediaActionType.setVolume, targetVolumePercent: 0, streamType: streamType);
    }

    if (lower.contains('medya durumu') || lower.contains('ne çalıyor') || lower.contains('hangi şarkı')) {
      return MediaQueryPayload(actionType: MediaActionType.getStatus, streamType: streamType);
    }

    return MediaQueryPayload(actionType: MediaActionType.unknown, streamType: streamType);
  }
}
