import '../base_app_integration_handler.dart';
import '../../entities/app_info_entity.dart';
import '../../entities/app_integration_action.dart';
import '../../entities/app_integration_result.dart';
import '../../platform/platform_intent_launcher.dart';

class PhoneIntegrationHandler implements BaseAppIntegrationHandler {
  final PlatformIntentLauncher _launcher;

  PhoneIntegrationHandler([this._launcher = const PlatformIntentLauncher()]);

  @override
  AppInfoEntity get appInfo => const AppInfoEntity(
        packageName: 'com.google.android.dialer',
        applicationName: 'Telefon',
        version: '1.0.0',
        installed: true,
        launchable: true,
        supportsShare: false,
        supportsDeepLink: true,
        supportedActions: [
          AppIntegrationAction.launchApp,
          AppIntegrationAction.dialNumber,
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
      final number = params['number'] as String? ?? params['target'] as String? ?? '';
      final uri = number.isNotEmpty ? 'tel:$number' : 'tel:';
      final success = await _launcher.launchUri(uri);
      stopwatch.stop();

      return success
          ? AppIntegrationResult.success(
              action: action,
              packageName: appInfo.packageName,
              message: 'Telefon arama ekranı açıldı.',
              deepLinkUri: uri,
              executionTime: stopwatch.elapsed,
            )
          : AppIntegrationResult.failure(
              action: action,
              packageName: appInfo.packageName,
              message: 'Telefon arama ekranı açılamadı.',
              executionTime: stopwatch.elapsed,
            );
    } catch (e) {
      stopwatch.stop();
      return AppIntegrationResult.failure(
        action: action,
        packageName: appInfo.packageName,
        message: 'Telefon hatası: $e',
        error: e.toString(),
        executionTime: stopwatch.elapsed,
      );
    }
  }

  @override
  Future<void> dispose() async {}
}
