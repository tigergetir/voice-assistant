import '../../../core/engine/base_engine.dart';
import 'command_engine_service.dart';

class CommandEngine extends BaseEngine {
  final CommandEngineService service;

  CommandEngine(this.service)
      : super(id: 'engine_command', name: 'Command Engine');

  @override
  Future<void> onInitialize() async {
    await service.init();
  }

  @override
  Future<void> onDispose() async {
    await service.dispose();
  }
}
