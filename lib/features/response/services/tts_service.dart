import 'package:flutter_tts/flutter_tts.dart';
import '../../../core/base/base_service.dart';
import '../../../core/utils/logger/app_logger.dart';

class TtsService extends BaseService {
  final FlutterTts _flutterTts = FlutterTts();
  bool _isSpeaking = false;

  bool get isSpeaking => _isSpeaking;

  @override
  Future<void> onInit() async {
    try {
      await _flutterTts.setLanguage('tr-TR');
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);

      _flutterTts.setStartHandler(() {
        _isSpeaking = true;
        AppLogger.info('TTS speech started.');
      });

      _flutterTts.setCompletionHandler(() {
        _isSpeaking = false;
        AppLogger.info('TTS speech completed.');
      });

      _flutterTts.setErrorHandler((msg) {
        _isSpeaking = false;
        AppLogger.error('TTS error: $msg');
      });
    } catch (e, stackTrace) {
      AppLogger.error('Failed to initialize TTS Service', e, stackTrace);
    }
  }

  Future<void> speak(String text) async {
    if (text.trim().isEmpty) return;
    try {
      await stop();
      await _flutterTts.speak(text);
    } catch (e, stackTrace) {
      AppLogger.error('Failed to speak TTS message', e, stackTrace);
    }
  }

  Future<void> stop() async {
    try {
      await _flutterTts.stop();
      _isSpeaking = false;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to stop TTS', e, stackTrace);
    }
  }

  @override
  Future<void> onDispose() async {
    await stop();
  }
}
