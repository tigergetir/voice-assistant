import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/action/domain/handlers/base_action_handler.dart';
import 'package:jarvis/features/action/entities/action_result_entity.dart';
import 'package:jarvis/features/action/services/action_engine_service.dart';
import 'package:jarvis/features/action/services/app_launcher_service.dart';
import 'package:jarvis/features/automation/data/repository/automation_repository_impl.dart';
import 'package:jarvis/features/automation/domain/entities/automation_action_type.dart';
import 'package:jarvis/features/automation/domain/entities/automation_entity.dart';
import 'package:jarvis/features/automation/domain/entities/automation_query_payload.dart';
import 'package:jarvis/features/automation/domain/entities/automation_step_entity.dart';
import 'package:jarvis/features/automation/domain/executor/automation_executor.dart';
import 'package:jarvis/features/automation/domain/parser/automation_parser.dart';
import 'package:jarvis/features/automation/domain/services/automation_engine_service.dart';
import 'package:jarvis/features/command/entities/command_analysis_result.dart';
import 'package:jarvis/features/command/entities/command_intent.dart';

class MockActionHandler implements BaseActionHandler {
  final bool shouldSucceed;
  final List<String> executedCommands = [];

  MockActionHandler({this.shouldSucceed = true});

  @override
  String get name => 'MockActionHandler';

  @override
  bool canHandle(CommandIntent intent, Map<String, dynamic> parameters) => true;

  @override
  Future<bool> validate(CommandAnalysisResult commandResult) async => true;

  @override
  Future<ActionResultEntity> execute(CommandAnalysisResult commandResult) async {
    executedCommands.add(commandResult.originalText);
    return ActionResultEntity(
      success: shouldSucceed,
      status: shouldSucceed ? 'SUCCESS' : 'FAILED',
      message: shouldSucceed ? 'MOCK_SUCCESS' : 'MOCK_FAIL',
      executionTime: Duration.zero,
      intentCode: 'MOCK',
      handlerName: name,
    );
  }

  @override
  Future<void> rollback() async {}

  @override
  void dispose() {}
}

class TestActionEngineService extends ActionEngineService {
  final MockActionHandler mockHandler;

  TestActionEngineService(this.mockHandler) : super(AppLauncherService());

  @override
  Future<ActionResultEntity> executeAction(CommandAnalysisResult commandResult) async {
    return await mockHandler.execute(commandResult);
  }
}

