class MediaCommandMatch {
  final String action;
  final Map<String, dynamic> params;

  MediaCommandMatch({
    required this.action,
    this.params = const {},
  });
}

class MediaCommandParser {
  static MediaCommandMatch? parse(String text) {
    final lower = text.toLowerCase().trim();

    // 1. Playback controls
    if (lower.contains('oynat') || lower.contains('başlat') || lower.contains('çal')) {
      return MediaCommandMatch(action: 'play');
    }

    if (lower.contains('durdur') || lower.contains('duraklat') || lower.contains('kes')) {
      return MediaCommandMatch(action: 'pause');
    }

    if (lower.contains('sonraki') || lower.contains('ileri')) {
      return MediaCommandMatch(action: 'nextTrack');
    }

    if (lower.contains('önceki') || lower.contains('geri')) {
      return MediaCommandMatch(action: 'previousTrack');
    }

    // 2. Playlist & Album
    if (lower.contains('çalma listesi') || lower.contains('playlist')) {
      return MediaCommandMatch(action: 'openPlaylist');
    }

    if (lower.contains('albüm')) {
      return MediaCommandMatch(action: 'openAlbum');
    }

    // 3. App-specific launch commands
    if (lower.contains('spotify')) {
      return MediaCommandMatch(
        action: 'launchApp',
        params: {'appName': 'Spotify', 'packageName': 'com.spotify.music'},
      );
    }

    if (lower.contains('youtube music')) {
      return MediaCommandMatch(
        action: 'launchApp',
        params: {'appName': 'YouTube Music', 'packageName': 'com.google.android.apps.youtube.music'},
      );
    }

    if (lower.contains('youtube')) {
      return MediaCommandMatch(
        action: 'launchApp',
        params: {'appName': 'YouTube', 'packageName': 'com.google.android.youtube'},
      );
    }

    if (lower.contains('vlc')) {
      return MediaCommandMatch(
        action: 'launchApp',
        params: {'appName': 'VLC', 'packageName': 'org.videolan.vlc'},
      );
    }

    if (lower.contains('poweramp')) {
      return MediaCommandMatch(
        action: 'launchApp',
        params: {'appName': 'Poweramp', 'packageName': 'com.maxmpz.audioplayer'},
      );
    }

    if (lower.contains('samsung music')) {
      return MediaCommandMatch(
        action: 'launchApp',
        params: {'appName': 'Samsung Music', 'packageName': 'com.sec.android.app.music'},
      );
    }

    if (lower.contains('müzik') || lower.contains('medya')) {
      return MediaCommandMatch(
        action: 'launchApp',
        params: {'appName': 'Spotify', 'packageName': 'com.spotify.music'},
      );
    }

    return null;
  }
}
