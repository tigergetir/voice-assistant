import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/bus/event_bus.dart';
import 'package:jarvis/core/events/jarvis_event_type.dart';
import 'package:jarvis/features/voice_experience/services/accessibility/accessibility_service.dart';

void main() {
  late AccessibilityService accessibilityService;
  late EventBus eventBus;

  setUp(() {
    eventBus = EventBus();
    accessibilityService = AccessibilityService(eventBus: eventBus);
  });

  tearDown(() {
    eventBus.dispose();
  });

  test('AccessibilityService defaults to enabled with permission', () {
    expect(accessibilityService.isAccessibilityEnabled, isTrue);
    expect(accessibilityService.hasAccessibilityPermission, isTrue);
  });

  test('setAccessibilityEnabled updates state and publishes event', () async {
    bool eventReceived = false;
    eventBus.onType(JarvisEventType.accessibilityDisabled).listen((_) {
      eventReceived = true;
    });

    accessibilityService.setAccessibilityEnabled(false);
    expect(accessibilityService.isAccessibilityEnabled, isFalse);

    // Wait a tick for broadcast stream
    await Future.delayed(Duration.zero);
    expect(eventReceived, isTrue);
  });

  test('getAccessibilityGuidance returns warning when permission missing', () {
    accessibilityService.setPermissionStatus(false);
    expect(
      accessibilityService.getAccessibilityGuidance(),
      contains('Erişilebilirlik izni gerekli'),
    );
  });

  test('reportStatus contains complete metadata map', () {
    final status = accessibilityService.reportStatus();
    expect(status['isEnabled'], isTrue);
    expect(status['hasPermission'], isTrue);
    expect(status['statusMessage'], isNotNull);
  });
}
