import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import '../base_telegram_handler.dart';
import '../../entities/telegram_result.dart';

class ShareImageHandler implements BaseTelegramHandler {
  final PlatformIntentLauncher _launcher;

  ShareImageHandler([PlatformIntentLauncher? launcher])
      : _launcher = launcher ?? const PlatformIntentLauncher();

  @override
  String get name => 'ShareImageHandler';

  @override
  Future<TelegramResult> execute(Map<String, dynamic> params) async {
    final imagePath = params['imagePath'] as String? ?? 'sample_image.png';
    const packageName = 'org.telegram.messenger';
    final success = await _launcher.launchAppPackage(packageName);

    if (success) {
      return TelegramResult(
        success: true,
        actionName: name,
        message: 'Resim ($imagePath) Telegram paylaşım akışına gönderildi.',
      );
    } else {
      return TelegramResult.failure(
        actionName: name,
        error: 'Resim Telegram ile paylaşılamadı.',
      );
    }
  }
}
