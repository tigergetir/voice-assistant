import '../base_app_integration_handler.dart';
import '../../entities/app_info_entity.dart';
import '../../entities/app_integration_action.dart';
import '../../entities/app_integration_result.dart';
import '../../platform/platform_intent_launcher.dart';

class XIntegrationHandler implements BaseAppIntegrationHandler {
  final PlatformIntentLauncher _launcher;

  XIntegrationHandler([this._launcher = const PlatformIntentLauncher()]);

  @override
  AppInfoEntity get appInfo => const AppInfoEntity(
        packageName: 'com.twitter.android',
        applicationName: 'X (Twitter)',
        version: '10.30.0',
        installed: true,
        launchable: true,
        supportsShare: true,
        supportsDeepLink: true,
        supportedActions: [
          AppIntegrationAction.launchApp,
          AppIntegrationAction.openProfile,
          AppIntegrationAction.shareText,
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
      String? fallbackUrl = 'https://x.com';

      switch (action) {
        case AppIntegrationAction.openProfile:
          final username = (params['username'] as String? ?? params['target'] as String? ?? '').replaceAll('@', '');
          if (username.isNotEmpty) {
            uri = 'twitter://user?screen_name=$username';
            fallbackUrl = 'https://x.com/$username';
          } else {
            uri = 'twitter://timeline';
          }
          break;
        case AppIntegrationAction.shareText:
          final text = Uri.encodeComponent(params['text'] as String? ?? '');
          uri = 'twitter://post?message=$text';
          fallbackUrl = 'https://x.com/intent/tweet?text=$text';
          break;
        case AppIntegrationAction.openDeepLink:
          uri = params['uri'] as String? ?? 'twitter://timeline';
          break;
        case AppIntegrationAction.launchApp:
        default:
          uri = 'twitter://timeline';
          fallbackUrl = 'https://x.com';
          break;
      }

      final success = await _launcher.launchUri(uri, fallbackUrl: fallbackUrl);
      stopwatch.stop();

      return success
          ? AppIntegrationResult.success(
              action: action,
              packageName: appInfo.packageName,
              message: 'X (Twitter) açıldı.',
              deepLinkUri: uri,
              executionTime: stopwatch.elapsed,
            )
          : AppIntegrationResult.failure(
              action: action,
              packageName: appInfo.packageName,
              message: 'X (Twitter) açılamadı.',
              executionTime: stopwatch.elapsed,
            );
    } catch (e) {
      stopwatch.stop();
      return AppIntegrationResult.failure(
        action: action,
        packageName: appInfo.packageName,
        message: 'X hatası: $e',
        error: e.toString(),
        executionTime: stopwatch.elapsed,
      );
    }
  }

  @override
  Future<void> dispose() async {}
}
