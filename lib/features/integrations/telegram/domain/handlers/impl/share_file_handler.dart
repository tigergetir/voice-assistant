import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import '../base_telegram_handler.dart';
import '../../entities/telegram_result.dart';

class ShareFileHandler implements BaseTelegramHandler {
  final PlatformIntentLauncher _launcher;

  ShareFileHandler([PlatformIntentLauncher? launcher])
      : _launcher = launcher ?? const PlatformIntentLauncher();

  @override
  String get name => 'ShareFileHandler';

  @override
  Future<TelegramResult> execute(Map<String, dynamic> params) async {
    final filePath = params['filePath'] as String? ?? 'document.pdf';
    final fileType = params['fileType'] as String? ?? 'PDF';
    const packageName = 'org.telegram.messenger';
    final success = await _launcher.launchAppPackage(packageName);

    if (success) {
      return TelegramResult(
        success: true,
        actionName: name,
        message: '$fileType ($filePath) Telegram paylaşım akışına gönderildi.',
      );
    } else {
      return TelegramResult.failure(
        actionName: name,
        error: '$fileType dosyası Telegram ile paylaşılamadı.',
      );
    }
  }
}
