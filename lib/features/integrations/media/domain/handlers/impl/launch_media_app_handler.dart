import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import '../base_media_handler.dart';
import '../../entities/media_result.dart';

class LaunchMediaAppHandler implements BaseMediaHandler {
  final PlatformIntentLauncher _launcher;

  LaunchMediaAppHandler([PlatformIntentLauncher? launcher])
      : _launcher = launcher ?? const PlatformIntentLauncher();

  @override
  String get name => 'LaunchMediaAppHandler';

  @override
  Future<MediaResult> execute(Map<String, dynamic> params) async {
    final packageName = params['packageName'] as String? ?? 'com.spotify.music';
    final appName = params['appName'] as String? ?? 'Medya Uygulaması';

    final success = await _launcher.launchAppPackage(packageName);

    if (success) {
      return MediaResult(
        success: true,
        actionName: name,
        message: '$appName başarıyla açıldı.',
        activeApp: appName,
      );
    } else {
      return MediaResult.failure(
        actionName: name,
        error: '$appName başlatılamadı.',
      );
    }
  }
}
