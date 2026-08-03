import '../../../../features/contact/domain/services/contact_engine_service.dart';
import '../../../../features/permission/models/jarvis_permission.dart';
import '../../../../features/permission/models/jarvis_permission_status.dart';
import '../../../../features/permission/services/permission_engine.dart';
import '../entities/call_result.dart';
import '../entities/call_status.dart';
import '../handlers/call_handler.dart';
import '../repository/phone_repository.dart';
import 'phone_service.dart';

class PhoneEngineService {
  final ContactEngineService contactEngineService;
  final PermissionEngine permissionEngine;
  final PhoneRepository repository;
  final PhoneService phoneService;
  late final CallHandler callHandler;

  PhoneEngineService({
    required this.contactEngineService,
    required this.permissionEngine,
    required this.repository,
    PhoneService? phoneService,
  })  : phoneService = phoneService ?? PhoneService(),
        callHandler = CallHandler(phoneService ?? PhoneService());

  Future<void> init() async {}

  /// Initiate phone call sequence from voice/text command (e.g. "Ali'yi ara", "Annemi ara")
  Future<CallResult> makeCallFromCommand(String commandText) async {
    final startedAt = DateTime.now();
    final stopwatch = Stopwatch()..start();

    // 1. Check & Request Phone & Contacts Permissions
    var permissionStatus = await permissionEngine.checkPermission(JarvisPermission.phone);
    if (permissionStatus != JarvisPermissionStatus.granted) {
      permissionStatus = await permissionEngine.requestPermission(JarvisPermission.phone);
      await permissionEngine.requestPermission(JarvisPermission.contacts);
    }
    if (permissionStatus != JarvisPermissionStatus.granted) {
      stopwatch.stop();
      final result = CallResult.failure(
        status: CallStatus.permissionDenied,
        errorMessage: 'Telefon izni yok. Lütfen ayarlardan izin verin.',
        startedAt: startedAt,
        executionTime: stopwatch.elapsed,
        responseMessage: 'Telefon araması yapabilmek için telefon izni gereklidir.',
      );
      await repository.logCallResult(result);
      return result;
    }

    // 2. Search contact via ContactEngineService (Strict integration)
    final searchResult = await contactEngineService.searchFromCommand(commandText);

    // 3. Process candidate through CallHandler
    final result = await callHandler.processCallCandidate(
      query: commandText,
      searchResult: searchResult,
      startedAt: startedAt,
    );

    // 4. Log call attempt result
    await repository.logCallResult(result);
    return result;
  }

  /// Direct call to specified phone number string
  Future<CallResult> makeCallToNumber(String phoneNumber, {String? contactName}) async {
    final startedAt = DateTime.now();
    final stopwatch = Stopwatch()..start();

    // Check & Request Phone Permission
    var permissionStatus = await permissionEngine.checkPermission(JarvisPermission.phone);
    if (permissionStatus != JarvisPermissionStatus.granted) {
      permissionStatus = await permissionEngine.requestPermission(JarvisPermission.phone);
    }
    if (permissionStatus != JarvisPermissionStatus.granted) {
      stopwatch.stop();
      final result = CallResult.failure(
        status: CallStatus.permissionDenied,
        errorMessage: 'Telefon izni verilmeli.',
        startedAt: startedAt,
        executionTime: stopwatch.elapsed,
        phoneNumber: phoneNumber,
        contactName: contactName,
        responseMessage: 'Telefon araması yapabilmek için telefon izni verilmeli.',
      );
      await repository.logCallResult(result);
      return result;
    }

    final launched = await phoneService.launchPhoneDialer(phoneNumber);
    stopwatch.stop();

    final result = launched
        ? CallResult.successful(
            contactName: contactName ?? phoneNumber,
            phoneNumber: phoneNumber,
            startedAt: startedAt,
            executionTime: stopwatch.elapsed,
          )
        : CallResult.failure(
            status: CallStatus.failed,
            errorMessage: 'Arama başlatılamadı.',
            startedAt: startedAt,
            executionTime: stopwatch.elapsed,
            contactName: contactName,
            phoneNumber: phoneNumber,
          );

    await repository.logCallResult(result);
    return result;
  }

  Future<List<CallResult>> getCallHistory() async {
    return await repository.getCallHistory();
  }

  Future<CallResult?> getLastCallResult() async {
    return await repository.getLastCallResult();
  }

  Future<void> dispose() async {}
}