void main() {
  late AutomationRepositoryImpl repository;
  late MockActionHandler mockActionHandler;
  late TestActionEngineService testActionEngineService;
  late AutomationExecutor executor;
  late AutomationEngineService service;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    repository = AutomationRepositoryImpl();
    mockActionHandler = MockActionHandler(shouldSucceed: true);
    testActionEngineService = TestActionEngineService(mockActionHandler);
    executor = AutomationExecutor(actionEngineService: testActionEngineService);

    service = AutomationEngineService(
      repository: repository,
      executor: executor,
    );
    await service.init();
  });

  group('Sprint 22 - Automation Engine Unit Tests', () {
    test('1. AutomationParser parses macro trigger commands correctly', () {
      final p1 = AutomationParser.parse("Oyun modunu çalıştır.");
      expect(p1.actionType, equals(AutomationActionTypeIntent.runByName));
      expect(p1.macroName, equals('Oyun Modu'));

      final p2 = AutomationParser.parse("Ev modunu başlat.");
      expect(p2.actionType, equals(AutomationActionTypeIntent.runByName));
      expect(p2.macroName, equals('Ev Modu'));

      final p3 = AutomationParser.parse("Toplantı modunu aç.");
      expect(p3.actionType, equals(AutomationActionTypeIntent.runByName));
      expect(p3.macroName, equals('Toplantı Modu'));

      final p4 = AutomationParser.parse("Uyku modunu etkinleştir.");
      expect(p4.actionType, equals(AutomationActionTypeIntent.runByName));
      expect(p4.macroName, equals('Uyku Modu'));

      final p5 = AutomationParser.parse("Sürüş modunu başlat.");
      expect(p5.actionType, equals(AutomationActionTypeIntent.runByName));
      expect(p5.macroName, equals('Sürüş Modu'));

      final p6 = AutomationParser.parse("Otomasyonları listele.");
      expect(p6.actionType, equals(AutomationActionTypeIntent.listAll));
    });

    test('2. Single-step automation execution', () async {
      final singleStepMacro = AutomationEntity(
        id: 'macro_test_single',
        name: 'Tek Adımlı Mod',
        description: 'Test makrosu',
        steps: const [
          AutomationStepEntity(
            order: 1,
            action: AutomationActionType.speak,
            parameters: {'message': 'Merhaba'},
          ),
        ],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final result = await service.runAutomation(singleStepMacro, Stopwatch()..start());

      expect(result.success, isTrue);
      expect(result.executedSteps, equals(1));
      expect(result.failedSteps, equals(0));
    });

    test('3. Multi-step sequential macro execution ("Oyun Modu")', () async {
      final result = await service.processAutomationCommand("Oyun modunu çalıştır.");

      expect(result.success, isTrue);
      expect(result.executedSteps, equals(3));
      expect(result.logs.first, contains('Oyun Modu'));
      expect(mockActionHandler.executedCommands.length, equals(3));
    });

    test('4. Multi-step sequential macro execution ("Ev Modu")', () async {
      final result = await service.processAutomationCommand("Ev modunu başlat.");

      expect(result.success, isTrue);
      expect(result.executedSteps, equals(3));
      expect(result.logs.first, contains('Ev Modu'));
    });

    test('5. Error handling with continueOnError = true', () async {
      final failingHandler = MockActionHandler(shouldSucceed: false);
      final failingActionService = TestActionEngineService(failingHandler);
      final failingExecutor = AutomationExecutor(actionEngineService: failingActionService);

      final failingService = AutomationEngineService(
        repository: repository,
        executor: failingExecutor,
      );

      final macro = AutomationEntity(
        id: 'macro_test_continue',
        name: 'Hata Toleranslı Mod',
        description: 'Test',
        steps: const [
          AutomationStepEntity(
            order: 1,
            action: AutomationActionType.flashlight,
            parameters: {'command': 'Feneri aç'},
            continueOnError: true,
          ),
          AutomationStepEntity(
            order: 2,
            action: AutomationActionType.mediaVolume,
            parameters: {'command': 'Sesi yüzde 50 yap'},
            continueOnError: true,
          ),
        ],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final result = await failingService.runAutomation(macro, Stopwatch()..start());

      expect(result.executedSteps, equals(0));
      expect(result.failedSteps, equals(2));
      expect(failingHandler.executedCommands.length, equals(2));
    });

    test('6. Error handling with continueOnError = false (Chain Abort)', () async {
      final failingHandler = MockActionHandler(shouldSucceed: false);
      final failingActionService = TestActionEngineService(failingHandler);
      final failingExecutor = AutomationExecutor(actionEngineService: failingActionService);

      final failingService = AutomationEngineService(
        repository: repository,
        executor: failingExecutor,
      );

      final macro = AutomationEntity(
        id: 'macro_test_abort',
        name: 'Durdurmalı Mod',
        description: 'Test',
        steps: const [
          AutomationStepEntity(
            order: 1,
            action: AutomationActionType.flashlight,
            parameters: {'command': 'Feneri aç'},
            continueOnError: false,
          ),
          AutomationStepEntity(
            order: 2,
            action: AutomationActionType.mediaVolume,
            parameters: {'command': 'Sesi yüzde 50 yap'},
            continueOnError: true,
          ),
        ],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final result = await failingService.runAutomation(macro, Stopwatch()..start());

      expect(result.success, isFalse);
      expect(result.status, equals('ABORTED_ON_ERROR'));
      expect(failingHandler.executedCommands.length, equals(1));
    });

    test('7. Empty macro execution handling', () async {
      final emptyMacro = AutomationEntity(
        id: 'macro_empty',
        name: 'Boş Makro',
        description: 'Test',
        steps: const [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final result = await service.runAutomation(emptyMacro, Stopwatch()..start());

      expect(result.success, isTrue);
      expect(result.executedSteps, equals(0));
      expect(result.logs, contains('Çalıştırılacak adım bulunamadı.'));
    });

    test('8. Custom automation creation, listing, and deletion', () async {
      final now = DateTime.now();
      final custom = AutomationEntity(
        id: 'macro_custom_1',
        name: 'Özel Sinema Modu',
        description: 'Sinema izleme ayarları',
        steps: const [
          AutomationStepEntity(
            order: 1,
            action: AutomationActionType.mediaVolume,
            parameters: {'command': 'Sesi yüzde 90 yap'},
          ),
        ],
        createdAt: now,
        updatedAt: now,
      );

      await repository.saveAutomation(custom);

      final listBefore = await repository.getAllAutomations();
      expect(listBefore.any((a) => a.id == 'macro_custom_1'), isTrue);

      await repository.deleteAutomation('macro_custom_1');

      final listAfter = await repository.getAllAutomations();
      expect(listAfter.any((a) => a.id == 'macro_custom_1'), isFalse);
    });
  });
}
