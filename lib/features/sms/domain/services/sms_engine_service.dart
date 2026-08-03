import '../../../../features/contact/domain/services/contact_engine_service.dart';
import '../../../../features/permission/models/jarvis_permission.dart';
import '../../../../features/permission/models/jarvis_permission_status.dart';
import '../../../../features/permission/services/permission_engine.dart';
import '../entities/sms_result.dart';
import '../entities/sms_status.dart';
import '../handlers/sms_handler.dart';
import '../parser/sms_parser.dart';
import '../repository/sms_repository.dart';
import 'sms_service.dart';

class SMSEngineService {
  final ContactEngineService contactEngineService;
  final PermissionEngine permissionEngine;
  final SMSRepository repository;
  final SMSService smsService;
  late final SMSHandler smsHandler;

  SMSEngineService({
    required this.contactEngineService,
    required this.permissionEngine,
    required this.repository,
    SMSService? smsService,
  })  : smsService = smsService ?? SMSService(),
        smsHandler = SMSHandler(smsService ?? SMSService());

  Future<void> init() async {}

  /// Process SMS sequence from command string (e.g. "Ali'ye toplantıya geç kalacağımı mesaj at")
  Future<SMSResult> sendSmsFromCommand(String commandText) async {
    final startedAt = DateTime.now();
    final stopwatch = Stopwatch()..start();

    // 1. Check & Request SMS Permission via PermissionEngine
    var permissionStatus = await permissionEngine.checkPermission(JarvisPermission.sms);
    if (permissionStatus != JarvisPermissionStatus.granted) {
      permissionStatus = await permissionEngine.requestPermission(JarvisPermission.sms);
    }
    if (permissionStatus != JarvisPermissionStatus.granted) {
      stopwatch.stop();
      final result = SMSResult.failure(
        status: SMSStatus.permissionDenied,
        errorMessage: 'SMS izni verilmeli.',
        startedAt: startedAt,
        executionTime: stopwatch.elapsed,
        responseMessage: 'SMS gönderebilmek için SMS izni gereklidir.',
      );
      await repository.logSmsResult(result);
      return result;
    }

    // 2. Parse payload into contactTarget & messageBody
    final payload = SMSParser.parse(commandText);

    if (payload.contactTarget.isEmpty) {
      stopwatch.stop();
      final result = SMSResult.failure(
        status: SMSStatus.contactNotFound,
        errorMessage: 'Mesaj gönderilecek alıcı anlaşılamadı.',
        startedAt: startedAt,
        executionTime: stopwatch.elapsed,
        responseMessage: 'Mesajı kime göndermek istediğinizi anlayamadım.',
      );
      await repository.logSmsResult(result);
      return result;
    }

    // 3. Search contact via ContactEngineService
    final searchResult = await contactEngineService.searchContact(payload.contactTarget);

    // 4. Process candidate in SMSHandler
    final result = await smsHandler.processSmsCandidate(
      payload: payload,
      searchResult: searchResult,
      startedAt: startedAt,
    );

    // 5. Log attempt
    await repository.logSmsResult(result);
    return result;
  }

  /// Direct SMS to specified phone number and message body
  Future<SMSResult> sendSmsToNumber(
    String phoneNumber,
    String messageBody, {
    String? contactName,
  }) async {
    final startedAt = DateTime.now();
    final stopwatch = Stopwatch()..start();

    // Check SMS Permission
    final permissionStatus = await permissionEngine.checkPermission(JarvisPermission.sms);
    if (permissionStatus != JarvisPermissionStatus.granted) {
      stopwatch.stop();
      final result = SMSResult.failure(
        status: SMSStatus.permissionDenied,
        errorMessage: 'SMS izni verilmeli.',
        startedAt: startedAt,
        executionTime: stopwatch.elapsed,
        phoneNumber: phoneNumber,
        contactName: contactName,
        messageBody: messageBody,
        responseMessage: 'SMS gönderebilmek için SMS izni verilmeli.',
      );
      await repository.logSmsResult(result);
      return result;
    }

    if (messageBody.trim().isEmpty) {
      stopwatch.stop();
      final result = SMSResult.failure(
        status: SMSStatus.emptyMessage,
        errorMessage: 'Mesaj içeriği boş.',
        startedAt: startedAt,
        executionTime: stopwatch.elapsed,
        contactName: contactName ?? phoneNumber,
        phoneNumber: phoneNumber,
        messageBody: '',
        responseMessage: 'Mesaj içeriği boş.',
      );
      await repository.logSmsResult(result);
      return result;
    }

    final launched = await smsService.launchSmsApp(phoneNumber, messageBody);
    stopwatch.stop();

    final result = launched
        ? SMSResult.successful(
            contactName: contactName ?? phoneNumber,
            phoneNumber: phoneNumber,
            messageBody: messageBody,
            startedAt: startedAt,
            executionTime: stopwatch.elapsed,
          )
        : SMSResult.failure(
            status: SMSStatus.failed,
            errorMessage: 'SMS uygulaması başlatılamadı.',
            startedAt: startedAt,
            executionTime: stopwatch.elapsed,
            contactName: contactName,
            phoneNumber: phoneNumber,
            messageBody: messageBody,
          );

    await repository.logSmsResult(result);
    return result;
  }

  Future<List<SMSResult>> getSmsHistory() async {
    return await repository.getSmsHistory();
  }

  Future<SMSResult?> getLastSmsResult() async {
    return await repository.getLastSmsResult();
  }

  Future<void> dispose() async {}
}
