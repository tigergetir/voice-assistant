import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/voice_experience/services/tts/text_to_speech_manager.dart';

void main() {
  late TextToSpeechManager ttsManager;

  setUp(() {
    ttsManager = TextToSpeechManager();
  });

  tearDown(() {
    ttsManager.stop();
  });

  test('TTS initial state is idle with default parameters', () {
    expect(ttsManager.state, equals(TTSState.idle));
    expect(ttsManager.speechRate, equals(1.0));
    expect(ttsManager.pitch, equals(1.0));
    expect(ttsManager.volume, equals(1.0));
    expect(ttsManager.isSpeaking, isFalse);
  });

  test('setSpeechRate clamps within valid boundaries', () {
    ttsManager.setSpeechRate(0.2);
    expect(ttsManager.speechRate, equals(0.5));

    ttsManager.setSpeechRate(3.0);
    expect(ttsManager.speechRate, equals(2.0));

    ttsManager.setSpeechRate(1.2);
    expect(ttsManager.speechRate, equals(1.2));
  });

  test('setPitch clamps within valid boundaries', () {
    ttsManager.setPitch(0.1);
    expect(ttsManager.pitch, equals(0.5));

    ttsManager.setPitch(2.5);
    expect(ttsManager.pitch, equals(2.0));
  });

  test('speak puts item into queue and starts processing', () async {
    bool startCalled = false;
    ttsManager.onStart = () {
      startCalled = true;
    };

    final future = ttsManager.speak('Test speech message');
    expect(ttsManager.isSpeaking, isTrue);
    expect(startCalled, isTrue);

    await future;
    expect(ttsManager.state, equals(TTSState.idle));
  });

  test('speakPriority clears/interrupts current speech', () async {
    ttsManager.speak('First long text sentence that would normally take time');
    expect(ttsManager.isSpeaking, isTrue);

    final priorityFuture = ttsManager.speakPriority('Priority urgent message');
    expect(ttsManager.currentItem?.text, equals('Priority urgent message'));

    await priorityFuture;
    expect(ttsManager.state, equals(TTSState.idle));
  });

  test('pause and resume adjust TTSState correctly', () async {
    ttsManager.speak('Testing pause and resume functionality');
    ttsManager.pause();
    expect(ttsManager.state, equals(TTSState.paused));

    ttsManager.resume();
    expect(ttsManager.state, equals(TTSState.speaking));
  });

  test('stop clears queue and resets state', () {
    ttsManager.speak('Sample 1');
    ttsManager.speak('Sample 2');
    expect(ttsManager.queueLength, equals(1));

    ttsManager.stop();
    expect(ttsManager.queueLength, equals(0));
    expect(ttsManager.isSpeaking, isFalse);
  });
}
