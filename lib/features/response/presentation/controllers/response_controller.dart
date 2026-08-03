import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../command/entities/command_analysis_result.dart';
import '../../entities/response_entity.dart';
import '../../services/response_engine_service.dart';
import '../../services/tts_service.dart';

final ttsServiceProvider = Provider<TtsService>((ref) {
  final service = TtsService();
  service.init();
  ref.onDispose(() {
    service.dispose();
  });
  return service;
});

final responseEngineServiceProvider = Provider<ResponseEngineService>((ref) {
  final tts = ref.watch(ttsServiceProvider);
  final service = ResponseEngineService(tts);
  service.init();
  return service;
});

final responseControllerProvider =
    StateNotifierProvider<ResponseController, ResponseEntity?>((ref) {
  return ResponseController(ref.watch(responseEngineServiceProvider));
});

class ResponseController extends StateNotifier<ResponseEntity?> {
  final ResponseEngineService _engineService;

  ResponseController(this._engineService) : super(null);

  ResponseEntity generateResponse(CommandAnalysisResult analysisResult) {
    final response = _engineService.generateResponse(analysisResult);
    state = response;
    return response;
  }

  void reset() {
    state = null;
  }
}
