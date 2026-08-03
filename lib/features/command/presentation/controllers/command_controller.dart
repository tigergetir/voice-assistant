import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../entities/command_analysis_result.dart';
import '../../services/command_engine_service.dart';

final commandEngineServiceProvider = Provider<CommandEngineService>((ref) {
  final service = CommandEngineService();
  service.init();
  return service;
});

final commandControllerProvider =
    StateNotifierProvider<CommandController, CommandAnalysisResult?>((ref) {
  return CommandController(ref.watch(commandEngineServiceProvider));
});

class CommandController extends StateNotifier<CommandAnalysisResult?> {
  final CommandEngineService _engineService;

  CommandController(this._engineService) : super(null);

  CommandAnalysisResult processText(String text) {
    final result = _engineService.analyzeCommand(text);
    state = result;
    return result;
  }

  void reset() {
    state = null;
  }
}
