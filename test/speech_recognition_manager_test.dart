import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/voice/services/voice_service.dart';
import 'package:jarvis/features/voice_experience/services/speech/speech_recognition_manager.dart';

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

  late SpeechRecognitionManager speechManager;
  late VoiceService voiceService;

  setUp(() {
    voiceService = VoiceService();
    speechManager = SpeechRecognitionManager(voiceService);
  });

  tearDown(() {
    speechManager.dispose();
  });

  test('SpeechRecognitionManager initial state', () {
    expect(speechManager.mode, equals(STTListeningMode.manual));
    expect(speechManager.state, equals(STTState.idle));
    expect(speechManager.isListening, isFalse);
    expect(speechManager.noiseDetected, isFalse);
  });

  test('setMode updates mode and autoRestart status', () {
    speechManager.setMode(STTListeningMode.continuous);
    expect(speechManager.mode, equals(STTListeningMode.continuous));
    expect(speechManager.autoRestartEnabled, isTrue);

    speechManager.setMode(STTListeningMode.manual);
    expect(speechManager.mode, equals(STTListeningMode.manual));
    expect(speechManager.autoRestartEnabled, isFalse);
  });

  test('updateNoiseLevel detects noise above threshold', () {
    speechManager.updateNoiseLevel(0.2);
    expect(speechManager.noiseDetected, isFalse);

    speechManager.updateNoiseLevel(0.8);
    expect(speechManager.noiseDetected, isTrue);
    expect(speechManager.noiseLevel, equals(0.8));
  });

  test('setSilenceTimeout configures silence duration', () {
    const customTimeout = Duration(seconds: 10);
    speechManager.setSilenceTimeout(customTimeout);
    expect(speechManager.silenceTimeout, equals(customTimeout));
  });

  test('startListening sets state to listening', () async {
    bool startedCalled = false;
    speechManager.onStarted = () {
      startedCalled = true;
    };

    await speechManager.startListening();
    expect(speechManager.isListening, isTrue);
    expect(startedCalled, isTrue);
  });

  test('stopListening resets state to idle', () async {
    await speechManager.startListening();
    await speechManager.stopListening();
    expect(speechManager.isListening, isFalse);
    expect(speechManager.state, equals(STTState.idle));
  });
}
