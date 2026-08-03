import '../base_app_integration_handler.dart';
import '../../entities/app_info_entity.dart';
import '../../entities/app_integration_action.dart';
import '../../entities/app_integration_result.dart';
import '../../platform/platform_intent_launcher.dart';

class InstagramIntegrationHandler implements BaseAppIntegrationHandler {
  final PlatformIntentLauncher _launcher;

  InstagramIntegrationHandler([this._launcher = const PlatformIntentLauncher()]);

  @override
  AppInfoEntity get appInfo => const AppInfoEntity(
        packageName: 'com.instagram.android',
        applicationName: 'Instagram',
        version: '320.0',
        installed: true,
        launchable: true,
        supportsShare: true,
        supportsDeepLink: true,
        supportedActions: [
          AppIntegrationAction.launchApp,
          AppIntegrationAction.openProfile,
          AppIntegrationAction.shareImage,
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
      String? fallbackUrl = 'https://www.instagram.com';

      switch (action) {
        case AppIntegrationAction.openProfile:
          final username = (params['username'] as String? ?? params['target'] as String? ?? '').replaceAll('@', '');
          if (username.isNotEmpty) {
            uri = 'instagram://user?username=$username';
            fallbackUrl = 'https://www.instagram.com/$username';
          } else {
            uri = 'instagram://app';
          }
          break;
        case AppIntegrationAction.openDeepLink:
          uri = params['uri'] as String? ?? 'instagram://app';
          break;
        case AppIntegrationAction.launchApp:
        default:
          uri = 'instagram://app';
          fallbackUrl = 'https://www.instagram.com';
          break;
      }

      final success = await _launcher.launchUri(uri, fallbackUrl: fallbackUrl);
      stopwatch.stop();

      return success
          ? AppIntegrationResult.success(
              action: action,
              packageName: appInfo.packageName,
              message: 'Instagram açıldı.',
              deepLinkUri: uri,
              executionTime: stopwatch.elapsed,
            )
          : AppIntegrationResult.failure(
              action: action,
              packageName: appInfo.packageName,
              message: 'Instagram açılamadı.',
              executionTime: stopwatch.elapsed,
            );
    } catch (e) {
      stopwatch.stop();
      return AppIntegrationResult.failure(
        action: action,
        packageName: appInfo.packageName,
        message: 'Instagram hatası: $e',
        error: e.toString(),
        executionTime: stopwatch.elapsed,
      );
    }
  }

  @override
  Future<void> dispose() async {}
}
