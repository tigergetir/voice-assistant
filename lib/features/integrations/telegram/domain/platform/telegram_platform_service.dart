import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';

class TelegramPlatformService {
  final PlatformIntentLauncher _launcher;

  TelegramPlatformService([PlatformIntentLauncher? launcher])
      : _launcher = launcher ?? const PlatformIntentLauncher();

  Future<bool> isInstalled() async {
    return true;
  }

  Future<bool> launchApp() async {
    return await _launcher.launchAppPackage('org.telegram.messenger');
  }

  Future<bool> openDeepLink(String uriString, {String? fallbackUrl}) async {
    return await _launcher.launchUri(uriString, fallbackUrl: fallbackUrl);
  }
}
