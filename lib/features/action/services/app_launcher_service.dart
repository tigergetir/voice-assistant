import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/base/base_service.dart';
import '../../../core/utils/logger/app_logger.dart';

/// Result of a Spotify playback attempt, distinguishing a *confirmed* autoplay
/// from a best-effort action that only opened the app/search screen.
enum SpotifyPlaybackStatus { played, openedOnly, premiumRequired, failed }

class SpotifyPlayResult {
  final SpotifyPlaybackStatus status;
  const SpotifyPlayResult(this.status);

  bool get launched => status != SpotifyPlaybackStatus.failed;
  bool get confirmedPlaying => status == SpotifyPlaybackStatus.played;
}

class AppLauncherService extends BaseService {
  static const MethodChannel _nativeChannel = MethodChannel('com.jarvis.assistant/intent');

  @override
  Future<void> onInit() async {
    AppLogger.info('AppLauncherService initialized.');
  }

  /// Checks whether the user has connected their Spotify account (OAuth token).
  /// Only a connected account can use the Web API to guarantee real autoplay —
  /// otherwise playback falls back to opening Spotify's search screen only.
  Future<bool> hasSpotifyToken() async {
    try {
      return await _nativeChannel.invokeMethod<bool>('hasSpotifyToken') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Searches and plays [query] on Spotify.
  ///
  /// Requires the user to have connected their Spotify account (see
  /// [hasSpotifyToken]) and to hold a Premium subscription for a *confirmed*
  /// autoplay via the Web API. Without a connected account this falls back to
  /// opening Spotify's search screen, which does not start playback
  /// automatically — reflected by [SpotifyPlaybackStatus.openedOnly].
  Future<SpotifyPlayResult> playSpotifyQuery(String query, {String? artist, String? track}) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) return const SpotifyPlayResult(SpotifyPlaybackStatus.failed);

    // 1. Primary: native Web API play (confirmed) or MediaStore intent fallback.
    // artist/track (when known, e.g. "spotify - artist - song" input) let the
    // native side use Spotify's field-scoped search for a precise match.
    try {
      final nativeStatus = await _nativeChannel.invokeMethod<String>('playSpotifyQuery', {
        'query': trimmedQuery,
        if (artist != null && artist.isNotEmpty) 'artist': artist,
        if (track != null && track.isNotEmpty) 'track': track,
      });
      switch (nativeStatus) {
        case 'played':
          AppLogger.info('Spotify Web API playback confirmed for: $trimmedQuery');
          return const SpotifyPlayResult(SpotifyPlaybackStatus.played);
        case 'premium_required':
          AppLogger.warning('Spotify playback requires Premium for: $trimmedQuery');
          return const SpotifyPlayResult(SpotifyPlaybackStatus.premiumRequired);
        case 'opened_only':
          AppLogger.info('Spotify opened with search only (no confirmed autoplay) for: $trimmedQuery');
          return const SpotifyPlayResult(SpotifyPlaybackStatus.openedOnly);
      }
    } catch (e) {
      AppLogger.warning('Native Spotify intent error: $e');
    }

    // 2. Fallback: spotify:search: URI scheme (opens Spotify directly, no autoplay guarantee)
    final encodedQuery = Uri.encodeComponent(trimmedQuery);
    final spotifyAppUri = Uri.parse('spotify:search:$encodedQuery');
    try {
      final launched = await launchUrl(spotifyAppUri, mode: LaunchMode.externalApplication);
      if (launched) {
        AppLogger.info('Spotify URI scheme succeeded for: $trimmedQuery');
        return const SpotifyPlayResult(SpotifyPlaybackStatus.openedOnly);
      }
    } catch (e) {
      AppLogger.warning('Spotify URI scheme error: $e');
    }

    // 3. Last resort: open.spotify.com web search
    final spotifyWebUri = Uri.parse('https://open.spotify.com/search/$encodedQuery');
    try {
      final launched = await launchUrl(spotifyWebUri, mode: LaunchMode.externalApplication);
      if (launched) return const SpotifyPlayResult(SpotifyPlaybackStatus.openedOnly);
    } catch (e) {
      AppLogger.warning('Spotify web search error: $e');
    }

    // 4. Guaranteed fallback: Google search query
    final googleWebUri = Uri.parse('https://www.google.com/search?q=spotify+$encodedQuery');
    final googleLaunched = await _safeLaunch(googleWebUri, 'Spotify Google Search: $trimmedQuery');
    return SpotifyPlayResult(
        googleLaunched ? SpotifyPlaybackStatus.openedOnly : SpotifyPlaybackStatus.failed);
  }

