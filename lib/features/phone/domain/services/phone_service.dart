import 'package:url_launcher/url_launcher.dart';
import '../../../../core/utils/logger/app_logger.dart';
import '../../../../core/utils/phone/phone_number_util.dart';

class PhoneService {
  /// Validates if raw string is a valid phone number string
  bool isValidPhoneNumber(String rawNumber) {
    return PhoneNumberUtil.isValidPhoneNumber(rawNumber);
  }

  /// Sanitizes phone number string for dialer
  String sanitizePhoneNumber(String rawNumber) {
    return PhoneNumberUtil.sanitizePhoneNumber(rawNumber);
  }

  /// Creates dialer Uri object (e.g. tel:+905551112233)
  Uri createDialUri(String rawNumber) {
    final sanitized = sanitizePhoneNumber(rawNumber);
    return Uri.parse('tel:$sanitized');
  }

  /// Checks if dialer can be launched on current device platform
  Future<bool> canLaunchPhone() async {
    try {
      final dummyUri = Uri.parse('tel:112');
      return await canLaunchUrl(dummyUri);
    } catch (e) {
      return false;
    }
  }

  /// Launches platform native phone dialer app with given number
  Future<bool> launchPhoneDialer(String rawNumber) async {
    if (!isValidPhoneNumber(rawNumber)) {
      AppLogger.warning('Invalid phone number provided for dialer: "$rawNumber"');
      return false;
    }

    final dialUri = createDialUri(rawNumber);
    try {
      final canLaunch = await canLaunchUrl(dialUri);
      if (!canLaunch) {
        AppLogger.warning('System cannot launch phone URL: $dialUri');
      }

      final launched = await launchUrl(
        dialUri,
        mode: LaunchMode.externalApplication,
      );

      if (launched) {
        AppLogger.info('Phone dialer launched successfully for number: $rawNumber');
        return true;
      }
    } catch (e, stack) {
      AppLogger.error('Failed to launch phone dialer for: $rawNumber', e, stack);
    }

    return false;
  }
}
