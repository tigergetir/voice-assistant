import '../base_app_integration_handler.dart';
import '../../entities/app_info_entity.dart';
import '../../entities/app_integration_action.dart';
import '../../entities/app_integration_result.dart';
import '../../platform/platform_intent_launcher.dart';

class SpotifyIntegrationHandler implements BaseAppIntegrationHandler {
  final PlatformIntentLauncher _launcher;

  SpotifyIntegrationHandler([this._launcher = const PlatformIntentLauncher()]);

  @override
  AppInfoEntity get appInfo => const AppInfoEntity(
        packageName: 'com.spotify.music',
        applicationName: 'Spotify',
        version: '8.9.10',
        installed: true,
        launchable: true,
        supportsShare: true,
        supportsDeepLink: true,
        supportedActions: [
          AppIntegrationAction.launchApp,
          AppIntegrationAction.playMedia,
          AppIntegrationAction.search,
          AppIntegrationAction.openDeepLink,
        ],
      );

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> isInstalled() async => true;

  @override
  bool supportsAction(AppIntegrationAction action) => appInfo.supportedActions.contains(action);

  @override
  Future<AppIntegrationResult> execute(
    AppIntegrationAction action,
    Map<String, dynamic> params,
  ) async {
    final stopwatch = Stopwatch()..start();
    try {
      String uri;
      String? fallbackUrl = 'https://open.spotify.com';

      switch (action) {
        case AppIntegrationAction.playMedia:
        case AppIntegrationAction.search:
          final query = Uri.encodeComponent(params['query'] as String? ?? params['target'] as String? ?? '');
          if (query.isNotEmpty) {
            uri = 'spotify:search:$query';
            fallbackUrl = 'https://open.spotify.com/search/$query';
          } else {
            uri = 'spotify:';
          }
          break;
        case AppIntegrationAction.openDeepLink:
          uri = params['uri'] as String? ?? 'spotify:';
          break;
        case AppIntegrationAction.launchApp:
        default:
          uri = 'spotify:';
          break;
      }

      final success = await _launcher.launchUri(uri, fallbackUrl: fallbackUrl);
      stopwatch.stop();

      return success
          ? AppIntegrationResult.success(
              action: action,
              packageName: appInfo.packageName,
              message: 'Spotify başlatıldı.',
              deepLinkUri: uri,
              executionTime: stopwatch.elapsed,
            )
          : AppIntegrationResult.failure(
              action: action,
              packageName: appInfo.packageName,
              message: 'Spotify başlatılamadı.',
              executionTime: stopwatch.elapsed,
            );
    } catch (e) {
      stopwatch.stop();
      return AppIntegrationResult.failure(
        action: action,
        packageName: appInfo.packageName,
        message: 'Spotify hatası: $e',
        error: e.toString(),
        executionTime: stopwatch.elapsed,
      );
    }
  }

  @override
  Future<void> dispose() async {}
}
