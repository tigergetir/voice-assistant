import '../base_app_integration_handler.dart';
import '../../entities/app_info_entity.dart';
import '../../entities/app_integration_action.dart';
import '../../entities/app_integration_result.dart';
import '../../platform/platform_intent_launcher.dart';

class GalleryIntegrationHandler implements BaseAppIntegrationHandler {
  final PlatformIntentLauncher _launcher;

  GalleryIntegrationHandler([this._launcher = const PlatformIntentLauncher()]);

  @override
  AppInfoEntity get appInfo => const AppInfoEntity(
        packageName: 'com.sec.android.gallery3d',
        applicationName: 'Galeri',
        version: '1.0.0',
        installed: true,
        launchable: true,
        supportsShare: true,
        supportsDeepLink: false,
        supportedActions: [
          AppIntegrationAction.launchApp,
          AppIntegrationAction.openFolder,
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
      final success = await _launcher.launchAppPackage(appInfo.packageName);
      stopwatch.stop();

      return success
          ? AppIntegrationResult.success(
              action: action,
              packageName: appInfo.packageName,
              message: 'Galeri açıldı.',
              executionTime: stopwatch.elapsed,
            )
          : AppIntegrationResult.failure(
              action: action,
              packageName: appInfo.packageName,
              message: 'Galeri açılamadı.',
              executionTime: stopwatch.elapsed,
            );
    } catch (e) {
      stopwatch.stop();
      return AppIntegrationResult.failure(
        action: action,
        packageName: appInfo.packageName,
        message: 'Galeri hatası: $e',
        error: e.toString(),
        executionTime: stopwatch.elapsed,
      );
    }
  }

  @override
  Future<void> dispose() async {}
}
