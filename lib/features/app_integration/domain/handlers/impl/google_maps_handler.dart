import '../base_app_integration_handler.dart';
import '../../entities/app_info_entity.dart';
import '../../entities/app_integration_action.dart';
import '../../entities/app_integration_result.dart';
import '../../platform/platform_intent_launcher.dart';

class GoogleMapsIntegrationHandler implements BaseAppIntegrationHandler {
  final PlatformIntentLauncher _launcher;

  GoogleMapsIntegrationHandler([this._launcher = const PlatformIntentLauncher()]);

  @override
  AppInfoEntity get appInfo => const AppInfoEntity(
        packageName: 'com.google.android.apps.maps',
        applicationName: 'Google Maps',
        version: '11.115.0',
        installed: true,
        launchable: true,
        supportsShare: true,
        supportsDeepLink: true,
        supportedActions: [
          AppIntegrationAction.launchApp,
          AppIntegrationAction.openLocation,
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
      String? fallbackUrl = 'https://www.google.com/maps';

      switch (action) {
        case AppIntegrationAction.openLocation:
        case AppIntegrationAction.search:
          final location = Uri.encodeComponent(params['destination'] as String? ?? params['target'] as String? ?? 'eve');
          uri = 'google.navigation:q=$location';
          fallbackUrl = 'https://www.google.com/maps/search/?api=1&query=$location';
          break;
        case AppIntegrationAction.openDeepLink:
          uri = params['uri'] as String? ?? 'geo:0,0?q=maps';
          break;
        case AppIntegrationAction.launchApp:
        default:
          uri = 'geo:0,0?q=maps';
          fallbackUrl = 'https://www.google.com/maps';
          break;
      }

      final success = await _launcher.launchUri(uri, fallbackUrl: fallbackUrl);
      stopwatch.stop();

      return success
          ? AppIntegrationResult.success(
              action: action,
              packageName: appInfo.packageName,
              message: 'Google Maps haritası açıldı.',
              deepLinkUri: uri,
              executionTime: stopwatch.elapsed,
            )
          : AppIntegrationResult.failure(
              action: action,
              packageName: appInfo.packageName,
              message: 'Google Maps açılamadı.',
              executionTime: stopwatch.elapsed,
            );
    } catch (e) {
      stopwatch.stop();
      return AppIntegrationResult.failure(
        action: action,
        packageName: appInfo.packageName,
        message: 'Google Maps hatası: $e',
        error: e.toString(),
        executionTime: stopwatch.elapsed,
      );
    }
  }

  @override
  Future<void> dispose() async {}
}
