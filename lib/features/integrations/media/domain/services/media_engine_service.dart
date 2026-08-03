import 'package:jarvis/core/bus/event_bus.dart';
import 'package:jarvis/core/events/jarvis_event.dart';
import 'package:jarvis/core/events/jarvis_event_type.dart';
import 'package:jarvis/core/utils/logger/app_logger.dart';
import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import '../entities/media_result.dart';
import '../handlers/base_media_handler.dart';
import '../handlers/impl/launch_media_app_handler.dart';
import '../handlers/impl/next_track_handler.dart';
import '../handlers/impl/open_album_handler.dart';
import '../handlers/impl/open_playlist_handler.dart';
import '../handlers/impl/pause_handler.dart';
import '../handlers/impl/play_handler.dart';
import '../handlers/impl/previous_track_handler.dart';
import '../models/media_app_model.dart';
import '../parser/media_command_parser.dart';
import '../platform/media_session_platform_service.dart';
import '../registry/media_app_registry.dart';

class MediaEngineService {
  final EventBus _eventBus;
  final MediaAppRegistry registry;
  final MediaSessionPlatformService platformService;
  final Map<String, BaseMediaHandler> _handlers = {};

  String _playbackState = 'STOPPED';
  MediaAppModel? _activeApp;
  MediaAppModel? _lastOpenedApp;

  MediaEngineService([
    EventBus? eventBus,
    MediaAppRegistry? appRegistry,
    MediaSessionPlatformService? platformServ,
    PlatformIntentLauncher? launcher,
  ])  : _eventBus = eventBus ?? EventBus(),
        registry = appRegistry ?? MediaAppRegistry(),
        platformService = platformServ ?? MediaSessionPlatformService() {
    final pLauncher = launcher ?? const PlatformIntentLauncher();
    _registerHandler('launchApp', LaunchMediaAppHandler(pLauncher));
    _registerHandler('play', PlayHandler(platformService));
    _registerHandler('pause', PauseHandler(platformService));
    _registerHandler('nextTrack', NextTrackHandler(platformService));
    _registerHandler('previousTrack', PreviousTrackHandler(platformService));
    _registerHandler('openPlaylist', OpenPlaylistHandler(pLauncher));
    _registerHandler('openAlbum', OpenAlbumHandler(pLauncher));

    _activeApp = registry.defaultApp;
    _lastOpenedApp = registry.defaultApp;
  }

  String get playbackState => _playbackState;
  MediaAppModel? get activeApp => _activeApp;
  MediaAppModel? get lastOpenedApp => _lastOpenedApp;

  void _registerHandler(String key, BaseMediaHandler handler) {
    _handlers[key] = handler;
  }

  Future<MediaResult> processCommandText(String commandText) async {
    AppLogger.info('MediaEngineService processing command: $commandText');
    final match = MediaCommandParser.parse(commandText);

    if (match == null) {
      final res = MediaResult.failure(
        actionName: 'ParseCommand',
        error: 'Medya komutu anlaşılamadı.',
      );
      return res;
    }

    final handler = _handlers[match.action];
    if (handler == null) {
      return MediaResult.failure(
        actionName: match.action,
        error: 'Handler bulunamadı.',
      );
    }

    final result = await handler.execute(match.params);
    final now = DateTime.now();

    if (result.success) {
      if (match.action == 'launchApp') {
        final pkgName = match.params['packageName'] as String? ?? 'com.spotify.music';
        final appModel = registry.getAppByPackage(pkgName) ??
            MediaAppModel(
              applicationName: match.params['appName'] ?? 'Medya Uygulaması',
              packageName: pkgName,
              lastOpened: now,
            );
        _activeApp = appModel.copyWith(lastOpened: now);
        _lastOpenedApp = _activeApp;

        _eventBus.publish(JarvisEvent(
          eventType: JarvisEventType.mediaAppOpened,
          sourceEngine: 'MEDIA_INTEGRATION_ENGINE',
          payload: {'appName': _activeApp!.applicationName},
        ));
      } else if (match.action == 'play') {
        _playbackState = 'PLAYING';
        _eventBus.publish(JarvisEvent(
          eventType: JarvisEventType.playbackStarted,
          sourceEngine: 'MEDIA_INTEGRATION_ENGINE',
          payload: {'activeApp': _activeApp?.applicationName},
        ));
      } else if (match.action == 'pause') {
        _playbackState = 'PAUSED';
        _eventBus.publish(JarvisEvent(
          eventType: JarvisEventType.playbackPaused,
          sourceEngine: 'MEDIA_INTEGRATION_ENGINE',
          payload: {'activeApp': _activeApp?.applicationName},
        ));
      } else if (match.action == 'nextTrack' || match.action == 'previousTrack') {
        _playbackState = 'PLAYING';
        _eventBus.publish(JarvisEvent(
          eventType: JarvisEventType.trackChanged,
          sourceEngine: 'MEDIA_INTEGRATION_ENGINE',
          payload: {'action': match.action},
        ));
      }
    }

    return result;
  }
}
