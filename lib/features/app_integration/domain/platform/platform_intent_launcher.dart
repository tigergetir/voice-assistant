import 'package:url_launcher/url_launcher.dart';
import '../../../../core/utils/logger/app_logger.dart';

class PlatformIntentLauncher {
  const PlatformIntentLauncher();

  Future<bool> launchUri(String uriString, {String? fallbackUrl}) async {
    try {
      final uri = Uri.parse(uriString);
      if (await canLaunchUrl(uri)) {
        final success = await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (success) {
          AppLogger.info('Successfully launched URI: $uriString');
          return true;
        }
      }

      // Try direct launch without canLaunchUrl check
      try {
        final success = await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (success) {
          AppLogger.info('Directly launched URI: $uriString');
          return true;
        }
      } catch (_) {}

      // Fallback url launch if primary deep link fails
      if (fallbackUrl != null) {
        AppLogger.warning('Primary URI failed. Trying fallback URL: $fallbackUrl');
        final fallbackUri = Uri.parse(fallbackUrl);
        try {
          final success = await launchUrl(fallbackUri, mode: LaunchMode.externalApplication);
          if (success) return true;
        } catch (_) {}
      }

      AppLogger.warning('Could not launch URI: $uriString');
      return false;
    } catch (e, stackTrace) {
      AppLogger.error('Error launching URI: $uriString', e, stackTrace);
      if (fallbackUrl != null) {
        try {
          final fallbackUri = Uri.parse(fallbackUrl);
          return await launchUrl(fallbackUri, mode: LaunchMode.externalApplication);
        } catch (_) {}
      }
      return false;
    }
  }

  Future<bool> launchAppPackage(String packageName, {String? storeUrl}) async {
    // Platform intent launch wrapper for Android / iOS
    final intentUri = 'android-app://$packageName';
    final success = await launchUri(intentUri, fallbackUrl: storeUrl);
    if (!success && storeUrl != null) {
      return await launchUri(storeUrl);
    }
    return success;
  }
}
