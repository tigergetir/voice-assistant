import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/action/services/action_engine_service.dart';
import 'package:jarvis/features/action/services/app_launcher_service.dart';
import 'package:jarvis/features/command/services/command_engine_service.dart';

class MockAppLauncherService extends AppLauncherService {
  @override
  Future<void> onInit() async {}

  @override
  Future<bool> launchApp(String appName, {String? query}) async => true;

  @override
  Future<bool> launchCamera() async => true;

  @override
  Future<bool> launchSettings() async => true;

  @override
  Future<bool> launchBrowser(String? url) async => true;

  @override
  Future<bool> launchCalculator() async => true;

  @override
  Future<bool> launchDialer(String? contact) async => true;
}

void main() {
  late CommandEngineService commandEngine;
  late ActionEngineService actionEngine;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    commandEngine = CommandEngineService();
    await commandEngine.init();

    final mockLauncher = MockAppLauncherService();
    actionEngine = ActionEngineService(mockLauncher);
    await actionEngine.init();
  });

  group('Action Engine v1 Unit Tests', () {
    test('Dispatches "Chrome aç" to OpenBrowserHandler or OpenAppHandler', () async {
      final commandResult = commandEngine.analyzeCommand('Chrome aç');
      final actionResult = await actionEngine.executeAction(commandResult);

      expect(actionResult.success, true);
      expect(actionResult.handlerName, anyOf(equals('OpenBrowserHandler'), equals('OpenAppHandler')));
    });

    test('Dispatches "Kamerayı aç" to OpenCameraHandler', () async {
      final commandResult = commandEngine.analyzeCommand('Kamerayı aç');
      final actionResult = await actionEngine.executeAction(commandResult);

      expect(actionResult.success, true);
      expect(actionResult.handlerName, equals('OpenCameraHandler'));
    });

    test('Dispatches "Ahmet\'i ara" to OpenDialerHandler', () async {
      final commandResult = commandEngine.analyzeCommand('Ahmeti ara');
      final actionResult = await actionEngine.executeAction(commandResult);

      expect(actionResult.success, true);
      expect(actionResult.handlerName, equals('OpenDialerHandler'));
    });

    test('Dispatches "Ayarları aç" to OpenSettingsHandler', () async {
      final commandResult = commandEngine.analyzeCommand('Ayarları aç');
      final actionResult = await actionEngine.executeAction(commandResult);

      expect(actionResult.success, true);
      expect(actionResult.handlerName, equals('OpenSettingsHandler'));
    });

    test('Dispatches "Hesap makinesini aç" to OpenCalculatorHandler', () async {
      final commandResult = commandEngine.analyzeCommand('Hesap makinesini aç');
      final actionResult = await actionEngine.executeAction(commandResult);

      expect(actionResult.success, true);
      expect(actionResult.handlerName, equals('OpenCalculatorHandler'));
    });

    test('Dispatches unknown intent to UnknownHandler', () async {
      final commandResult = commandEngine.analyzeCommand('xyz 123');
      final actionResult = await actionEngine.executeAction(commandResult);

      expect(actionResult.handlerName, equals('UnknownHandler'));
    });
  });
}
