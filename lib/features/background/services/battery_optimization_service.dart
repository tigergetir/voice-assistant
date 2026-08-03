import 'package:permission_handler/permission_handler.dart';
import '../../../core/base/base_service.dart';
import '../../../core/utils/logger/app_logger.dart';

class BatteryOptimizationService extends BaseService {
  @override
  Future<void> onInit() async {
    AppLogger.info('BatteryOptimizationService initialized.');
  }

  Future<bool> isBatteryOptimizationIgnored() async {
    try {
      final status = await Permission.ignoreBatteryOptimizations.status;
      return status.isGranted;
    } catch (e) {
      AppLogger.error('Failed to check battery optimization status', e);
      return false;
    }
  }

  /// Guides user to disable battery optimization in system settings.
  Future<bool> requestIgnoreBatteryOptimization() async {
    try {
      final status = await Permission.ignoreBatteryOptimizations.request();
      AppLogger.info('Battery optimization request status: ${status.isGranted}');
      return status.isGranted;
    } catch (e) {
      AppLogger.error('Failed requesting battery optimization ignore', e);
      return false;
    }
  }
}
