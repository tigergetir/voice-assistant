import '../platform/platform_intent_launcher.dart';
import '../../../../core/base/base_service.dart';
import '../../../../core/bus/event_bus.dart';
import '../../../../core/events/jarvis_event.dart';
import '../../../../core/events/jarvis_event_type.dart';
import '../../../../core/utils/logger/app_logger.dart';

class ShareEngineService extends BaseService {
  final EventBus _eventBus;
  final PlatformIntentLauncher _launcher;

  ShareEngineService(this._eventBus, [this._launcher = const PlatformIntentLauncher()]);

  @override
  Future<void> onInit() async {
    AppLogger.info('ShareEngineService initialized.');
  }

  Future<bool> shareText(String text, {String? targetPackage}) async {
    AppLogger.info('ShareEngine sharing text: "$text" to package: $targetPackage');
    
    _eventBus.publish(
      JarvisEvent(
        sourceEngine: 'SHARE_ENGINE',
        targetEngine: 'ALL',
        eventType: JarvisEventType.shareStarted,
        payload: {'type': 'TEXT', 'text': text, 'targetPackage': targetPackage},
      ),
    );

    if (targetPackage == 'com.whatsapp') {
      final uri = 'whatsapp://send?text=${Uri.encodeComponent(text)}';
      return await _launcher.launchUri(uri);
    } else if (targetPackage == 'org.telegram.messenger') {
      final uri = 'tg://msg?text=${Uri.encodeComponent(text)}';
      return await _launcher.launchUri(uri);
    } else {
      // Fallback share sheet intent simulation
      return true;
    }
  }

  Future<bool> shareImage(String imagePath, {String? targetPackage}) async {
    AppLogger.info('ShareEngine sharing image: "$imagePath" to package: $targetPackage');

    _eventBus.publish(
      JarvisEvent(
        sourceEngine: 'SHARE_ENGINE',
        targetEngine: 'ALL',
        eventType: JarvisEventType.shareStarted,
        payload: {'type': 'IMAGE', 'path': imagePath, 'targetPackage': targetPackage},
      ),
    );

    return true;
  }

  Future<bool> sharePdf(String pdfPath, {String? targetPackage}) async {
    AppLogger.info('ShareEngine sharing PDF: "$pdfPath" to package: $targetPackage');

    _eventBus.publish(
      JarvisEvent(
        sourceEngine: 'SHARE_ENGINE',
        targetEngine: 'ALL',
        eventType: JarvisEventType.shareStarted,
        payload: {'type': 'PDF', 'path': pdfPath, 'targetPackage': targetPackage},
      ),
    );

    return true;
  }

  Future<bool> shareFile(String filePath, {String? mimeType, String? targetPackage}) async {
    AppLogger.info('ShareEngine sharing File: "$filePath" ($mimeType) to package: $targetPackage');

    _eventBus.publish(
      JarvisEvent(
        sourceEngine: 'SHARE_ENGINE',
        targetEngine: 'ALL',
        eventType: JarvisEventType.shareStarted,
        payload: {'type': 'FILE', 'path': filePath, 'mimeType': mimeType, 'targetPackage': targetPackage},
      ),
    );

    return true;
  }

  @override
  Future<void> onDispose() async {}
}
