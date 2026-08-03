import 'package:jarvis/core/utils/logger/app_logger.dart';
import '../models/media_app_model.dart';

class MediaAppRegistry {
  final Map<String, MediaAppModel> _registeredApps = {};
  String _defaultPackageName = 'com.spotify.music';

  MediaAppRegistry() {
    _initDefaultApps();
  }

  void _initDefaultApps() {
    registerApp(const MediaAppModel(
      applicationName: 'Spotify',
      packageName: 'com.spotify.music',
      isDefaultPlayer: true,
    ));
    registerApp(const MediaAppModel(
      applicationName: 'YouTube Music',
      packageName: 'com.google.android.apps.youtube.music',
    ));
    registerApp(const MediaAppModel(
      applicationName: 'YouTube',
      packageName: 'com.google.android.youtube',
    ));
    registerApp(const MediaAppModel(
      applicationName: 'VLC',
      packageName: 'org.videolan.vlc',
    ));
    registerApp(const MediaAppModel(
      applicationName: 'Poweramp',
      packageName: 'com.maxmpz.audioplayer',
    ));
    registerApp(const MediaAppModel(
      applicationName: 'Samsung Music',
      packageName: 'com.sec.android.app.music',
    ));
    registerApp(const MediaAppModel(
      applicationName: 'Sistem Medya Oynatıcısı',
      packageName: 'com.google.android.music',
    ));
  }

  void registerApp(MediaAppModel app) {
    _registeredApps[app.packageName] = app;
    AppLogger.info('Registered media app integration: ${app.applicationName} (${app.packageName})');
  }

  MediaAppModel? getAppByPackage(String packageName) {
    return _registeredApps[packageName];
  }

  MediaAppModel? getAppByName(String name) {
    final lower = name.toLowerCase().trim();
    for (final app in _registeredApps.values) {
      if (app.applicationName.toLowerCase().contains(lower)) {
        return app;
      }
    }
    return null;
  }

  List<MediaAppModel> get allApps => _registeredApps.values.toList();

  MediaAppModel get defaultApp {
    return _registeredApps[_defaultPackageName] ?? _registeredApps.values.first;
  }

  void setDefaultApp(String packageName) {
    if (_registeredApps.containsKey(packageName)) {
      _defaultPackageName = packageName;
      AppLogger.info('Default media player set to: $packageName');
    }
  }
}
