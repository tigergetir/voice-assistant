import '../../../../core/engine/base_engine.dart';
import 'file_engine_service.dart';

class FileEngine extends BaseEngine {
  final FileEngineService service;

  FileEngine(this.service)
      : super(id: 'engine_file_system', name: 'File System Engine');

  @override
  Future<void> onInitialize() async {
    await service.init();
  }

  @override
  Future<void> onDispose() async {
    await service.dispose();
  }
}
