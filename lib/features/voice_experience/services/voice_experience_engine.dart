import 'dart:async';

import '../../../../core/bus/event_bus.dart';
import '../../../../core/engine/base_engine.dart';
import '../../../../core/events/jarvis_event.dart';
import '../../../../core/events/jarvis_event_type.dart';
import '../../../../core/utils/logger/app_logger.dart';
import '../domain/models/voice_session.dart';
import '../repository/voice_session_repository.dart';
import 'accessibility/accessibility_service.dart';
import 'audio/audio_overlap_manager.dart';
import 'speech/speech_recognition_manager.dart';
import 'tts/text_to_speech_manager.dart';

class VoiceExperienceEngine extends BaseEngine {
  final SpeechRecognitionManager speechManager;
  final TextToSpeechManager ttsManager;
  final AccessibilityService accessibilityService;
  final AudioOverlapManager audioOverlapManager;
  final VoiceSessionRepository sessionRepository;
  final EventBus? eventBus;

  StreamSubscription? _eventSubscription;
  VoiceSession? _activeSession;
  String _lastRecognizedCommand = '';

  VoiceExperienceEngine({
    required this.speechManager,
    required this.ttsManager,
    required this.accessibilityService,
    required this.audioOverlapManager,
    required this.sessionRepository,
    this.eventBus,
  }) : super(
          id: 'engine_voice_experience',
          name: 'Voice Experience Engine',
        );

  VoiceSession? get activeSession => _activeSession;
  String get lastRecognizedCommand => _lastRecognizedCommand;

  @override
  Future<void> onInitialize() async {
    _subscribeToEvents();

    speechManager.onStarted = _handleSpeechStarted;
    speechManager.onResult = _handleSpeechResult;
    speechManager.onError = _handleSpeechError;
    speechManager.onStopped = _handleSpeechStopped;

    ttsManager.onStart = _handleTTSStart;
    ttsManager.onCompletion = _handleTTSCompletion;
    ttsManager.onError = _handleTTSError;

    AppLogger.info('VoiceExperienceEngine initialized successfully.');
  }

  void _subscribeToEvents() {
    if (eventBus == null) return;
    _eventSubscription = eventBus!.stream.listen((event) {
      if (event.eventType == JarvisEventType.commandDetected ||
          event.eventType == JarvisEventType.speechRecognized) {
        final text = event.payload['text'] as String? ?? '';
        if (text.isNotEmpty) {
          processVoiceCommand(text);
        }
      }
    });
  }

  void startVoiceSession({STTListeningMode mode = STTListeningMode.manual}) {
    final session = VoiceSession(
      sessionId: 'session_${DateTime.now().millisecondsSinceEpoch}',
      startTime: DateTime.now(),
      status: VoiceSessionStatus.active,
    );
    _activeSession = session;
    sessionRepository.saveSession(session);

    _publishEvent(
      JarvisEventType.voiceSessionStarted,
      {'sessionId': session.sessionId, 'startTime': session.startTime.toIso8601String()},
    );

    speechManager.startListening(mode: mode);
  }

  void stopVoiceSession() {
    if (_activeSession != null) {
      final endedSession = _activeSession!.copyWith(
        endTime: DateTime.now(),
        status: VoiceSessionStatus.completed,
      );
      sessionRepository.saveSession(endedSession);
      _publishEvent(
        JarvisEventType.voiceSessionEnded,
        {'sessionId': endedSession.sessionId, 'endTime': endedSession.endTime?.toIso8601String()},
      );
      _activeSession = null;
    }
    speechManager.stopListening();
  }

  void cancelCurrentSpeech() {
    ttsManager.cancelCurrent();
  }

  Future<void> queueSpeech(String text, {bool isPriority = false}) async {
    if (isPriority) {
      await ttsManager.speakPriority(text);
    } else {
      await ttsManager.speak(text);
    }
  }

  bool processVoiceCommand(String commandText) {
    final lower = commandText.trim().toLowerCase();
    _lastRecognizedCommand = commandText;

    if (lower.contains('beni dinlemeyi durdur')) {
      speechManager.stopListening();
      queueSpeech('Dinleme durduruldu.');
      return true;
    } else if (lower.contains('tekrar dinlemeye başla')) {
      speechManager.startListening(mode: STTListeningMode.continuous);
      queueSpeech('Sürekli dinleme başlatıldı.');
      return true;
    } else if (lower.contains('sesini biraz yavaşlat')) {
      final newRate = ttsManager.speechRate - 0.2;
      ttsManager.setSpeechRate(newRate);
      queueSpeech('Konuşma hızı yavaşlatıldı.');
      return true;
    } else if (lower.contains('daha yüksek sesle konuş')) {
      final newVolume = ttsManager.volume + 0.2;
      ttsManager.setVolume(newVolume);
      ttsManager.setPitch(ttsManager.pitch + 0.1);
      queueSpeech('Ses seviyesi ve tonu artırıldı.');
      return true;
    } else if (lower.contains('konuşmayı iptal et')) {
      ttsManager.stop();
      return true;
    }

    return false;
  }

  void _handleSpeechStarted() {
    _publishEvent(JarvisEventType.speechStarted, {'status': 'listening'});
  }

  void _handleSpeechResult(String text, double confidence, bool isFinal) {
    _lastRecognizedCommand = text;
    if (_activeSession != null) {
      final updated = _activeSession!.copyWith(
        recognizedText: text,
        confidence: confidence,
        processingTime: DateTime.now().difference(_activeSession!.startTime),
      );
      _activeSession = updated;
      sessionRepository.saveSession(updated);
    }

    _publishEvent(JarvisEventType.speechRecognized, {
      'text': text,
      'confidence': confidence,
      'isFinal': isFinal,
    });

    if (isFinal) {
      processVoiceCommand(text);
    }
  }

  void _handleSpeechError(String error) {
    if (_activeSession != null) {
      final errorSession = _activeSession!.copyWith(
        endTime: DateTime.now(),
        status: VoiceSessionStatus.error,
      );
      sessionRepository.saveSession(errorSession);
    }
    _publishEvent(JarvisEventType.speechRecognitionFailed, {'error': error});
  }

  void _handleSpeechStopped() {
    _publishEvent(JarvisEventType.speechFinished, {'status': 'stopped'});
  }

  void _handleTTSStart() {
    _publishEvent(JarvisEventType.ttsStarted, {'text': ttsManager.currentItem?.text ?? ''});
  }

  void _handleTTSCompletion() {
    _publishEvent(JarvisEventType.ttsCompleted, {'status': 'completed'});
  }

  void _handleTTSError(String error) {
    _publishEvent(JarvisEventType.ttsError, {'error': error});
  }

  void _publishEvent(JarvisEventType type, Map<String, dynamic> payload) {
    eventBus?.publish(
      JarvisEvent(
        eventType: type,
        sourceEngine: id,
        targetEngine: 'Kernel',
        payload: payload,
      ),
    );
  }

  @override
  Future<void> onDispose() async {
    await _eventSubscription?.cancel();
    await speechManager.stopListening();
    ttsManager.stop();
    AppLogger.info('VoiceExperienceEngine disposed.');
  }
}
