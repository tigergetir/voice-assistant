import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../permission/presentation/controllers/permission_controller.dart';
import '../../data/repository/file_repository_impl.dart';
import '../../domain/entities/file_result.dart';
import '../../domain/platform/file_platform_service.dart';
import '../../domain/repository/file_repository.dart';
import '../../domain/services/file_engine.dart';
import '../../domain/services/file_engine_service.dart';
import 'file_state.dart';

final fileRepositoryProvider = Provider<FileRepository>((ref) {
  return FileRepositoryImpl();
});

final filePlatformServiceProvider = Provider<FilePlatformService>((ref) {
  return FilePlatformServiceImpl();
});

final fileEngineServiceProvider = Provider<FileEngineService>((ref) {
  final repository = ref.watch(fileRepositoryProvider);
  final platformService = ref.watch(filePlatformServiceProvider);
  final permissionEngine = ref.watch(permissionEngineProvider);

  final service = FileEngineService(
    repository: repository,
    platformService: platformService,
    permissionEngine: permissionEngine,
  );
  service.init();
  ref.onDispose(() => service.dispose());
  return service;
});

final fileEngineProvider = Provider<FileEngine>((ref) {
  final service = ref.watch(fileEngineServiceProvider);
  return FileEngine(service);
});

class FileController extends StateNotifier<FileState> {
  final FileEngineService _service;

  FileController(this._service) : super(const FileState()) {
    refresh();
  }

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true);
    final lastOpened = await _service.getLastOpenedFile();

    state = state.copyWith(
      lastOpenedFile: lastOpened,
      isLoading: false,
    );
  }

  Future<FileResult> processFileCommand(String commandText) async {
    state = state.copyWith(isLoading: true, lastQuery: commandText);
    final result = await _service.processFileCommand(commandText);
    await refresh();

    state = state.copyWith(
      isLoading: false,
      lastResult: result,
    );

    return result;
  }
}

final fileControllerProvider =
    StateNotifierProvider<FileController, FileState>((ref) {
  final service = ref.watch(fileEngineServiceProvider);
  return FileController(service);
});
