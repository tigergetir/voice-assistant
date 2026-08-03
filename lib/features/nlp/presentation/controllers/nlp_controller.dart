import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jarvis/core/bus/event_bus.dart';
import '../../domain/models/nlp_result.dart';
import '../../domain/services/nlp_engine.dart';
import '../../domain/services/nlp_engine_service.dart';

class NlpState {
  final String lastIntent;
  final double confidence;
  final String normalizedCommand;
  final int durationMs;

  const NlpState({
    this.lastIntent = 'Henüz işlenmedi',
    this.confidence = 0.0,
    this.normalizedCommand = '-',
    this.durationMs = 0,
  });

  NlpState copyWith({
    String? lastIntent,
    double? confidence,
    String? normalizedCommand,
    int? durationMs,
  }) {
    return NlpState(
      lastIntent: lastIntent ?? this.lastIntent,
      confidence: confidence ?? this.confidence,
      normalizedCommand: normalizedCommand ?? this.normalizedCommand,
      durationMs: durationMs ?? this.durationMs,
    );
  }
}

class NLPController extends StateNotifier<NlpState> {
  final NLPEngineService _service;

  NLPController(this._service)
      : super(NlpState(
          lastIntent: _service.lastResult != null
              ? '${_service.lastResult!.category.code}.${_service.lastResult!.intentAction}'
              : 'Henüz işlenmedi',
          confidence: _service.lastResult?.confidence ?? 0.0,
          normalizedCommand: _service.lastResult?.normalizedText ?? '-',
          durationMs: _service.lastResult?.durationMs ?? 0,
        ));

  void _updateState() {
    final res = _service.lastResult;
    if (res != null) {
      state = state.copyWith(
        lastIntent: '${res.category.code}.${res.intentAction}',
        confidence: res.confidence,
        normalizedCommand: res.normalizedText,
        durationMs: res.durationMs,
      );
    }
  }

  NlpResult processInput(String text) {
    final result = _service.processInput(text);
    _updateState();
    return result;
  }

  void refreshState() {
    _updateState();
  }
}

final nlpEngineServiceProvider = Provider<NLPEngineService>((ref) {
  final eventBus = EventBus();
  return NLPEngineService(eventBus);
});

final nlpEngineProvider = Provider<NLPEngine>((ref) {
  final service = ref.watch(nlpEngineServiceProvider);
  return NLPEngine(service);
});

final nlpControllerProvider = StateNotifierProvider<NLPController, NlpState>((ref) {
  final service = ref.watch(nlpEngineServiceProvider);
  return NLPController(service);
});
