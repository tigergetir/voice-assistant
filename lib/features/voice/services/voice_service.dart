import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../../../core/base/base_service.dart';
import '../../../core/utils/logger/app_logger.dart';

class VoiceService extends BaseService {
  final SpeechToText _speechToText = SpeechToText();
  bool _hasPermission = false;
  bool _isAvailable = false;
  Function()? _onCurrentStopped;

  bool get hasPermission => _hasPermission;
  bool get isAvailable => _isAvailable;
  bool get isListening => _speechToText.isListening;

  @override
  Future<void> onInit() async {
    await checkAndRequestPermission();
    if (_hasPermission) {
      await _initializeSpeech();
    }
  }

  Future<bool> checkAndRequestPermission() async {
    final status = await Permission.microphone.status;
    if (status.isGranted) {
      _hasPermission = true;
    } else {
      final requestStatus = await Permission.microphone.request();
      _hasPermission = requestStatus.isGranted;
    }
    AppLogger.info('VoiceService permission status: $_hasPermission');
    return _hasPermission;
  }

  Future<bool> _initializeSpeech() async {
    try {
      _isAvailable = await _speechToText.initialize(
        onError: (SpeechRecognitionError error) {
          AppLogger.error('SpeechToText error: ${error.errorMsg}');
          if (_onCurrentStopped != null) {
            _onCurrentStopped!();
            _onCurrentStopped = null;
          }
        },
        onStatus: (String status) {
          AppLogger.debug('SpeechToText status: $status');
          if (status == 'done' || status == 'notListening') {
            if (_onCurrentStopped != null) {
              _onCurrentStopped!();
              _onCurrentStopped = null;
            }
          }
        },
      );
      AppLogger.info('SpeechToText availability: $_isAvailable');
      return _isAvailable;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to initialize SpeechToText', e, stackTrace);
      _isAvailable = false;
      return false;
    }
  }

  Future<void> startListening({
    required Function(String text, double confidence, bool isFinal) onResult,
    required Function(String error) onError,
    required Function() onStarted,
    required Function() onStopped,
    String localeId = 'tr_TR',
  }) async {
    _onCurrentStopped = onStopped;

    if (!_hasPermission) {
      final granted = await checkAndRequestPermission();
      if (!granted) {
        onError('Mikrofon kullanımı için gerekli izin verilmedi.');
        _onCurrentStopped = null;
        return;
      }
    }

    if (!_isAvailable) {
      final ok = await _initializeSpeech();
      if (!ok) {
        onError('Cihazda ses tanıma servisi kullanılamıyor.');
        _onCurrentStopped = null;
        return;
      }
    }

    onStarted();

    try {
      await _speechToText.listen(
        onResult: (SpeechRecognitionResult result) {
          onResult(
            result.recognizedWords,
            result.confidence,
            result.finalResult,
          );
        },
        listenOptions: SpeechListenOptions(
          localeId: localeId,
          listenMode: ListenMode.dictation,
          cancelOnError: true,
          partialResults: true,
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 3),
        ),
      );
    } catch (e, stackTrace) {
      AppLogger.error('Error starting STT listening', e, stackTrace);
      onError('Ses dinleme başlatılırken hata oluştu.');
      onStopped();
      _onCurrentStopped = null;
    }
  }

  Future<void> stopListening() async {
    if (_speechToText.isListening) {
      await _speechToText.stop();
      AppLogger.info('VoiceService: listening stopped.');
    }
  }

  Future<void> cancelListening() async {
    if (_speechToText.isListening) {
      await _speechToText.cancel();
      AppLogger.info('VoiceService: listening cancelled.');
    }
  }

  @override
  Future<void> onDispose() async {
    await stopListening();
  }
}