  Future<bool> launchApp(String appName, {String? query}) async {
    final nameLower = appName.toLowerCase().trim();

    if (nameLower.contains('spotify')) {
      if (query != null && query.trim().isNotEmpty) {
        return (await playSpotifyQuery(query)).launched;
      } else {
        // No query: just open Spotify app
        try {
          final nativeResult = await _nativeChannel.invokeMethod<bool>(
              'openAppPackage', {'packageName': 'com.spotify.music'});
          if (nativeResult == true) return true;
        } catch (_) {}

        final spotifyAppUri = Uri.parse('spotify:');
        final spotifyWebUri = Uri.parse('https://open.spotify.com');
        return _safeLaunch(spotifyAppUri, 'Spotify App', fallbackUri: spotifyWebUri);
      }
    } else if (nameLower.contains('opera')) {
      try {
        final nativeResult = await _nativeChannel.invokeMethod<bool>('openAppPackage', {'packageName': 'com.opera.browser'});
        if (nativeResult == true) return true;
      } catch (_) {}

      final operaAppUri = Uri.parse('opera:');
      final webUri = Uri.parse('https://www.opera.com');
      return _safeLaunch(operaAppUri, 'Opera Browser', fallbackUri: webUri);
    } else if (nameLower.contains('youtube')) {
      if (query != null && query.trim().isNotEmpty) {
        final encodedQuery = Uri.encodeComponent(query.trim());
        final ytUri = Uri.parse('https://www.youtube.com/results?search_query=$encodedQuery');
        return _safeLaunch(ytUri, 'YouTube Search: $query');
      } else {
        try {
          final nativeResult = await _nativeChannel.invokeMethod<bool>('openAppPackage', {'packageName': 'com.google.android.youtube'});
          if (nativeResult == true) return true;
        } catch (_) {}

        return _safeLaunch(Uri.parse('https://www.youtube.com'), 'YouTube App');
      }
    } else if (nameLower.contains('chrome') || nameLower.contains('browser') || nameLower.contains('tarayici')) {
      try {
        final nativeResult = await _nativeChannel.invokeMethod<bool>('openAppPackage', {'packageName': 'com.opera.browser'});
        if (nativeResult == true) return true;
      } catch (_) {}

      final operaAppUri = Uri.parse('opera:');
      final webUri = Uri.parse('https://www.google.com');
      return _safeLaunch(operaAppUri, 'Browser', fallbackUri: webUri);
    } else if (nameLower.contains('instagram')) {
      try {
        final nativeResult = await _nativeChannel.invokeMethod<bool>('openAppPackage', {'packageName': 'com.instagram.android'});
        if (nativeResult == true) return true;
      } catch (_) {}

      return _safeLaunch(Uri.parse('https://www.instagram.com'), 'Instagram App');
    } else if (nameLower.contains('whatsapp')) {
      try {
        final nativeResult = await _nativeChannel.invokeMethod<bool>('openAppPackage', {'packageName': 'com.whatsapp'});
        if (nativeResult == true) return true;
      } catch (_) {}

      return _safeLaunch(Uri.parse('https://web.whatsapp.com'), 'WhatsApp App');
    } else {
      return _safeLaunch(Uri.parse('https://www.google.com/search?q=$nameLower'), 'App Search: $appName');
    }
  }

  Future<bool> launchCamera() async {
    final uri = Uri.parse('camera:');
    final success = await _safeLaunch(uri, 'Camera');
    if (!success) {
      return _safeLaunch(Uri.parse('https://camera.google.com'), 'Camera Fallback');
    }
    return success;
  }

  Future<bool> launchBrowser(String? url) async {
    final target = url != null && url.isNotEmpty ? url : 'https://www.google.com';
    try {
      final nativeResult = await _nativeChannel.invokeMethod<bool>('openAppPackage', {'packageName': 'com.opera.browser'});
      if (nativeResult == true) return true;
    } catch (_) {}

    final operaUri = Uri.parse('opera:');
    final webUri = Uri.parse(target);
    return _safeLaunch(operaUri, 'Opera Browser', fallbackUri: webUri);
  }

  Future<bool> launchSettings() async {
    final uri = Uri.parse('package:com.android.settings');
    final success = await _safeLaunch(uri, 'Settings');
    if (!success) {
      return _safeLaunch(Uri.parse('https://www.google.com'), 'Settings Fallback');
    }
    return success;
  }

  Future<bool> launchCalculator() async {
    final uri = Uri.parse('calculator:');
    final success = await _safeLaunch(uri, 'Calculator');
    if (!success) {
      return _safeLaunch(Uri.parse('https://www.google.com/search?q=calculator'), 'Calculator Fallback');
    }
    return success;
  }

  Future<bool> launchDialer(String? contact) async {
    final target = contact != null && contact.isNotEmpty ? 'tel:$contact' : 'tel:';
    final uri = Uri.parse(target);
    return _safeLaunch(uri, 'Dialer');
  }

  Future<bool> _safeLaunch(Uri uri, String description, {Uri? fallbackUri}) async {
    try {
      if (await canLaunchUrl(uri)) {
        AppLogger.info('Launching $description via primary URI: $uri');
        final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (launched) return true;
      }
      AppLogger.warning('canLaunchUrl returned false or external launch failed for $description: $uri. Trying direct launch...');
      final directSuccess = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (directSuccess) return true;
    } catch (e) {
      AppLogger.warning('Direct launch error for $description: $e');
    }

    if (fallbackUri != null) {
      try {
        AppLogger.info('Attempting fallback launch for $description: $fallbackUri');
        return await launchUrl(fallbackUri, mode: LaunchMode.externalApplication);
      } catch (e) {
        AppLogger.error('Fallback launch error for $description: $e');
      }
    }
    return false;
  }
}
