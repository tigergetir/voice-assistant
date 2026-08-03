import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/kernel/application_kernel.dart';
import '../../../voice/presentation/controllers/voice_controller.dart';
import '../../domain/base_wake_word_provider.dart';
import '../../domain/simulated_wake_word_provider.dart';
import '../../domain/speech_to_text_wake_word_provider.dart';
import '../../models/wake_word_config.dart';
import '../../models/wake_word_state_model.dart';
import '../../services/wake_word_engine.dart';

final wakeWordProviderProvider = Provider<BaseWakeWordProvider>((ref) {
  return SpeechToTextWakeWordProvider(ref.watch(voiceServiceProvider));
});

final wakeWordEngineProvider = Provider<WakeWordEngine>((ref) {
  final provider = ref.watch(wakeWordProviderProvider);
  final eventBus = ApplicationKernel().eventBus;
  final engine = WakeWordEngine(provider: provider, eventBus: eventBus);
  engine.initialize();
  return engine;
});

final wakeWordControllerProvider =
    StateNotifierProvider<WakeWordController, WakeWordStateModel>((ref) {
      return WakeWordController(ref.watch(wakeWordEngineProvider));
    });

class WakeWordController extends StateNotifier<WakeWordStateModel> {
  final WakeWordEngine _engine;

  WakeWordController(this._engine) : super(_engine.stateModel);

  Future<void> startListening() async {
    await _engine.startListening();
    state = _engine.stateModel;
  }

  Future<void> stopListening() async {
    await _engine.stopListening();
    state = _engine.stateModel;
  }

  void triggerSimulatedDetection([String? keyword]) {
    if (_engine.provider is SimulatedWakeWordProvider) {
      (_engine.provider as SimulatedWakeWordProvider).triggerSimulatedDetection(
        keyword,
      );
      state = _engine.stateModel;
    }
  }

  void updateConfig(WakeWordConfig config) {
    state = state.copyWith(config: config);
  }
}
