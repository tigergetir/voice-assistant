import '../../../command/entities/command_analysis_result.dart';
import '../../../command/entities/command_intent.dart';
import '../../../media/domain/services/media_engine_service.dart';
import '../../entities/action_result_entity.dart';
import '../../services/app_launcher_service.dart';
import 'base_action_handler.dart';

class ControlMediaHandler implements BaseActionHandler {
  final MediaEngineService? _mediaEngineService;
  final AppLauncherService _appLauncherService;

  ControlMediaHandler(this._mediaEngineService, this._appLauncherService);

  @override
  String get name => 'ControlMediaHandler';

  @override
  bool canHandle(CommandIntent intent, Map<String, dynamic> parameters) {
    return intent == CommandIntent.controlMedia;
  }

  @override
  Future<bool> validate(CommandAnalysisResult commandResult) async {
    return commandResult.intentCode == CommandIntent.controlMedia.code;
  }

  @override
  Future<ActionResultEntity> execute(CommandAnalysisResult commandResult) async {
    final stopwatch = Stopwatch()..start();
    final query = commandResult.parameters['query']?.toString() ?? commandResult.parameters['target']?.toString();
    final appName = commandResult.parameters['app']?.toString() ?? 'Spotify';
    final artist = commandResult.parameters['artist']?.toString();
    final track = commandResult.parameters['track']?.toString();

    // If command contains a specific song/artist query, trigger direct app search & launch
    if (query != null && query.isNotEmpty) {
      final playResult = await _appLauncherService.playSpotifyQuery(query, artist: artist, track: track);
      stopwatch.stop();

      final String message;
      switch (playResult.status) {
        case SpotifyPlaybackStatus.played:
          message = '$appName üzerinden "$query" çalınıyor.';
          break;
        case SpotifyPlaybackStatus.premiumRequired:
          message = 'Otomatik çalma için Spotify Premium gerekiyor. "$query" Spotify\'da arandı.';
          break;
        case SpotifyPlaybackStatus.openedOnly:
          message = '$appName üzerinden "$query" arandı. Otomatik başlatmak için Spotify hesabınızı bağlayın.';
          break;
        case SpotifyPlaybackStatus.failed:
          message = '$appName üzerinden "$query" başlatılamadı.';
          break;
      }

      return ActionResultEntity(
        success: playResult.launched,
        status: playResult.confirmedPlaying ? 'SUCCESS' : 'WARNING',
        message: message,
        executionTime: stopwatch.elapsed,
        intentCode: commandResult.intentCode,
        handlerName: name,
      );
    }

    // Default media control processing (play/pause/volume)
    if (_mediaEngineService != null) {
      final result = await _mediaEngineService!.processMediaCommand(commandResult.originalText);
      stopwatch.stop();

      return ActionResultEntity(
        success: result.success,
        status: result.status,
        message: result.responseMessage,
        executionTime: stopwatch.elapsed,
        intentCode: commandResult.intentCode,
        handlerName: name,
      );
    }

    // MediaEngineService unavailable — open Spotify as default
    final success = await _appLauncherService.launchApp('Spotify');
    stopwatch.stop();

    return ActionResultEntity(
      success: success,
      status: success ? 'SUCCESS' : 'WARNING',
      message: success ? 'Spotify açılıyor.' : 'Spotify başlatılamadı.',
      executionTime: stopwatch.elapsed,
      intentCode: commandResult.intentCode,
      handlerName: name,
    );
  }

  @override
  Future<void> rollback() async {}

  @override
  void dispose() {}
}
