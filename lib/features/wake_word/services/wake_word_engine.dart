import '../../../core/bus/event_bus.dart';
import '../../../core/engine/base_engine.dart';
import '../../../core/events/jarvis_event.dart';
import '../../../core/events/jarvis_event_type.dart';
import '../../../core/utils/logger/app_logger.dart';
import '../domain/base_wake_word_provider.dart';
import '../models/wake_word_config.dart';
import '../models/wake_word_state_model.dart';
import '../models/wake_word_status.dart';

class WakeWordEngine extends BaseEngine {
  final BaseWakeWordProvider provider;
  final EventBus? eventBus;

  WakeWordStateModel _stateModel;

  WakeWordEngine({
    required this.provider,
    this.eventBus,
    WakeWordConfig config = const WakeWordConfig(),
  }) : _stateModel = WakeWordStateModel(
         providerName: provider.providerName,
         config: config,
       ),
       super(id: 'engine_wake_word', name: 'Wake Word Engine');

  WakeWordStateModel get stateModel => _stateModel;

  @override
  Future<void> onInitialize() async {
    _stateModel = _stateModel.copyWith(status: WakeWordStatus.initializing);
    await provider.initialize(_stateModel.config);
    _stateModel = _stateModel.copyWith(
      isInitialized: true,
      status: WakeWordStatus.stopped,
    );
    AppLogger.info(
      'WakeWordEngine initialized cleanly with provider: ${provider.providerName}',
    );
  }

  Future<void> startListening() async {
    if (!_stateModel.isInitialized) {
      await initialize();
    }
    _stateModel = _stateModel.copyWith(
      isRunning: true,
      status: WakeWordStatus.listening,
    );

    await provider.startListening(_handleKeywordDetected);

    eventBus?.publish(
      JarvisEvent(
        sourceEngine: 'WAKE_WORD_ENGINE',
        eventType: JarvisEventType.wakeWordStarted,
        payload: {
          'provider': provider.providerName,
          'wakeWord': _stateModel.config.wakeWord,
        },
      ),
    );
  }

  void _handleKeywordDetected(String keyword) {
    final now = DateTime.now();

    // Cooldown check
    if (_stateModel.lastDetectionTime != null) {
      final elapsed = now.difference(_stateModel.lastDetectionTime!);
      if (elapsed < _stateModel.config.cooldownDuration) {
        AppLogger.warning(
          'WakeWord Engine IGNORED detection due to cooldown. Elapsed: ${elapsed.inMilliseconds}ms < ${stateModel.config.cooldownDuration.inMilliseconds}ms',
        );
        _stateModel = _stateModel.copyWith(status: WakeWordStatus.cooldown);
        return;
      }
    }

    _stateModel = _stateModel.copyWith(
      lastDetectionTime: now,
      status: WakeWordStatus.listening,
    );

    AppLogger.info('WakeWord Engine DETECTED keyword: [$keyword]');

    eventBus?.publish(
      JarvisEvent(
        sourceEngine: 'WAKE_WORD_ENGINE',
        targetEngine: 'COMMAND_ENGINE',
        eventType: JarvisEventType.wakeWordDetected,
        payload: {
          'keyword': keyword,
          'timestamp': now.toIso8601String(),
          'provider': provider.providerName,
        },
      ),
    );
  }

  Future<void> stopListening() async {
    await provider.stopListening();
    _stateModel = _stateModel.copyWith(
      isRunning: false,
      status: WakeWordStatus.stopped,
    );

    eventBus?.publish(
      JarvisEvent(
        sourceEngine: 'WAKE_WORD_ENGINE',
        eventType: JarvisEventType.wakeWordStopped,
      ),
    );
  }

  @override
  Future<void> onPause() async {
    await provider.stopListening();
    _stateModel = _stateModel.copyWith(status: WakeWordStatus.paused);
    eventBus?.publish(
      JarvisEvent(
        sourceEngine: 'WAKE_WORD_ENGINE',
        eventType: JarvisEventType.wakeWordPaused,
      ),
    );
  }

  @override
  Future<void> onResume() async {
    if (_stateModel.isRunning) {
      await startListening();
      eventBus?.publish(
        JarvisEvent(
          sourceEngine: 'WAKE_WORD_ENGINE',
          eventType: JarvisEventType.wakeWordResumed,
        ),
      );
    }
  }

  @override
  Future<void> onDispose() async {
    await stopListening();
    await provider.dispose();
  }
}
