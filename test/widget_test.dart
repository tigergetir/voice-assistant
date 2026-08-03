import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/kernel/application_kernel.dart';
import 'package:jarvis/core/theme/theme_notifier.dart';
import 'package:jarvis/core/utils/helpers/storage_helper.dart';
import 'package:jarvis/features/background/presentation/controllers/background_service_controller.dart';
import 'package:jarvis/features/background/services/jarvis_background_service.dart';
import 'package:jarvis/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockJarvisBackgroundService extends JarvisBackgroundService {
  MockJarvisBackgroundService() : super(ApplicationKernel().eventBus);

  @override
  Future<void> onInit() async {}

  @override
  Future<bool> startService() async => true;

  @override
  Future<bool> stopService() async => true;

  @override
  Future<bool> isServiceRunning() async => false;
}

void main() {
  testWidgets('JarvisApp Sprint 4 Voice Engine smoke test', (WidgetTester tester) async {
    ApplicationKernel.resetForTesting();
    SharedPreferences.setMockInitialValues({});
    final sharedPreferences = await SharedPreferences.getInstance();
    final storageHelper = StorageHelper(sharedPreferences);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storageHelperProvider.overrideWithValue(storageHelper),
          jarvisBackgroundServiceProvider.overrideWithValue(MockJarvisBackgroundService()),
        ],
        child: const JarvisApp(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 500));

    // Verify Ultra-Minimalist Home Screen renders
    expect(find.text('JARVIS'), findsOneWidget);
  });
}
