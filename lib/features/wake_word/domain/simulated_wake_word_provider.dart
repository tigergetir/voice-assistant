import '../../../core/utils/logger/app_logger.dart';
import '../models/wake_word_config.dart';
import 'base_wake_word_provider.dart';

class SimulatedWakeWordProvider implements BaseWakeWordProvider {
  void Function(String keyword)? _onDetectedCallback;
  bool _isListening = false;
  late WakeWordConfig _config;

  @override
  String get providerName => 'SimulatedWakeWordProvider (Jarvis Engine v1)';

  @override
  Future<void> initialize(WakeWordConfig config) async {
    _config = config;
    AppLogger.info(
      '$providerName initialized with wake word: [${config.wakeWord}]',
    );
  }

  @override
  Future<void> startListening(void Function(String keyword) onDetected) async {
    _onDetectedCallback = onDetected;
    _isListening = true;
    AppLogger.info('$providerName started listening for [${_config.wakeWord}]');
  }

  /// Helper to trigger a simulated wake word detection for manual/test purposes
  void triggerSimulatedDetection([String? keyword]) {
    if (_isListening && _onDetectedCallback != null) {
      final detectedKeyword = keyword ?? _config.wakeWord;
      AppLogger.info(
        '$providerName simulated detection triggered: $detectedKeyword',
      );
      _onDetectedCallback!(detectedKeyword);
    }
  }

  @override
  Future<void> stopListening() async {
    _isListening = false;
    _onDetectedCallback = null;
    AppLogger.info('$providerName stopped listening.');
  }

  @override
  Future<void> dispose() async {
    await stopListening();
  }
}
