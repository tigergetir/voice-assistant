import 'package:jarvis/core/engine/base_engine.dart';
import 'package:jarvis/core/utils/logger/app_logger.dart';
import 'developer_engine_service.dart';

class DeveloperEngine extends BaseEngine {
  final DeveloperEngineService service;

  DeveloperEngine(this.service)
      : super(
          id: 'engine_developer',
          name: 'Developer & Diagnostics Engine',
        );

  @override
  Future<void> onInitialize() async {
    AppLogger.info('Initializing Developer & Diagnostics Engine...');
  }

  @override
  Future<void> onStart() async {
    AppLogger.info('Starting Developer & Diagnostics Engine...');
  }

  @override
  Future<void> onStop() async {
    AppLogger.info('Stopping Developer & Diagnostics Engine...');
  }

  @override
  Future<void> onDispose() async {
    AppLogger.info('Disposing Developer & Diagnostics Engine...');
  }
}
