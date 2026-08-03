import 'dart:async';

import '../../../core/utils/logger/app_logger.dart';
import '../../voice/services/voice_service.dart';
import '../models/wake_word_config.dart';
import 'base_wake_word_provider.dart';

/// Real, always-on-while-foregrounded wake-word listener.
///
/// There is no dedicated offline keyword-spotting engine in this app, so this
/// reuses the same on-device speech recognizer ([VoiceService]) that powers
/// the mic button: it repeatedly starts short dictation sessions back-to-back
/// and checks every partial result for the configured wake word. Detection
/// stops the current session immediately so the caller can start a fresh
/// [VoiceService] session to capture the actual command — [VoiceService]
/// wraps a single native speech-recognizer session, so only one of the two
/// (wake-word loop or command capture) may run at a time.
///
/// Foreground-only by design: Android restricts microphone access for
/// backgrounded apps, and continuous cloud speech recognition has a real
/// battery/data cost, so this only runs while the app is open and this
/// provider's `startListening` has been explicitly called.
class SpeechToTextWakeWordProvider implements BaseWakeWordProvider {
  final VoiceService _voiceService;

  void Function(String keyword)? _onDetected;
  WakeWordConfig _config = const WakeWordConfig();
  bool _active = false;
  bool _cycleInFlight = false;

  SpeechToTextWakeWordProvider(this._voiceService);

  @override
  String get providerName => 'SpeechToTextWakeWordProvider (foreground)';

  @override
  Future<void> initialize(WakeWordConfig config) async {
    _config = config;
  }

  @override
  Future<void> startListening(void Function(String keyword) onDetected) async {
    _onDetected = onDetected;
    if (_active) {
      // Already running — don't spin up a second, competing cycle chain
      // fighting over the single shared VoiceService session.
      AppLogger.info('$providerName already listening — ignoring duplicate start.');
      return;
    }
    _active = true;
    AppLogger.info('$providerName listening for "${_config.wakeWord}"');
    unawaited(_runCycle());
  }

  Future<void> _runCycle() async {
    if (!_active || _cycleInFlight) return;
    _cycleInFlight = true;
    var detectedThisCycle = false;

    await _voiceService.startListening(
      localeId: _config.language.replaceAll('-', '_'),
      onResult: (text, confidence, isFinal) {
        if (detectedThisCycle || !_active) return;
        final normalizedText = text.toLowerCase();
        final wakeWord = _config.wakeWord.toLowerCase();
        if (normalizedText.contains(wakeWord)) {
          detectedThisCycle = true;
          _handleDetected();
        }
      },
      onError: (_) {
        // Silence timeouts / no-match are expected every cycle of a
        // continuous loop — just let onStopped restart it.
      },
      onStarted: () {},
      onStopped: () {
        _cycleInFlight = false;
        if (_active && !detectedThisCycle) {
          // Give the native recognizer a beat before restarting — looping
          // with zero delay can make it fail every session instantly,
          // turning this into a tight, UI-freezing restart loop.
          Future.delayed(const Duration(milliseconds: 500), () {
            if (_active) unawaited(_runCycle());
          });
        }
      },
    );
  }

  Future<void> _handleDetected() async {
    // Free the shared VoiceService session before notifying the caller,
    // which will want to start its own (command-capture) session right away.
    await _voiceService.stopListening();
    // Don't rely on the native onStatus callback to clear this — it may not
    // fire if the session had already finished naturally right as detection
    // happened, which would otherwise wedge the loop permanently.
    _cycleInFlight = false;
    AppLogger.info('$providerName detected wake word: "${_config.wakeWord}"');
    _onDetected?.call(_config.wakeWord);
  }

  @override
  Future<void> stopListening() async {
    _active = false;
    _onDetected = null;
    await _voiceService.stopListening();
    _cycleInFlight = false;
    AppLogger.info('$providerName stopped listening.');
  }

  @override
  Future<void> dispose() async {
    await stopListening();
  }
}
