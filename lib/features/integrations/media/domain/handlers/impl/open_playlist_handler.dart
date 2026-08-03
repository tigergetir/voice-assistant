import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import '../base_media_handler.dart';
import '../../entities/media_result.dart';

class OpenPlaylistHandler implements BaseMediaHandler {
  final PlatformIntentLauncher _launcher;

  OpenPlaylistHandler([PlatformIntentLauncher? launcher])
      : _launcher = launcher ?? const PlatformIntentLauncher();

  @override
  String get name => 'OpenPlaylistHandler';

  @override
  Future<MediaResult> execute(Map<String, dynamic> params) async {
    final playlistName = params['playlistName'] as String? ?? 'Favoriler';
    const uri = 'spotify:user:spotify:playlist:37i9dQZF1DXcBWIGoYBM5M';
    const fallback = 'https://open.spotify.com/genre/workout';

    final success = await _launcher.launchUri(uri, fallbackUrl: fallback);

    if (success) {
      return MediaResult(
        success: true,
        actionName: name,
        message: '$playlistName çalma listesi açıldı.',
        deepLinkUri: uri,
      );
    } else {
      return MediaResult.failure(
        actionName: name,
        error: '$playlistName çalma listesi açılamadı.',
      );
    }
  }
}
