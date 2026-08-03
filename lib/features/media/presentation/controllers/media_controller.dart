import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../permission/presentation/controllers/permission_controller.dart';
import '../../data/repository/media_repository_impl.dart';
import '../../domain/entities/media_result.dart';
import '../../domain/platform/media_platform_service.dart';
import '../../domain/repository/media_repository.dart';
import '../../domain/services/media_engine.dart';
import '../../domain/services/media_engine_service.dart';
import 'media_state.dart';

final mediaRepositoryProvider = Provider<MediaRepository>((ref) {
  return MediaRepositoryImpl();
});

final mediaPlatformServiceProvider = Provider<MediaPlatformService>((ref) {
  return MediaPlatformServiceImpl();
});

final mediaEngineServiceProvider = Provider<MediaEngineService>((ref) {
  final repository = ref.watch(mediaRepositoryProvider);
  final platformService = ref.watch(mediaPlatformServiceProvider);
  final permissionEngine = ref.watch(permissionEngineProvider);

  final service = MediaEngineService(
    repository: repository,
    platformService: platformService,
    permissionEngine: permissionEngine,
  );
  service.init();
  ref.onDispose(() => service.dispose());
  return service;
});

final mediaEngineProvider = Provider<MediaEngine>((ref) {
  final service = ref.watch(mediaEngineServiceProvider);
  return MediaEngine(service);
});

class MediaController extends StateNotifier<MediaState> {
  final MediaEngineService _service;

  MediaController(this._service) : super(const MediaState()) {
    refresh();
  }

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true);
    final mediaState = await _service.getCurrentMediaState();

    state = state.copyWith(
      mediaState: mediaState,
      isLoading: false,
    );
  }

  Future<MediaResult> processMediaCommand(String commandText) async {
    state = state.copyWith(isLoading: true, lastQuery: commandText);
    final result = await _service.processMediaCommand(commandText);
    await refresh();

    state = state.copyWith(
      isLoading: false,
      lastResult: result,
    );

    return result;
  }
}

final mediaControllerProvider =
    StateNotifierProvider<MediaController, MediaState>((ref) {
  final service = ref.watch(mediaEngineServiceProvider);
  return MediaController(service);
});
