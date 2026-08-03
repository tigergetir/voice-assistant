import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/bus/event_bus.dart';
import 'package:jarvis/core/events/jarvis_event_type.dart';
import 'package:jarvis/core/kernel/application_kernel.dart';
import 'package:jarvis/features/permission/handlers/base_permission_handler.dart';
import 'package:jarvis/features/permission/models/jarvis_permission.dart';
import 'package:jarvis/features/permission/models/jarvis_permission_status.dart';
import 'package:jarvis/features/permission/repository/permission_repository.dart';
import 'package:jarvis/features/permission/services/permission_engine.dart';
import 'package:jarvis/features/permission/services/permission_request_queue.dart';

class MockPermissionHandler extends BasePermissionHandler {
  final JarvisPermission _permission;
  JarvisPermissionStatus mockStatus;

  MockPermissionHandler(this._permission, [this.mockStatus = JarvisPermissionStatus.granted]);

  @override
  JarvisPermission get permission => _permission;

  @override
  Future<JarvisPermissionStatus> checkStatus() async => mockStatus;

  @override
  Future<JarvisPermissionStatus> requestPermission() async => mockStatus;
}

void main() {
  late EventBus eventBus;
  late PermissionRepository repository;
  late PermissionEngine engine;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    ApplicationKernel.resetForTesting();
    eventBus = ApplicationKernel().eventBus;
    repository = PermissionRepository();
    engine = PermissionEngine(repository: repository, eventBus: eventBus);
    await engine.initialize();
  });

  tearDown(() async {
    await engine.dispose();
  });

  group('Permission Engine Unit Tests', () {
    test('PermissionEngine initializes and checks default permissions', () {
      expect(engine.state.code, 'READY');
      expect(repository.allPermissions.length, JarvisPermission.values.length);
    });

    test('PermissionRequestQueue processes list of permissions sequentially', () async {
      final queue = PermissionRequestQueue((perm) async => JarvisPermissionStatus.granted);
      final results = await queue.processQueue([
        JarvisPermission.microphone,
        JarvisPermission.camera,
      ]);

      expect(results.length, 2);
      expect(results[JarvisPermission.microphone], JarvisPermissionStatus.granted);
      expect(results[JarvisPermission.camera], JarvisPermissionStatus.granted);
    });

    test('Requesting permission publishes EventBus event', () async {
      final expectation = expectLater(
        eventBus.onType(JarvisEventType.permissionRequested),
        emits(predicate<dynamic>((evt) => evt.payload['permission'] == 'MICROPHONE')),
      );

      await engine.requestPermission(JarvisPermission.microphone);
      await expectation;
    });

    test('PermissionEngine registers as 7th engine in ApplicationKernel', () async {
      ApplicationKernel().registerEngine(engine);
      await ApplicationKernel().boot();

      expect(ApplicationKernel().registry.registeredEngines.contains(engine), true);
      await ApplicationKernel().shutdown();
    });
  });
}
