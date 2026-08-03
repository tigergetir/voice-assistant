import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/bus/event_bus.dart';
import 'package:jarvis/core/events/jarvis_event.dart';
import 'package:jarvis/core/events/jarvis_event_type.dart';
import 'package:jarvis/core/kernel/application_kernel.dart';
import 'package:jarvis/features/developer/data/models/developer_log_entry.dart';
import 'package:jarvis/features/developer/data/repository/developer_log_repository.dart';
import 'package:jarvis/features/developer/domain/services/developer_engine_service.dart';
import 'package:jarvis/features/developer/domain/services/logger/event_logger.dart';

void main() {
  group('Sprint 30 - Developer & Diagnostics Platform Unit Tests', () {
    late EventBus eventBus;
    late ApplicationKernel kernel;
    late DeveloperLogRepository repo;
    late EventLogger logger;
    late DeveloperEngineService service;

    setUp(() {
      ApplicationKernel.resetForTesting();
      eventBus = EventBus();
      kernel = ApplicationKernel();
      repo = DeveloperLogRepository(maxCapacity: 5);
      logger = EventLogger(repo, eventBus);
      service = DeveloperEngineService(eventBus, kernel, logger);
    });

    tearDown(() {
      logger.dispose();
      eventBus.dispose();
    });

    test('1. EventLogger captures EventBus events automatically', () async {
      eventBus.publish(JarvisEvent(
        eventType: JarvisEventType.commandDetected,
        sourceEngine: 'TEST_ENGINE',
        payload: {'command': 'müzik aç'},
      ));

      await Future.delayed(const Duration(milliseconds: 50));

      final logs = logger.getLogs();
      expect(logs.length, equals(1));
      expect(logs.first.module, equals('TEST_ENGINE'));
      expect(logs.first.level, equals(LogLevel.info));
      expect(logs.first.isSuccess, isTrue);
    });

    test('2. EventLogger assigns correct LogLevel for error and warning events', () async {
      eventBus.publish(JarvisEvent(
        eventType: JarvisEventType.errorOccurred,
        sourceEngine: 'ERROR_ENGINE',
      ));

      eventBus.publish(JarvisEvent(
        eventType: JarvisEventType.permissionDenied,
        sourceEngine: 'PERM_ENGINE',
      ));

      await Future.delayed(const Duration(milliseconds: 50));

      final logs = logger.getLogs();
      expect(logs.length, equals(2));
      expect(logs[0].level, equals(LogLevel.error));
      expect(logs[0].isSuccess, isFalse);
      expect(logs[1].level, equals(LogLevel.warning));
    });

    test('3. DeveloperLogRepository respects maximum circular buffer capacity', () {
      for (int i = 0; i < 10; i++) {
        repo.addLog(DeveloperLogEntry(
          id: 'id_$i',
          timestamp: DateTime.now(),
          module: 'MOD_$i',
          level: LogLevel.info,
          message: 'Message $i',
        ));
      }

      final logs = repo.getAllLogs();
      expect(logs.length, equals(5));
      expect(logs.first.id, equals('id_5'));
      expect(logs.last.id, equals('id_9'));
    });

    test('4. Repository filtering filters correctly by level and search query', () {
      repo.addLog(DeveloperLogEntry(
        id: '1',
        timestamp: DateTime.now(),
        module: 'VOICE',
        level: LogLevel.info,
        message: 'Voice recorded',
      ));

      repo.addLog(DeveloperLogEntry(
        id: '2',
        timestamp: DateTime.now(),
        module: 'NLP',
        level: LogLevel.error,
        message: 'Parse error occurred',
      ));

      final infoLogs = repo.getFilteredLogs(level: LogLevel.info);
      expect(infoLogs.length, equals(1));
      expect(infoLogs.first.module, equals('VOICE'));

      final searchLogs = repo.getFilteredLogs(searchQuery: 'parse');
      expect(searchLogs.length, equals(1));
      expect(searchLogs.first.module, equals('NLP'));
    });

    test('5. DeveloperEngineService manual logging publishes developerLogCreated event', () async {
      bool eventFired = false;
      eventBus.stream.listen((event) {
        if (event.eventType == JarvisEventType.developerLogCreated) {
          eventFired = true;
        }
      });

      service.addManualLog('MANUAL_MODULE', LogLevel.warning, 'Manual check warning');
      await Future.delayed(const Duration(milliseconds: 50));

      expect(eventFired, isTrue);
      expect(logger.getLogs().any((l) => l.message == 'Manual check warning'), isTrue);
    });
  });
}
