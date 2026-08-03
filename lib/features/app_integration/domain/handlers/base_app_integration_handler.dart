import '../entities/app_info_entity.dart';
import '../entities/app_integration_action.dart';
import '../entities/app_integration_result.dart';

abstract class BaseAppIntegrationHandler {
  AppInfoEntity get appInfo;

  Future<void> initialize();
  Future<bool> isInstalled();
  bool supportsAction(AppIntegrationAction action);
  Future<AppIntegrationResult> execute(
    AppIntegrationAction action,
    Map<String, dynamic> params,
  );
  Future<void> dispose();
}
