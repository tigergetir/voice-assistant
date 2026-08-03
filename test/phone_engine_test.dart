import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/contact/data/repository/contact_repository_impl.dart';
import 'package:jarvis/features/contact/domain/entities/contact.dart';
import 'package:jarvis/features/contact/domain/services/contact_engine_service.dart';
import 'package:jarvis/features/permission/handlers/base_permission_handler.dart';
import 'package:jarvis/features/permission/models/jarvis_permission.dart';
import 'package:jarvis/features/permission/models/jarvis_permission_status.dart';
import 'package:jarvis/features/permission/repository/permission_repository.dart';
import 'package:jarvis/features/permission/services/permission_engine.dart';
import 'package:jarvis/features/phone/data/repository/phone_repository_impl.dart';
import 'package:jarvis/features/phone/domain/entities/call_status.dart';
import 'package:jarvis/features/phone/domain/services/phone_engine_service.dart';
import 'package:jarvis/features/phone/domain/services/phone_service.dart';

class TestPhoneService extends PhoneService {
  bool mockSuccess;
  String? lastLaunchedNumber;

  TestPhoneService({this.mockSuccess = true});

  @override
  Future<bool> launchPhoneDialer(String rawNumber) async {
    if (!isValidPhoneNumber(rawNumber)) return false;
    lastLaunchedNumber = rawNumber;
    return mockSuccess;
  }
}

class TestPhonePermissionHandler extends BasePermissionHandler {
  JarvisPermissionStatus mockStatus;

  TestPhonePermissionHandler([this.mockStatus = JarvisPermissionStatus.granted]);

  @override
  JarvisPermission get permission => JarvisPermission.phone;

  @override
  Future<JarvisPermissionStatus> checkStatus() async {
    return mockStatus;
  }

  @override
  Future<JarvisPermissionStatus> requestPermission() async => mockStatus;
}

void main() {
  late ContactRepositoryImpl contactRepository;
  late ContactEngineService contactEngineService;
  late PermissionRepository permissionRepository;
  late PermissionEngine permissionEngine;
  late PhoneRepositoryImpl phoneRepository;
  late TestPhoneService testPhoneService;
  late PhoneEngineService phoneEngineService;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();

    contactRepository = ContactRepositoryImpl();
    contactEngineService = ContactEngineService(repository: contactRepository);
    await contactEngineService.init();

    permissionRepository = PermissionRepository();
    permissionEngine = PermissionEngine(repository: permissionRepository);
    permissionEngine.registerHandler(TestPhonePermissionHandler(JarvisPermissionStatus.granted));
    permissionRepository.updateStatus(JarvisPermission.phone, JarvisPermissionStatus.granted);
    await permissionEngine.initialize();

    phoneRepository = PhoneRepositoryImpl();
    testPhoneService = TestPhoneService(mockSuccess: true);

    phoneEngineService = PhoneEngineService(
      contactEngineService: contactEngineService,
      permissionEngine: permissionEngine,
      repository: phoneRepository,
      phoneService: testPhoneService,
    );
    await phoneEngineService.init();
  });

  group('Sprint 14 - Phone Engine v1 Unit Tests', () {
    test('1. "Ali\'yi ara" calls Ali Yılmaz successfully', () async {
      final result = await phoneEngineService.makeCallFromCommand("Ali'yi ara");

      expect(result.success, isTrue);
      expect(result.status, equals(CallStatus.success));
      expect(result.contactName, equals('Ali Yılmaz'));
      expect(result.phoneNumber, equals('+905551112233'));
      expect(testPhoneService.lastLaunchedNumber, equals('+905551112233'));
    });

    test('2. "Annemi ara" calls Anne successfully', () async {
      final result = await phoneEngineService.makeCallFromCommand("Annemi ara");

      expect(result.success, isTrue);
      expect(result.status, equals(CallStatus.success));
      expect(result.contactName, equals('Anne'));
      expect(result.phoneNumber, equals('+905552223344'));
    });

    test('3. "Babamı ara" calls Baba successfully', () async {
      final result = await phoneEngineService.makeCallFromCommand("Babamı ara");

      expect(result.success, isTrue);
      expect(result.status, equals(CallStatus.success));
      expect(result.contactName, equals('Baba'));
      expect(result.phoneNumber, equals('+905553334455'));
    });

    test('4. "Ayşe\'yi ara" calls Ayşe Kaya successfully', () async {
      final result = await phoneEngineService.makeCallFromCommand("Ayşe'yi ara");

      expect(result.success, isTrue);
      expect(result.status, equals(CallStatus.success));
      expect(result.contactName, equals('Ayşe Kaya'));
      expect(result.phoneNumber, equals('+905556667788'));
    });

    test('5. "Mehmet\'i ara" calls Mehmet Demir successfully', () async {
      final result = await phoneEngineService.makeCallFromCommand("Mehmet'i ara");

      expect(result.success, isTrue);
      expect(result.status, equals(CallStatus.success));
      expect(result.contactName, equals('Mehmet Demir'));
      expect(result.phoneNumber, equals('+905555556677'));
    });

    test('6. Contact with no phone number returns invalidNumber error', () async {
      await contactRepository.addOrUpdateContact(const Contact(
        id: 'no_num',
        displayName: 'Caner Şahin',
        firstName: 'Caner',
        lastName: 'Şahin',
        phoneNumbers: [],
      ));

      final result = await phoneEngineService.makeCallFromCommand("Caner'i ara");

      expect(result.success, isFalse);
      expect(result.status, equals(CallStatus.invalidNumber));
      expect(result.responseMessage, contains('telefon numarası kayıtlı değil'));
    });

    test('7. Multiple contacts matching produces multipleContactsFound response', () async {
      // Add another contact named Ali
      await contactRepository.addOrUpdateContact(const Contact(
        id: 'c_ali_2',
        displayName: 'Ali Can',
        firstName: 'Ali',
        lastName: 'Can',
        phoneNumbers: ['+905559998877'],
      ));

      final result = await phoneEngineService.makeCallFromCommand("Ali'yi ara");

      expect(result.success, isFalse);
      expect(result.status, equals(CallStatus.multipleContactsFound));
      expect(result.responseMessage, contains('Ali isimli 2 kişi bulundu. Kimi aramak istediğinizi belirtin.'));
    });

    test('8. Unrecognized contact returns contactNotFound error', () async {
      final result = await phoneEngineService.makeCallFromCommand("Selim'i ara");

      expect(result.success, isFalse);
      expect(result.status, equals(CallStatus.contactNotFound));
      expect(result.responseMessage, contains('Selim'));
    });

    test('9. Permission denied simulation via PermissionEngine', () async {
      permissionEngine.registerHandler(TestPhonePermissionHandler(JarvisPermissionStatus.denied));
      permissionRepository.updateStatus(JarvisPermission.phone, JarvisPermissionStatus.denied);

      final result = await phoneEngineService.makeCallFromCommand("Ali'yi ara");

      expect(result.success, isFalse);
      expect(result.status, equals(CallStatus.permissionDenied));
      expect(result.responseMessage, contains('telefon izni gereklidir'));
    });

    test('10. History logging classifies calls as successful and failed', () async {
      await phoneEngineService.makeCallFromCommand("Ali'yi ara");
      await phoneEngineService.makeCallFromCommand("Selim'i ara");

      final history = await phoneEngineService.getCallHistory();
      expect(history.length, equals(2));
      expect(history[0].status, equals(CallStatus.contactNotFound)); // Latest
      expect(history[1].status, equals(CallStatus.success));
    });
  });
}
