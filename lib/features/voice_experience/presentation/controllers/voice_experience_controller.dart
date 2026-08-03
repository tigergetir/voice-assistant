import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/kernel/application_kernel.dart';
import '../../../voice/presentation/controllers/voice_controller.dart';
import '../../domain/models/voice_session.dart';
import '../../repository/voice_session_repository.dart';
import '../../services/accessibility/accessibility_service.dart';
import '../../services/audio/audio_overlap_manager.dart';
import '../../services/speech/speech_recognition_manager.dart';
import '../../services/tts/text_to_speech_manager.dart';
import '../../services/voice_experience_engine.dart';

final voiceSessionRepositoryProvider = Provider<VoiceSessionRepository>((ref) {
  return VoiceSessionRepository();
});

final textToSpeechManagerProvider = Provider<TextToSpeechManager>((ref) {
  return TextToSpeechManager();
});

final speechRecognitionManagerProvider = Provider<SpeechRecognitionManager>((ref) {
  final voiceService = ref.watch(voiceServiceProvider);
  return SpeechRecognitionManager(voiceService);
});

final accessibilityServiceProvider = Provider<AccessibilityService>((ref) {
  final eventBus = ApplicationKernel().eventBus;
  return AccessibilityService(eventBus: eventBus);
});

final audioOverlapManagerProvider = Provider<AudioOverlapManager>((ref) {
  final tts = ref.watch(textToSpeechManagerProvider);
  final stt = ref.watch(speechRecognitionManagerProvider);
  return AudioOverlapManager(ttsManager: tts, sttManager: stt);
});

final voiceExperienceEngineProvider = Provider<VoiceExperienceEngine>((ref) {
  final speech = ref.watch(speechRecognitionManagerProvider);
  final tts = ref.watch(textToSpeechManagerProvider);
  final accessibility = ref.watch(accessibilityServiceProvider);
  final audioOverlap = ref.watch(audioOverlapManagerProvider);
  final repo = ref.watch(voiceSessionRepositoryProvider);
  final kernel = ApplicationKernel();

  return VoiceExperienceEngine(
    speechManager: speech,
    ttsManager: tts,
    accessibilityService: accessibility,
    audioOverlapManager: audioOverlap,
    sessionRepository: repo,
    eventBus: kernel.eventBus,
  );
});

class VoiceExperienceState {
  final bool isListening;
  final bool isContinuous;
  final String lastCommand;
  final String ttsStatus;
  final bool isAccessibilityEnabled;
  final List<VoiceSession> sessions;

  const VoiceExperienceState({
    this.isListening = false,
    this.isContinuous = false,
    this.lastCommand = '',
    this.ttsStatus = 'Idle',
    this.isAccessibilityEnabled = true,
    this.sessions = const [],
  });

  VoiceExperienceState copyWith({
    bool? isListening,
    bool? isContinuous,
    String? lastCommand,
    String? ttsStatus,
    bool? isAccessibilityEnabled,
    List<VoiceSession>? sessions,
  }) {
    return VoiceExperienceState(
      isListening: isListening ?? this.isListening,
      isContinuous: isContinuous ?? this.isContinuous,
      lastCommand: lastCommand ?? this.lastCommand,
      ttsStatus: ttsStatus ?? this.ttsStatus,
      isAccessibilityEnabled: isAccessibilityEnabled ?? this.isAccessibilityEnabled,
      sessions: sessions ?? this.sessions,
    );
  }
}

class VoiceExperienceController extends StateNotifier<VoiceExperienceState> {
  final VoiceExperienceEngine _engine;

  VoiceExperienceController(this._engine) : super(const VoiceExperienceState()) {
    _refreshState();
  }

  void toggleListening() {
    if (_engine.speechManager.isListening) {
      _engine.stopVoiceSession();
    } else {
      _engine.startVoiceSession(
        mode: state.isContinuous ? STTListeningMode.continuous : STTListeningMode.manual,
      );
    }
    _refreshState();
  }

  void toggleContinuousMode(bool enabled) {
    _engine.speechManager.setMode(
      enabled ? STTListeningMode.continuous : STTListeningMode.manual,
    );
    state = state.copyWith(isContinuous: enabled);
  }

  void toggleAccessibility(bool enabled) {
    _engine.accessibilityService.setAccessibilityEnabled(enabled);
    state = state.copyWith(isAccessibilityEnabled: enabled);
  }

  void cancelSpeech() {
    _engine.cancelCurrentSpeech();
    _refreshState();
  }

  Future<void> _refreshState() async {
    final sessions = await _engine.sessionRepository.getAllSessions();
    state = state.copyWith(
      isListening: _engine.speechManager.isListening,
      isContinuous: _engine.speechManager.mode == STTListeningMode.continuous,
      lastCommand: _engine.lastRecognizedCommand,
      ttsStatus: _engine.ttsManager.isSpeaking ? 'Konuşuyor' : 'Boşta',
      isAccessibilityEnabled: _engine.accessibilityService.isAccessibilityEnabled,
      sessions: sessions,
    );
  }
}

final voiceExperienceControllerProvider =
    StateNotifierProvider<VoiceExperienceController, VoiceExperienceState>((ref) {
  final engine = ref.watch(voiceExperienceEngineProvider);
  return VoiceExperienceController(engine);
});
