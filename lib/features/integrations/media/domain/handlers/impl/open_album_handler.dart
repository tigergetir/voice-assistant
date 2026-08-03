import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import '../base_media_handler.dart';
import '../../entities/media_result.dart';

class OpenAlbumHandler implements BaseMediaHandler {
  final PlatformIntentLauncher _launcher;

  OpenAlbumHandler([PlatformIntentLauncher? launcher])
      : _launcher = launcher ?? const PlatformIntentLauncher();

  @override
  String get name => 'OpenAlbumHandler';

  @override
  Future<MediaResult> execute(Map<String, dynamic> params) async {
    final albumName = params['albumName'] as String? ?? 'Albüm';
    const uri = 'spotify:album:4aawyAB9vmqN3uQ7FjRGTy';
    const fallback = 'https://open.spotify.com';

    final success = await _launcher.launchUri(uri, fallbackUrl: fallback);

    if (success) {
      return MediaResult(
        success: true,
        actionName: name,
        message: '$albumName albümü açıldı.',
        deepLinkUri: uri,
      );
    } else {
      return MediaResult.failure(
        actionName: name,
        error: '$albumName albümü açılamadı.',
      );
    }
  }
}
