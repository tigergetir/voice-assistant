import '../speech/speech_recognition_manager.dart';
import '../tts/text_to_speech_manager.dart';

class AudioOverlapManager {
  final TextToSpeechManager _ttsManager;
  final SpeechRecognitionManager _sttManager;
  bool _preventOverlapEnabled = true;

  AudioOverlapManager({
    required TextToSpeechManager ttsManager,
    required SpeechRecognitionManager sttManager,
  })  : _ttsManager = ttsManager,
        _sttManager = sttManager {
    _initListeners();
  }

  bool get preventOverlapEnabled => _preventOverlapEnabled;

  void setPreventOverlap(bool enabled) {
    _preventOverlapEnabled = enabled;
  }

  void _initListeners() {
    _ttsManager.onStart = () {
      if (_preventOverlapEnabled && _sttManager.isListening) {
        _sttManager.pauseListeningSilently();
      }
    };

    _ttsManager.onCompletion = () {
      if (_preventOverlapEnabled && _sttManager.mode == STTListeningMode.continuous) {
        _sttManager.resumeListeningSilently();
      }
    };
  }
}

extension STTSilentControl on SpeechRecognitionManager {
  void pauseListeningSilently() {
    if (isListening) {
      cancelListening();
    }
  }

  void resumeListeningSilently() {
    if (!isListening && mode == STTListeningMode.continuous) {
      startListening(mode: STTListeningMode.continuous);
    }
  }
}
