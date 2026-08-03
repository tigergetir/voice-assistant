import 'dart:async';
import '../../../../features/voice/services/voice_service.dart';

enum STTListeningMode { manual, continuous }
enum STTState { idle, listening, processing, error }

class SpeechRecognitionManager {
  final VoiceService _voiceService;
  STTListeningMode _mode = STTListeningMode.manual;
  STTState _state = STTState.idle;
  bool _noiseDetected = false;
  double _noiseLevel = 0.0;
  Timer? _silenceTimer;
  Duration _silenceTimeout = const Duration(seconds: 5);
  bool _autoRestart = false;

  void Function(String text, double confidence, bool isFinal)? onResult;
  void Function(String error)? onError;
  void Function()? onStarted;
  void Function()? onStopped;

  SpeechRecognitionManager(this._voiceService);

  STTListeningMode get mode => _mode;
  STTState get state => _state;
  bool get isListening => _state == STTState.listening;
  bool get noiseDetected => _noiseDetected;
  double get noiseLevel => _noiseLevel;
  Duration get silenceTimeout => _silenceTimeout;
  bool get autoRestartEnabled => _autoRestart;

  void setMode(STTListeningMode mode) {
    _mode = mode;
    _autoRestart = (mode == STTListeningMode.continuous);
  }

  void setSilenceTimeout(Duration timeout) {
    _silenceTimeout = timeout;
  }

  void updateNoiseLevel(double level) {
    _noiseLevel = level.clamp(0.0, 1.0);
    _noiseDetected = _noiseLevel > 0.6;
  }

  Future<void> startListening({
    STTListeningMode? mode,
    String localeId = 'tr_TR',
  }) async {
    if (mode != null) {
      setMode(mode);
    }

    _state = STTState.listening;
    onStarted?.call();
    _resetSilenceTimer();

    await _voiceService.startListening(
      localeId: localeId,
      onStarted: () {
        _state = STTState.listening;
      },
      onResult: (text, confidence, isFinal) {
        _resetSilenceTimer();
        onResult?.call(text, confidence, isFinal);
        if (isFinal && _mode == STTListeningMode.manual) {
          stopListening();
        }
      },
      onError: (err) {
        _state = STTState.error;
        onError?.call(err);
        if (_autoRestart) {
          _restartListeningDelayed();
        }
      },
      onStopped: () {
        _cancelSilenceTimer();
        if (_state == STTState.listening) {
          _state = STTState.idle;
          onStopped?.call();
          if (_autoRestart) {
            _restartListeningDelayed();
          }
        }
      },
    );
  }

  Future<void> stopListening() async {
    _cancelSilenceTimer();
    _autoRestart = false;
    await _voiceService.stopListening();
    _state = STTState.idle;
    onStopped?.call();
  }

  Future<void> cancelListening() async {
    _cancelSilenceTimer();
    _autoRestart = false;
    await _voiceService.cancelListening();
    _state = STTState.idle;
    onStopped?.call();
  }

  void _resetSilenceTimer() {
    _silenceTimer?.cancel();
    _silenceTimer = Timer(_silenceTimeout, () {
      if (_state == STTState.listening) {
        if (_mode == STTListeningMode.manual) {
          stopListening();
        } else if (_autoRestart) {
          // Restart stream for continuous mode
          _voiceService.stopListening().then((_) {
            if (_autoRestart) {
              startListening(mode: _mode);
            }
          });
        }
      }
    });
  }

  void _cancelSilenceTimer() {
    _silenceTimer?.cancel();
    _silenceTimer = null;
  }

  void _restartListeningDelayed() {
    Timer(const Duration(milliseconds: 500), () {
      if (_autoRestart && _state != STTState.listening) {
        startListening(mode: _mode);
      }
    });
  }

  void dispose() {
    _cancelSilenceTimer();
    _autoRestart = false;
  }
}
