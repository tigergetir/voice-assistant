import '../../../../features/contact/domain/entities/contact_search_result.dart';
import '../../../../features/contact/domain/entities/contact_search_status.dart';
import '../entities/sms_command_payload.dart';
import '../entities/sms_result.dart';
import '../entities/sms_status.dart';
import '../services/sms_service.dart';

class SMSHandler {
  final SMSService smsService;

  SMSHandler(this.smsService);

  /// Validates contact search result and message payload, initiates SMS sequence
  Future<SMSResult> processSmsCandidate({
    required SMSCommandPayload payload,
    required ContactSearchResult searchResult,
    required DateTime startedAt,
  }) async {
    final stopwatch = Stopwatch()..start();

    // 1. Check if multiple contacts were found
    if (searchResult.status == ContactSearchStatus.multipleFound &&
        searchResult.candidates.length > 1) {
      stopwatch.stop();
      final count = searchResult.candidates.length;
      final contactName = payload.contactTarget;

      final message = '$contactName isimli $count kişi bulundu. Hangisine mesaj göndermek istediğinizi belirtin.';

      return SMSResult.failure(
        status: SMSStatus.multipleContactsFound,
        errorMessage: 'Birden fazla eşleşen kişi bulundu ($count kişi)',
        startedAt: startedAt,
        executionTime: stopwatch.elapsed,
        contactName: contactName,
        messageBody: payload.messageBody,
        responseMessage: message,
      );
    }

    // 2. Check if contact not found
    final contact = searchResult.contact;
    if (contact == null || searchResult.status == ContactSearchStatus.notFound) {
      stopwatch.stop();
      return SMSResult.failure(
        status: SMSStatus.contactNotFound,
        errorMessage: 'Rehberde "${payload.contactTarget}" isimli bir kişi bulunamadı.',
        startedAt: startedAt,
        executionTime: stopwatch.elapsed,
        contactName: payload.contactTarget,
        messageBody: payload.messageBody,
        responseMessage: 'Rehberde "${payload.contactTarget}" isimli bir kişi bulunamadı.',
      );
    }

    // 3. Validate message body non-empty
    if (payload.messageBody.trim().isEmpty) {
      stopwatch.stop();
      return SMSResult.failure(
        status: SMSStatus.emptyMessage,
        errorMessage: 'Gönderilecek mesaj içeriği boş.',
        startedAt: startedAt,
        executionTime: stopwatch.elapsed,
        contactName: contact.displayName,
        phoneNumber: contact.phoneNumbers.isNotEmpty ? contact.phoneNumbers.first : null,
        messageBody: '',
        responseMessage: 'Mesaj içeriği boş. Lütfen iletmek istediğiniz mesajı söyleyin.',
      );
    }

    // 4. Validate contact phone numbers
    if (contact.phoneNumbers.isEmpty) {
      stopwatch.stop();
      return SMSResult.failure(
        status: SMSStatus.invalidNumber,
        errorMessage: '${contact.displayName} kişisine ait telefon numarası bulunamadı.',
        startedAt: startedAt,
        executionTime: stopwatch.elapsed,
        contactName: contact.displayName,
        messageBody: payload.messageBody,
        responseMessage: '${contact.displayName} kişisinin rehberde telefon numarası kayıtlı değil.',
      );
    }

    // 5. Select valid recipient phone number
    String? targetNumber;
    for (final number in contact.phoneNumbers) {
      if (smsService.isValidPhoneNumber(number)) {
        targetNumber = number;
        break;
      }
    }

    if (targetNumber == null) {
      stopwatch.stop();
      return SMSResult.failure(
        status: SMSStatus.invalidNumber,
        errorMessage: '${contact.displayName} kişisinin kayıtlı numarası geçersiz.',
        startedAt: startedAt,
        executionTime: stopwatch.elapsed,
        contactName: contact.displayName,
        phoneNumber: contact.phoneNumbers.first,
        messageBody: payload.messageBody,
        responseMessage: '${contact.displayName} kişisinin numarası geçersiz.',
      );
    }

    // 6. Launch SMS Intent via SMSService
    final launched = await smsService.launchSmsApp(targetNumber, payload.messageBody);
    stopwatch.stop();

    if (launched) {
      return SMSResult.successful(
        contactName: contact.displayName,
        phoneNumber: targetNumber,
        messageBody: payload.messageBody,
        startedAt: startedAt,
        executionTime: stopwatch.elapsed,
        responseMessage: '${contact.displayName} kişisine SMS mesajı hazırlanıyor...',
      );
    } else {
      return SMSResult.failure(
        status: SMSStatus.noSmsApp,
        errorMessage: 'SMS uygulaması başlatılamadı.',
        startedAt: startedAt,
        executionTime: stopwatch.elapsed,
        contactName: contact.displayName,
        phoneNumber: targetNumber,
        messageBody: payload.messageBody,
        responseMessage: 'SMS uygulaması başlatılamadı.',
      );
    }
  }
}
