import '../../../../core/base/base_service.dart';
import '../../../../core/bus/event_bus.dart';
import '../../../../core/events/jarvis_event.dart';
import '../../../../core/events/jarvis_event_type.dart';
import '../../../../core/utils/logger/app_logger.dart';
import '../../../app_integration/domain/registry/app_registry.dart';
import '../entities/intent_result.dart';
import '../parser/intent_parser.dart';
import '../registry/deep_link_registry.dart';
import '../resolver/intent_resolver.dart';
import '../router/intent_router.dart';

class IntentEngineService extends BaseService {
  final AppRegistry _appRegistry;
  final DeepLinkRegistry _deepLinkRegistry;
  final IntentRouter _router;
  final EventBus _eventBus;

  int _totalIntents = 0;
  int _successfulIntents = 0;
  int _fallbackCount = 0;
  IntentResult? _lastIntentResult;

  IntentEngineService(
    this._appRegistry,
    this._deepLinkRegistry,
    this._router,
    this._eventBus,
  );

  @override
  Future<void> onInit() async {
    AppLogger.info('IntentEngineService initialized.');
  }

  int get totalIntents => _totalIntents;
  int get successfulIntents => _successfulIntents;
  int get fallbackCount => _fallbackCount;
  IntentResult? get lastIntentResult => _lastIntentResult;
  DeepLinkRegistry get deepLinkRegistry => _deepLinkRegistry;

  Future<IntentResult?> processCommandText(String commandText) async {
    final parsedCommand = IntentParser.parse(commandText);
    if (parsedCommand == null) return null;

    _totalIntents++;

    final resolver = IntentResolver(_appRegistry);
    final resolvedTarget = resolver.resolve(parsedCommand);

    _eventBus.publish(
      JarvisEvent(
        sourceEngine: 'INTENT_ENGINE',
        targetEngine: 'ALL',
        eventType: JarvisEventType.intentResolved,
        payload: {
          'commandText': commandText,
          'intentType': parsedCommand.intentType.code,
          'appName': parsedCommand.appName,
          'packageName': parsedCommand.packageName,
        },
      ),
    );

    final result = await _router.routeAndExecute(resolvedTarget, _appRegistry);
    _lastIntentResult = result;

    if (result.success) {
      _successfulIntents++;
      if (result.fallbackUsed) {
        _fallbackCount++;
        _eventBus.publish(
          JarvisEvent(
            sourceEngine: 'INTENT_ENGINE',
            targetEngine: 'ALL',
            eventType: JarvisEventType.intentFallback,
            payload: {
              'commandText': commandText,
              'intentType': result.intentType.code,
              'uri': result.uri,
            },
          ),
        );
      } else {
        _eventBus.publish(
          JarvisEvent(
            sourceEngine: 'INTENT_ENGINE',
            targetEngine: 'ALL',
            eventType: JarvisEventType.intentExecuted,
            payload: {
              'commandText': commandText,
              'intentType': result.intentType.code,
              'targetApp': result.targetApplication,
              'uri': result.uri,
            },
          ),
        );
      }
    } else {
      _eventBus.publish(
        JarvisEvent(
          sourceEngine: 'INTENT_ENGINE',
          targetEngine: 'ALL',
          eventType: JarvisEventType.intentFailed,
          payload: {
            'commandText': commandText,
            'intentType': result.intentType.code,
            'error': result.error,
          },
        ),
      );
    }

    return result;
  }

  @override
  Future<void> onDispose() async {}
}
