import '../../../../core/base/base_service.dart';
import '../../../../core/bus/event_bus.dart';
import '../../../../core/events/jarvis_event.dart';
import '../../../../core/events/jarvis_event_type.dart';
import '../../../../core/utils/logger/app_logger.dart';
import '../entities/app_info_entity.dart';
import '../entities/app_integration_action.dart';
import '../entities/app_integration_result.dart';
import '../parser/app_command_parser.dart';
import '../registry/app_registry.dart';
import 'share_engine_service.dart';

class AppIntegrationEngineService extends BaseService {
  final AppRegistry _registry;
  final ShareEngineService _shareEngine;
  final EventBus _eventBus;

  String? _lastOpenedAppName;
  int _failedIntegrationCount = 0;

  AppIntegrationEngineService(
    this._registry,
    this._shareEngine,
    this._eventBus,
  );

  AppRegistry get registry => _registry;
  ShareEngineService get shareEngine => _shareEngine;
  String? get lastOpenedAppName => _lastOpenedAppName;
  int get failedIntegrationCount => _failedIntegrationCount;

  @override
  Future<void> onInit() async {
    await _registry.initializeAll();
    await _shareEngine.init();
    AppLogger.info('AppIntegrationEngineService initialized with ${_registry.handlersCount} handlers.');
  }

  Future<List<AppInfoEntity>> scanApps() async {
    AppLogger.info('Scanning installed applications...');
    return _registry.registeredApps;
  }

  AppInfoEntity? getAppInfo(String query) {
    final handler = _registry.getHandler(query);
    return handler?.appInfo;
  }

  Future<AppIntegrationResult> executeAppAction(
    String appQuery,
    AppIntegrationAction action, [
    Map<String, dynamic> params = const {},
  ]) async {
    final handler = _registry.getHandler(appQuery);
    final stopwatch = Stopwatch()..start();

    if (handler == null) {
      _failedIntegrationCount++;
      _eventBus.publish(
        JarvisEvent(
          sourceEngine: 'APP_INTEGRATION_ENGINE',
          targetEngine: 'ALL',
          eventType: JarvisEventType.appNotInstalled,
          payload: {'query': appQuery, 'action': action.code},
        ),
      );
      stopwatch.stop();
      return AppIntegrationResult.failure(
        action: action,
        packageName: appQuery,
        message: '"$appQuery" için desteklenen bir entegrasyon bulunamadı.',
        executionTime: stopwatch.elapsed,
      );
    }

    final isInstalled = await handler.isInstalled();
    if (!isInstalled) {
      _failedIntegrationCount++;
      _eventBus.publish(
        JarvisEvent(
          sourceEngine: 'APP_INTEGRATION_ENGINE',
          targetEngine: 'ALL',
          eventType: JarvisEventType.appNotInstalled,
          payload: {'packageName': handler.appInfo.packageName},
        ),
      );
      stopwatch.stop();
      return AppIntegrationResult.failure(
        action: action,
        packageName: handler.appInfo.packageName,
        message: '${handler.appInfo.applicationName} cihazınızda kurulu değil.',
        executionTime: stopwatch.elapsed,
      );
    }

    final result = await handler.execute(action, params);
    stopwatch.stop();

    if (result.success) {
      _lastOpenedAppName = handler.appInfo.applicationName;

      final eventType = result.deepLinkUri != null
          ? JarvisEventType.deepLinkOpened
          : JarvisEventType.appLaunched;

      _eventBus.publish(
        JarvisEvent(
          sourceEngine: 'APP_INTEGRATION_ENGINE',
          targetEngine: 'ALL',
          eventType: eventType,
          payload: {
            'packageName': handler.appInfo.packageName,
            'appName': handler.appInfo.applicationName,
            'action': action.code,
            'deepLink': result.deepLinkUri,
          },
        ),
      );
    } else {
      _failedIntegrationCount++;
      _eventBus.publish(
        JarvisEvent(
          sourceEngine: 'APP_INTEGRATION_ENGINE',
          targetEngine: 'ALL',
          eventType: JarvisEventType.intentFailed,
          payload: {
            'packageName': handler.appInfo.packageName,
            'action': action.code,
            'error': result.message,
          },
        ),
      );
    }

    return result;
  }

  Future<AppIntegrationResult?> processCommandText(String commandText) async {
    final match = AppCommandParser.parse(commandText);
    if (match == null) return null;

    return await executeAppAction(
      match.packageName,
      match.action,
      match.params,
    );
  }

  @override
  Future<void> onDispose() async {
    await _registry.disposeAll();
    await _shareEngine.dispose();
  }
}
