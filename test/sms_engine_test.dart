import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/contact/data/repository/contact_repository_impl.dart';
import 'package:jarvis/features/contact/domain/entities/contact.dart';
import 'package:jarvis/features/contact/domain/services/contact_engine_service.dart';
import 'package:jarvis/features/permission/handlers/base_permission_handler.dart';
import 'package:jarvis/features/permission/models/jarvis_permission.dart';
import 'package:jarvis/features/permission/models/jarvis_permission_status.dart';
import 'package:jarvis/features/permission/repository/permission_repository.dart';
import 'package:jarvis/features/permission/services/permission_engine.dart';
import 'package:jarvis/features/sms/data/repository/sms_repository_impl.dart';
import 'package:jarvis/features/sms/domain/entities/sms_status.dart';
import 'package:jarvis/features/sms/domain/parser/sms_parser.dart';
import 'package:jarvis/features/sms/domain/services/sms_engine_service.dart';
import 'package:jarvis/features/sms/domain/services/sms_service.dart';

class TestSMSService extends SMSService {
  bool mockSuccess;
  String? lastLaunchedNumber;
  String? lastLaunchedMessage;

  TestSMSService({this.mockSuccess = true});

  @override
  Future<bool> launchSmsApp(String rawNumber, String messageBody) async {
    if (!isValidPhoneNumber(rawNumber)) return false;
    lastLaunchedNumber = rawNumber;
    lastLaunchedMessage = messageBody;
    return mockSuccess;
  }
}

class TestSmsPermissionHandler extends BasePermissionHandler {
  JarvisPermissionStatus mockStatus;

  TestSmsPermissionHandler([this.mockStatus = JarvisPermissionStatus.granted]);

  @override
  JarvisPermission get permission => JarvisPermission.sms;

  @override
  Future<JarvisPermissionStatus> checkStatus() async => mockStatus;

  @override
  Future<JarvisPermissionStatus> requestPermission() async => mockStatus;
}

void main() {
  late ContactRepositoryImpl contactRepository;
  late ContactEngineService contactEngineService;
  late PermissionRepository permissionRepository;
  late PermissionEngine permissionEngine;
  late SMSRepositoryImpl smsRepository;
  late TestSMSService testSmsService;
  late SMSEngineService smsEngineService;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();

    contactRepository = ContactRepositoryImpl();
    contactEngineService = ContactEngineService(repository: contactRepository);
    await contactEngineService.init();

    permissionRepository = PermissionRepository();
    permissionEngine = PermissionEngine(repository: permissionRepository);
    permissionEngine.registerHandler(TestSmsPermissionHandler(JarvisPermissionStatus.granted));
    permissionRepository.updateStatus(JarvisPermission.sms, JarvisPermissionStatus.granted);
    await permissionEngine.initialize();

    smsRepository = SMSRepositoryImpl();
    testSmsService = TestSMSService(mockSuccess: true);

    smsEngineService = SMSEngineService(
      contactEngineService: contactEngineService,
      permissionEngine: permissionEngine,
      repository: smsRepository,
      smsService: testSmsService,
    );
    await smsEngineService.init();
  });

  group('Sprint 15 - SMS Engine Unit Tests', () {
    test('1. SMSParser extracts recipient target and message body accurately', () {
      final p1 = SMSParser.parse("Ali'ye toplantıya geç kalacağımı mesaj at");
      expect(p1.contactTarget, equals('Ali'));
      expect(p1.messageBody, equals('toplantıya geç kalacağımı'));

      final p2 = SMSParser.parse("Anneme mesaj at");
      expect(p2.contactTarget, equals('Anne'));
      expect(p2.messageBody, isEmpty);

      final p3 = SMSParser.parse("Babama mesaj gönder");
      expect(p3.contactTarget, equals('Baba'));
      expect(p3.messageBody, isEmpty);

      final p4 = SMSParser.parse("Mehmet'e yarım saat sonra geleceğimi mesaj at");
      expect(p4.contactTarget, equals('Mehmet'));
      expect(p4.messageBody, equals('yarım saat sonra geleceğimi'));

      final p5 = SMSParser.parse("Ayşe'ye toplantının iptal olduğunu mesaj at");
      expect(p5.contactTarget, equals('Ayşe'));
      expect(p5.messageBody, equals('toplantının iptal olduğunu'));
    });

    test('2. Normal SMS sending to Ali Yılmaz', () async {
      final result = await smsEngineService.sendSmsFromCommand("Ali'ye toplantıya geç kalacağımı mesaj at");

      expect(result.success, isTrue);
      expect(result.status, equals(SMSStatus.success));
      expect(result.contactName, equals('Ali Yılmaz'));
      expect(result.phoneNumber, equals('+905551112233'));
      expect(result.messageBody, equals('toplantıya geç kalacağımı'));
      expect(testSmsService.lastLaunchedNumber, equals('+905551112233'));
      expect(testSmsService.lastLaunchedMessage, equals('toplantıya geç kalacağımı'));
    });

    test('3. Empty message validation returns emptyMessage status', () async {
      final result = await smsEngineService.sendSmsFromCommand("Anneme mesaj at");

      expect(result.success, isFalse);
      expect(result.status, equals(SMSStatus.emptyMessage));
      expect(result.responseMessage, contains('Mesaj içeriği boş'));
    });

    test('4. Unrecognized contact returns contactNotFound status', () async {
      final result = await smsEngineService.sendSmsFromCommand("Selim'e yarım saat sonra oradayım mesaj at");

      expect(result.success, isFalse);
      expect(result.status, equals(SMSStatus.contactNotFound));
      expect(result.responseMessage, contains('Selim'));
    });

    test('5. Multiple contacts matching produces multipleContactsFound status', () async {
      // Add a second contact named Ali
      await contactRepository.addOrUpdateContact(const Contact(
        id: 'c_ali_2',
        displayName: 'Ali Can',
        firstName: 'Ali',
        lastName: 'Can',
        phoneNumbers: ['+905559998877'],
      ));

      final result = await smsEngineService.sendSmsFromCommand("Ali'ye geliyorum mesaj at");

      expect(result.success, isFalse);
      expect(result.status, equals(SMSStatus.multipleContactsFound));
      expect(result.responseMessage, contains('Ali isimli 2 kişi bulundu'));
    });

    test('6. SMS permission denied simulation', () async {
      permissionEngine.registerHandler(TestSmsPermissionHandler(JarvisPermissionStatus.denied));
      permissionRepository.updateStatus(JarvisPermission.sms, JarvisPermissionStatus.denied);

      final result = await smsEngineService.sendSmsFromCommand("Ali'ye geliyorum mesaj at");

      expect(result.success, isFalse);
      expect(result.status, equals(SMSStatus.permissionDenied));
      expect(result.responseMessage, contains('SMS izni gereklidir'));
    });

    test('7. History logging tracks successful and failed SMS attempts', () async {
      await smsEngineService.sendSmsFromCommand("Ali'ye geliyorum mesaj at");
      await smsEngineService.sendSmsFromCommand("Anneme mesaj at"); // Empty message

      final history = await smsEngineService.getSmsHistory();
      expect(history.length, equals(2));
      expect(history[0].status, equals(SMSStatus.emptyMessage)); // Latest
      expect(history[1].status, equals(SMSStatus.success));
    });
  });
}
