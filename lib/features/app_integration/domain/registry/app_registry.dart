import '../entities/app_info_entity.dart';
import '../entities/app_integration_action.dart';
import '../handlers/base_app_integration_handler.dart';
import '../handlers/impl/calculator_handler.dart';
import '../handlers/impl/calendar_handler.dart';
import '../handlers/impl/camera_handler.dart';
import '../handlers/impl/chrome_handler.dart';
import '../handlers/impl/clock_handler.dart';
import '../handlers/impl/discord_handler.dart';
import '../handlers/impl/facebook_handler.dart';
import '../handlers/impl/files_handler.dart';
import '../handlers/impl/gallery_handler.dart';
import '../handlers/impl/gmail_handler.dart';
import '../handlers/impl/google_drive_handler.dart';
import '../handlers/impl/google_maps_handler.dart';
import '../handlers/impl/google_photos_handler.dart';
import '../handlers/impl/instagram_handler.dart';
import '../handlers/impl/messages_handler.dart';
import '../handlers/impl/notes_handler.dart';
import '../handlers/impl/phone_handler.dart';
import '../handlers/impl/spotify_handler.dart';
import '../handlers/impl/telegram_handler.dart';
import '../handlers/impl/whatsapp_handler.dart';
import '../handlers/impl/x_handler.dart';
import '../handlers/impl/youtube_handler.dart';
import '../platform/platform_intent_launcher.dart';
import '../../../../core/utils/logger/app_logger.dart';

class AppRegistry {
  final Map<String, BaseAppIntegrationHandler> _handlers = {};

  AppRegistry([PlatformIntentLauncher launcher = const PlatformIntentLauncher()]) {
    _registerDefaultHandlers(launcher);
  }

  void _registerDefaultHandlers(PlatformIntentLauncher launcher) {
    registerHandler(WhatsAppIntegrationHandler(launcher));
    registerHandler(TelegramIntegrationHandler(launcher));
    registerHandler(DiscordIntegrationHandler(launcher));
    registerHandler(SpotifyIntegrationHandler(launcher));
    registerHandler(YouTubeIntegrationHandler(launcher));
    registerHandler(ChromeIntegrationHandler(launcher));
    registerHandler(GoogleMapsIntegrationHandler(launcher));
    registerHandler(GmailIntegrationHandler(launcher));
    registerHandler(GoogleDriveIntegrationHandler(launcher));
    registerHandler(GooglePhotosIntegrationHandler(launcher));
    registerHandler(InstagramIntegrationHandler(launcher));
    registerHandler(XIntegrationHandler(launcher));
    registerHandler(FacebookIntegrationHandler(launcher));
    registerHandler(FilesIntegrationHandler(launcher));
    registerHandler(PhoneIntegrationHandler(launcher));
    registerHandler(MessagesIntegrationHandler(launcher));
    registerHandler(CameraIntegrationHandler(launcher));
    registerHandler(GalleryIntegrationHandler(launcher));
    registerHandler(CalculatorIntegrationHandler(launcher));
    registerHandler(ClockIntegrationHandler(launcher));
    registerHandler(CalendarIntegrationHandler(launcher));
    registerHandler(NotesIntegrationHandler(launcher));
  }

  void registerHandler(BaseAppIntegrationHandler handler) {
    _handlers[handler.appInfo.packageName] = handler;
    AppLogger.info('Registered app integration handler: ${handler.appInfo.applicationName} (${handler.appInfo.packageName})');
  }

  List<BaseAppIntegrationHandler> get allHandlers => _handlers.values.toList();

  List<AppInfoEntity> get registeredApps =>
      _handlers.values.map((h) => h.appInfo).toList();

  int get installedAppsCount =>
      _handlers.values.where((h) => h.appInfo.installed).length;

  int get supportedIntegrationsCount => _handlers.length;

  BaseAppIntegrationHandler? getHandler(String query) {
    if (_handlers.containsKey(query)) {
      return _handlers[query];
    }
    final normalized = query.trim().toLowerCase();
    for (final handler in _handlers.values) {
      final appName = handler.appInfo.applicationName.toLowerCase();
      final pkgName = handler.appInfo.packageName.toLowerCase();
      if (appName == normalized || pkgName == normalized || appName.contains(normalized)) {
        return handler;
      }
    }
    return null;
  }

  Future<void> initializeAll() async {
    for (final handler in _handlers.values) {
      await handler.initialize();
    }
    AppLogger.info('All ${handlersCount} application integration handlers initialized.');
  }

  int get handlersCount => _handlers.length;

  Future<void> disposeAll() async {
    for (final handler in _handlers.values) {
      await handler.dispose();
    }
    _handlers.clear();
  }
}
