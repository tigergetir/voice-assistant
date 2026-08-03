import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import '../base_telegram_handler.dart';
import '../../entities/telegram_result.dart';

class LaunchTelegramHandler implements BaseTelegramHandler {
  final PlatformIntentLauncher _launcher;

  LaunchTelegramHandler([PlatformIntentLauncher? launcher])
      : _launcher = launcher ?? const PlatformIntentLauncher();

  @override
  String get name => 'LaunchTelegramHandler';

  @override
  Future<TelegramResult> execute(Map<String, dynamic> params) async {
    const packageName = 'org.telegram.messenger';
    final success = await _launcher.launchAppPackage(packageName);

    if (success) {
      return TelegramResult(
        success: true,
        actionName: name,
        message: 'Telegram başarıyla açıldı.',
      );
    } else {
      return TelegramResult.failure(
        actionName: name,
        error: 'Telegram uygulaması başlatılamadı.',
      );
    }
  }
}
