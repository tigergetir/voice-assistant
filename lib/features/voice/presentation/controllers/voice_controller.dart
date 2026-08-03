import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/voice_state.dart';
import '../../services/voice_service.dart';

final voiceServiceProvider = Provider<VoiceService>((ref) {
  final service = VoiceService();
  ref.onDispose(() {
    service.dispose();
  });
  return service;
});

final voiceControllerProvider =
    StateNotifierProvider<VoiceController, VoiceState>((ref) {
  return VoiceController(ref.watch(voiceServiceProvider));
});

class VoiceController extends StateNotifier<VoiceState> {
  final VoiceService _voiceService;

  VoiceController(this._voiceService) : super(VoiceState.initial()) {
    initialize();
  }

  Future<void> initialize() async {
    await _voiceService.init();
    state = state.copyWith(
      hasPermission: _voiceService.hasPermission,
    );
  }

  Future<void> requestPermission() async {
    final granted = await _voiceService.checkAndRequestPermission();
    state = state.copyWith(
      hasPermission: granted,
      errorMessage: granted ? null : 'Mikrofon kullanımı için izin gerekli.',
    );
  }

  Future<void> startListening() async {
    if (state.isListening) {
      await stopListening();
      return;
    }

    state = state.copyWith(
      isListening: true,
      recognizedText: '',
      isFinalResult: false,
      errorMessage: null,
    );

    await _voiceService.startListening(
      onResult: (text, confidence, isFinal) {
        state = state.copyWith(
          recognizedText: text,
          isFinalResult: isFinal,
          confidence: confidence,
        );
      },
      onError: (error) {
        state = state.copyWith(
          isListening: false,
          errorMessage: error,
        );
      },
      onStarted: () {
        state = state.copyWith(isListening: true);
      },
      onStopped: () {
        state = state.copyWith(isListening: false);
      },
    );
  }

  Future<void> stopListening() async {
    await _voiceService.stopListening();
    state = state.copyWith(isListening: false);
  }

  Future<void> cancelListening() async {
    await _voiceService.cancelListening();
    state = state.copyWith(
      isListening: false,
      recognizedText: '',
    );
  }

  void clearText() {
    state = state.copyWith(recognizedText: '');
  }

  @override
  void dispose() {
    _voiceService.dispose();
    super.dispose();
  }
}
