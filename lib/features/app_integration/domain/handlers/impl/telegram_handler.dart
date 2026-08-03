import '../base_app_integration_handler.dart';
import '../../entities/app_info_entity.dart';
import '../../entities/app_integration_action.dart';
import '../../entities/app_integration_result.dart';
import '../../platform/platform_intent_launcher.dart';

class TelegramIntegrationHandler implements BaseAppIntegrationHandler {
  final PlatformIntentLauncher _launcher;

  TelegramIntegrationHandler([this._launcher = const PlatformIntentLauncher()]);

  @override
  AppInfoEntity get appInfo => const AppInfoEntity(
        packageName: 'org.telegram.messenger',
        applicationName: 'Telegram',
        version: '10.5.0',
        installed: true,
        launchable: true,
        supportsShare: true,
        supportsDeepLink: true,
        supportedActions: [
          AppIntegrationAction.launchApp,
          AppIntegrationAction.openChat,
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
      String? fallbackUrl = 'https://t.me';

      switch (action) {
        case AppIntegrationAction.openChat:
        case AppIntegrationAction.openProfile:
          final username = params['username'] as String? ?? params['target'] as String? ?? '';
          if (username.isNotEmpty) {
            final cleanUser = username.replaceAll('@', '');
            uri = 'tg://resolve?domain=$cleanUser';
            fallbackUrl = 'https://t.me/$cleanUser';
          } else {
            uri = 'tg://msg';
          }
          break;
        case AppIntegrationAction.shareText:
          final text = Uri.encodeComponent(params['text'] as String? ?? '');
          uri = 'tg://msg?text=$text';
          fallbackUrl = 'https://t.me/share/url?url=$text';
          break;
        case AppIntegrationAction.openDeepLink:
          uri = params['uri'] as String? ?? 'tg://resolve';
          break;
        case AppIntegrationAction.launchApp:
        default:
          uri = 'tg://resolve';
          break;
      }

      final success = await _launcher.launchUri(uri, fallbackUrl: fallbackUrl);
      stopwatch.stop();

      return success
          ? AppIntegrationResult.success(
              action: action,
              packageName: appInfo.packageName,
              message: 'Telegram başarıyla açıldı.',
              deepLinkUri: uri,
              executionTime: stopwatch.elapsed,
            )
          : AppIntegrationResult.failure(
              action: action,
              packageName: appInfo.packageName,
              message: 'Telegram açılamadı.',
              executionTime: stopwatch.elapsed,
            );
    } catch (e) {
      stopwatch.stop();
      return AppIntegrationResult.failure(
        action: action,
        packageName: appInfo.packageName,
        message: 'Telegram hatası: $e',
        error: e.toString(),
        executionTime: stopwatch.elapsed,
      );
    }
  }

  @override
  Future<void> dispose() async {}
}
