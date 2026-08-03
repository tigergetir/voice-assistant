import '../base_app_integration_handler.dart';
import '../../entities/app_info_entity.dart';
import '../../entities/app_integration_action.dart';
import '../../entities/app_integration_result.dart';
import '../../platform/platform_intent_launcher.dart';

class WhatsAppIntegrationHandler implements BaseAppIntegrationHandler {
  final PlatformIntentLauncher _launcher;
  bool _isInitialized = false;

  WhatsAppIntegrationHandler([this._launcher = const PlatformIntentLauncher()]);

  @override
  AppInfoEntity get appInfo => const AppInfoEntity(
        packageName: 'com.whatsapp',
        applicationName: 'WhatsApp',
        version: '2.24.1.0',
        installed: true,
        launchable: true,
        supportsShare: true,
        supportsDeepLink: true,
        supportedActions: [
          AppIntegrationAction.launchApp,
          AppIntegrationAction.openChat,
          AppIntegrationAction.shareText,
          AppIntegrationAction.shareImage,
          AppIntegrationAction.openDeepLink,
        ],
      );

  @override
  Future<void> initialize() async {
    _isInitialized = true;
  }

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
    if (!supportsAction(action)) {
      return AppIntegrationResult.failure(
        action: action,
        packageName: appInfo.packageName,
        message: 'WhatsApp bu işlemi (${action.label}) desteklemiyor.',
        executionTime: stopwatch.elapsed,
      );
    }

    try {
      String uri;
      String? fallbackUrl = 'https://play.google.com/store/apps/details?id=${appInfo.packageName}';

      switch (action) {
        case AppIntegrationAction.openChat:
          final phone = params['phone'] as String? ?? params['target'] as String? ?? '';
          final text = Uri.encodeComponent(params['text'] as String? ?? '');
          if (phone.isNotEmpty) {
            uri = 'whatsapp://send?phone=$phone&text=$text';
            fallbackUrl = 'https://wa.me/$phone?text=$text';
          } else {
            uri = 'whatsapp://send?text=$text';
            fallbackUrl = 'https://web.whatsapp.com';
          }
          break;
        case AppIntegrationAction.shareText:
          final text = Uri.encodeComponent(params['text'] as String? ?? '');
          uri = 'whatsapp://send?text=$text';
          fallbackUrl = 'https://web.whatsapp.com';
          break;
        case AppIntegrationAction.openDeepLink:
          uri = params['uri'] as String? ?? 'whatsapp://app';
          break;
        case AppIntegrationAction.launchApp:
        default:
          uri = 'whatsapp://app';
          fallbackUrl = 'https://web.whatsapp.com';
          break;
      }

      final success = await _launcher.launchUri(uri, fallbackUrl: fallbackUrl);
      stopwatch.stop();

      if (success) {
        return AppIntegrationResult.success(
          action: action,
          packageName: appInfo.packageName,
          message: 'WhatsApp ile işlem başarıyla gerçekleştirildi.',
          deepLinkUri: uri,
          executionTime: stopwatch.elapsed,
        );
      } else {
        return AppIntegrationResult.failure(
          action: action,
          packageName: appInfo.packageName,
          message: 'WhatsApp başlatılamadı veya yüklenemedi.',
          executionTime: stopwatch.elapsed,
        );
      }
    } catch (e) {
      stopwatch.stop();
      return AppIntegrationResult.failure(
        action: action,
        packageName: appInfo.packageName,
        message: 'WhatsApp hatası: $e',
        error: e.toString(),
        executionTime: stopwatch.elapsed,
      );
    }
  }

  @override
  Future<void> dispose() async {
    _isInitialized = false;
  }
}
