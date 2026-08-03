import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/bus/event_bus.dart';
import 'package:jarvis/features/voice/services/voice_service.dart';
import 'package:jarvis/features/voice_experience/repository/voice_session_repository.dart';
import 'package:jarvis/features/voice_experience/services/accessibility/accessibility_service.dart';
import 'package:jarvis/features/voice_experience/services/audio/audio_overlap_manager.dart';
import 'package:jarvis/features/voice_experience/services/speech/speech_recognition_manager.dart';
import 'package:jarvis/features/voice_experience/services/tts/text_to_speech_manager.dart';
import 'package:jarvis/features/voice_experience/services/voice_experience_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('flutter.baseflow.com/permissions/methods'),
      (MethodCall methodCall) async {
        if (methodCall.method == 'checkPermissionStatus') return 1;
        if (methodCall.method == 'requestPermissions') return {0: 1};
        return null;
      },
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugin.csdcorp.com/speech_to_text'),
      (MethodCall methodCall) async {
        return true;
      },
    );
  });

  late VoiceExperienceEngine engine;
  late SpeechRecognitionManager speechManager;
  late TextToSpeechManager ttsManager;
  late AccessibilityService accessibilityService;
  late AudioOverlapManager audioOverlapManager;
  late VoiceSessionRepository sessionRepository;
  late EventBus eventBus;

  setUp(() async {
    final voiceService = VoiceService();
    speechManager = SpeechRecognitionManager(voiceService);
    ttsManager = TextToSpeechManager();
    eventBus = EventBus();
    accessibilityService = AccessibilityService(eventBus: eventBus);
    audioOverlapManager = AudioOverlapManager(
      ttsManager: ttsManager,
      sttManager: speechManager,
    );
    sessionRepository = VoiceSessionRepository();

    engine = VoiceExperienceEngine(
      speechManager: speechManager,
      ttsManager: ttsManager,
      accessibilityService: accessibilityService,
      audioOverlapManager: audioOverlapManager,
      sessionRepository: sessionRepository,
      eventBus: eventBus,
    );

    await engine.initialize();
  });

  tearDown(() async {
    await engine.dispose();
    eventBus.dispose();
  });

  test('VoiceExperienceEngine initializes properly', () {
    expect(engine.id, equals('engine_voice_experience'));
    expect(engine.name, equals('Voice Experience Engine'));
  });

  test('startVoiceSession creates active session and starts listening', () async {
    engine.startVoiceSession();
    expect(engine.activeSession, isNotNull);
    expect(engine.activeSession!.recognizedText, isEmpty);
    final sessions = await sessionRepository.getAllSessions();
    expect(sessions.length, equals(1));
  });

  test('stopVoiceSession completes active session', () async {
    engine.startVoiceSession();
    engine.stopVoiceSession();
    expect(engine.activeSession, isNull);
    final latest = await sessionRepository.getLatestSession();
    expect(latest, isNotNull);
    expect(latest!.endTime, isNotNull);
  });

  test('processVoiceCommand handles "beni dinlemeyi durdur"', () {
    final handled = engine.processVoiceCommand('Jarvis, beni dinlemeyi durdur.');
    expect(handled, isTrue);
    expect(engine.lastRecognizedCommand, contains('beni dinlemeyi durdur'));
  });

  test('processVoiceCommand handles "tekrar dinlemeye başla"', () {
    final handled = engine.processVoiceCommand('Jarvis, tekrar dinlemeye başla.');
    expect(handled, isTrue);
    expect(speechManager.mode, equals(STTListeningMode.continuous));
  });

  test('processVoiceCommand handles "sesini biraz yavaşlat"', () {
    final initialRate = ttsManager.speechRate;
    final handled = engine.processVoiceCommand('Sesini biraz yavaşlat');
    expect(handled, isTrue);
    expect(ttsManager.speechRate, lessThan(initialRate));
  });

  test('processVoiceCommand handles "daha yüksek sesle konuş"', () {
    final handled = engine.processVoiceCommand('Daha yüksek sesle konuş');
    expect(handled, isTrue);
  });

  test('processVoiceCommand handles "konuşmayı iptal et"', () {
    final handled = engine.processVoiceCommand('Konuşmayı iptal et');
    expect(handled, isTrue);
  });
}
