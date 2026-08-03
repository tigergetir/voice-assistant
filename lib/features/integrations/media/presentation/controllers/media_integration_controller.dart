import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jarvis/core/bus/event_bus.dart';
import '../../domain/entities/media_result.dart';
import '../../domain/models/media_app_model.dart';
import '../../domain/services/media_engine_service.dart';
import '../../domain/services/media_integration_engine.dart';

class MediaIntegrationState {
  final MediaAppModel defaultApp;
  final MediaAppModel? activeApp;
  final MediaAppModel? lastOpenedApp;
  final String playbackState;

  const MediaIntegrationState({
    required this.defaultApp,
    this.activeApp,
    this.lastOpenedApp,
    this.playbackState = 'STOPPED',
  });

  MediaIntegrationState copyWith({
    MediaAppModel? defaultApp,
    MediaAppModel? activeApp,
    MediaAppModel? lastOpenedApp,
    String? playbackState,
  }) {
    return MediaIntegrationState(
      defaultApp: defaultApp ?? this.defaultApp,
      activeApp: activeApp ?? this.activeApp,
      lastOpenedApp: lastOpenedApp ?? this.lastOpenedApp,
      playbackState: playbackState ?? this.playbackState,
    );
  }
}

class MediaIntegrationController extends StateNotifier<MediaIntegrationState> {
  final MediaEngineService _service;

  MediaIntegrationController(this._service)
      : super(MediaIntegrationState(
          defaultApp: _service.registry.defaultApp,
          activeApp: _service.activeApp,
          lastOpenedApp: _service.lastOpenedApp,
          playbackState: _service.playbackState,
        ));

  void _updateState() {
    state = state.copyWith(
      defaultApp: _service.registry.defaultApp,
      activeApp: _service.activeApp,
      lastOpenedApp: _service.lastOpenedApp,
      playbackState: _service.playbackState,
    );
  }

  Future<MediaResult> processCommand(String text) async {
    final result = await _service.processCommandText(text);
    _updateState();
    return result;
  }

  void refreshState() {
    _updateState();
  }
}

final mediaEngineServiceProvider = Provider<MediaEngineService>((ref) {
  final eventBus = EventBus();
  return MediaEngineService(eventBus);
});

final mediaIntegrationEngineProvider = Provider<MediaIntegrationEngine>((ref) {
  final service = ref.watch(mediaEngineServiceProvider);
  return MediaIntegrationEngine(service);
});

final mediaIntegrationControllerProvider =
    StateNotifierProvider<MediaIntegrationController, MediaIntegrationState>((ref) {
  final service = ref.watch(mediaEngineServiceProvider);
  return MediaIntegrationController(service);
});
