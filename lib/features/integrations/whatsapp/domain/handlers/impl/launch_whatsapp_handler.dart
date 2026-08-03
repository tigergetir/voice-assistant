import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import '../base_whatsapp_handler.dart';
import '../../entities/whatsapp_result.dart';

class LaunchWhatsAppHandler implements BaseWhatsAppHandler {
  final PlatformIntentLauncher _launcher;

  LaunchWhatsAppHandler([PlatformIntentLauncher? launcher])
      : _launcher = launcher ?? const PlatformIntentLauncher();

  @override
  String get name => 'LaunchWhatsAppHandler';

  @override
  Future<WhatsAppResult> execute(Map<String, dynamic> params) async {
    const packageName = 'com.whatsapp';
    final success = await _launcher.launchAppPackage(packageName);

    if (success) {
      return WhatsAppResult(
        success: true,
        actionName: name,
        message: 'WhatsApp başarıyla açıldı.',
      );
    } else {
      return WhatsAppResult.failure(
        actionName: name,
        error: 'WhatsApp uygulaması başlatılamadı.',
      );
    }
  }
}
