import '../base_app_integration_handler.dart';
import '../../entities/app_info_entity.dart';
import '../../entities/app_integration_action.dart';
import '../../entities/app_integration_result.dart';
import '../../platform/platform_intent_launcher.dart';

class YouTubeIntegrationHandler implements BaseAppIntegrationHandler {
  final PlatformIntentLauncher _launcher;

  YouTubeIntegrationHandler([this._launcher = const PlatformIntentLauncher()]);

  @override
  AppInfoEntity get appInfo => const AppInfoEntity(
        packageName: 'com.google.android.youtube',
        applicationName: 'YouTube',
        version: '19.10.0',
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
      String? fallbackUrl = 'https://www.youtube.com';

      switch (action) {
        case AppIntegrationAction.playMedia:
        case AppIntegrationAction.search:
          final query = Uri.encodeComponent(params['query'] as String? ?? params['target'] as String? ?? '');
          if (query.isNotEmpty) {
            uri = 'https://www.youtube.com/results?search_query=$query';
            fallbackUrl = uri;
          } else {
            uri = 'vnd.youtube://';
          }
          break;
        case AppIntegrationAction.openDeepLink:
          uri = params['uri'] as String? ?? 'vnd.youtube://';
          break;
        case AppIntegrationAction.launchApp:
        default:
          uri = 'vnd.youtube://';
          break;
      }

      final success = await _launcher.launchUri(uri, fallbackUrl: fallbackUrl);
      stopwatch.stop();

      return success
          ? AppIntegrationResult.success(
              action: action,
              packageName: appInfo.packageName,
              message: 'YouTube başlatıldı.',
              deepLinkUri: uri,
              executionTime: stopwatch.elapsed,
            )
          : AppIntegrationResult.failure(
              action: action,
              packageName: appInfo.packageName,
              message: 'YouTube başlatılamadı.',
              executionTime: stopwatch.elapsed,
            );
    } catch (e) {
      stopwatch.stop();
      return AppIntegrationResult.failure(
        action: action,
        packageName: appInfo.packageName,
        message: 'YouTube hatası: $e',
        error: e.toString(),
        executionTime: stopwatch.elapsed,
      );
    }
  }

  @override
  Future<void> dispose() async {}
}
