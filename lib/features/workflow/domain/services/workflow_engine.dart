import 'package:jarvis/core/engine/base_engine.dart';
import 'workflow_engine_service.dart';

class WorkflowEngine extends BaseEngine {
  final WorkflowEngineService service;

  WorkflowEngine(this.service)
      : super(
          id: 'engine_workflow',
          name: 'Workflow Engine',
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
