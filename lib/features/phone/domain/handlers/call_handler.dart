import '../../../../features/contact/domain/entities/contact_search_result.dart';
import '../../../../features/contact/domain/entities/contact_search_status.dart';
import '../entities/call_result.dart';
import '../entities/call_status.dart';
import '../services/phone_service.dart';

class CallHandler {
  final PhoneService phoneService;

  CallHandler(this.phoneService);

  /// Validates contact search result and initiates call sequence or returns disambiguation info
  Future<CallResult> processCallCandidate({
    required String query,
    required ContactSearchResult searchResult,
    required DateTime startedAt,
  }) async {
    final stopwatch = Stopwatch()..start();

    // 1. Check if multiple contacts were found
    if (searchResult.status == ContactSearchStatus.multipleFound &&
        searchResult.candidates.length > 1) {
      stopwatch.stop();
      final count = searchResult.candidates.length;
      final contactName = searchResult.candidates.first.firstName.isNotEmpty
          ? searchResult.candidates.first.firstName
          : query;

      final message = '$contactName isimli $count kişi bulundu. Kimi aramak istediğinizi belirtin.';

      return CallResult.failure(
        status: CallStatus.multipleContactsFound,
        errorMessage: 'Birden fazla eşleşen kişi bulundu ($count kişi)',
        startedAt: startedAt,
        executionTime: stopwatch.elapsed,
        contactName: contactName,
        responseMessage: message,
      );
    }

    // 2. Check if contact not found
    final contact = searchResult.contact;
    if (contact == null || searchResult.status == ContactSearchStatus.notFound) {
      stopwatch.stop();
      return CallResult.failure(
        status: CallStatus.contactNotFound,
        errorMessage: 'Rehberde "$query" isimli bir kişi bulunamadı.',
        startedAt: startedAt,
        executionTime: stopwatch.elapsed,
        contactName: query,
        responseMessage: 'Rehberde "$query" isimli bir kişi bulunamadı.',
      );
    }

    // 3. Validate contact phone numbers
    if (contact.phoneNumbers.isEmpty) {
      stopwatch.stop();
      return CallResult.failure(
        status: CallStatus.invalidNumber,
        errorMessage: '${contact.displayName} kişisine ait telefon numarası bulunamadı.',
        startedAt: startedAt,
        executionTime: stopwatch.elapsed,
        contactName: contact.displayName,
        responseMessage: '${contact.displayName} kişisinin rehberde telefon numarası kayıtlı değil.',
      );
    }

    // 4. Select number (first valid number)
    String? targetNumber;
    for (final number in contact.phoneNumbers) {
      if (phoneService.isValidPhoneNumber(number)) {
        targetNumber = number;
        break;
      }
    }

    if (targetNumber == null) {
      stopwatch.stop();
      return CallResult.failure(
        status: CallStatus.invalidNumber,
        errorMessage: '${contact.displayName} kişisinin kayıtlı numarası geçersiz: "${contact.phoneNumbers.first}"',
        startedAt: startedAt,
        executionTime: stopwatch.elapsed,
        contactName: contact.displayName,
        phoneNumber: contact.phoneNumbers.first,
        responseMessage: '${contact.displayName} kişisinin numarası geçersiz.',
      );
    }

    // 5. Dispatch to PhoneService dialer
    final launched = await phoneService.launchPhoneDialer(targetNumber);
    stopwatch.stop();

    if (launched) {
      return CallResult.successful(
        contactName: contact.displayName,
        phoneNumber: targetNumber,
        startedAt: startedAt,
        executionTime: stopwatch.elapsed,
        responseMessage: '${contact.displayName} aranıyor...',
      );
    } else {
      return CallResult.failure(
        status: CallStatus.noPhoneApp,
        errorMessage: 'Arama uygulaması başlatılamadı.',
        startedAt: startedAt,
        executionTime: stopwatch.elapsed,
        contactName: contact.displayName,
        phoneNumber: targetNumber,
        responseMessage: 'Arama uygulaması başlatılamadı.',
      );
    }
  }
}
