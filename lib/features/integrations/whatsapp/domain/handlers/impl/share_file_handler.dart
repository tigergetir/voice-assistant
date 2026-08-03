import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import '../base_whatsapp_handler.dart';
import '../../entities/whatsapp_result.dart';

class ShareFileHandler implements BaseWhatsAppHandler {
  final PlatformIntentLauncher _launcher;

  ShareFileHandler([PlatformIntentLauncher? launcher])
      : _launcher = launcher ?? const PlatformIntentLauncher();

  @override
  String get name => 'ShareFileHandler';

  @override
  Future<WhatsAppResult> execute(Map<String, dynamic> params) async {
    final filePath = params['filePath'] as String? ?? 'document.pdf';
    final fileType = params['fileType'] as String? ?? 'PDF';
    const packageName = 'com.whatsapp';
    final success = await _launcher.launchAppPackage(packageName);

    if (success) {
      return WhatsAppResult(
        success: true,
        actionName: name,
        message: '$fileType ($filePath) WhatsApp paylaşım akışına gönderildi.',
      );
    } else {
      return WhatsAppResult.failure(
        actionName: name,
        error: '$fileType dosyası WhatsApp ile paylaşılamadı.',
      );
    }
  }
}
