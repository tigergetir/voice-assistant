import 'package:url_launcher/url_launcher.dart';
import '../../../../core/utils/logger/app_logger.dart';
import '../../../../core/utils/phone/phone_number_util.dart';

class SMSService {
  /// Validates if raw string is a valid phone number
  bool isValidPhoneNumber(String rawNumber) {
    return PhoneNumberUtil.isValidPhoneNumber(rawNumber);
  }

  /// Sanitizes phone number string
  String sanitizePhoneNumber(String rawNumber) {
    return PhoneNumberUtil.sanitizePhoneNumber(rawNumber);
  }

  /// Creates SMS launcher Uri object (e.g. sms:+905551112233?body=hello)
  Uri createSmsUri(String rawNumber, String messageBody) {
    final sanitized = sanitizePhoneNumber(rawNumber);
    final encodedBody = Uri.encodeComponent(messageBody);
    return Uri.parse('sms:$sanitized?body=$encodedBody');
  }

  /// Launches native SMS application with recipient and message body
  Future<bool> launchSmsApp(String rawNumber, String messageBody) async {
    if (!isValidPhoneNumber(rawNumber)) {
      AppLogger.warning('Invalid phone number provided for SMS: "$rawNumber"');
      return false;
    }

    final smsUri = createSmsUri(rawNumber, messageBody);
    try {
      final canLaunch = await canLaunchUrl(smsUri);
      if (!canLaunch) {
        AppLogger.warning('System cannot launch SMS URL: $smsUri');
      }

      final launched = await launchUrl(
        smsUri,
        mode: LaunchMode.externalApplication,
      );

      if (launched) {
        AppLogger.info('SMS app launched successfully for number: $rawNumber');
        return true;
      }
    } catch (e, stack) {
      AppLogger.error('Failed to launch SMS app for: $rawNumber', e, stack);
    }

    return false;
  }
}
