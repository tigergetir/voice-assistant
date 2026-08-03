import 'package:jarvis/core/engine/base_engine.dart';
import 'nlp_engine_service.dart';

class NLPEngine extends BaseEngine {
  final NLPEngineService service;

  NLPEngine(this.service)
      : super(
          id: 'engine_nlp',
          name: 'Rule-Based NLP Engine',
        );

  @override
  Future<void> onInitialize() async {
    // Engine lifecycle initialization
  }

  @override
  Future<void> onDispose() async {
    // Engine lifecycle cleanup
  }
}
