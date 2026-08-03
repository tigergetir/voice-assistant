import '../../../../core/bus/event_bus.dart';
import '../../../../core/events/jarvis_event.dart';
import '../../../../core/events/jarvis_event_type.dart';

class AccessibilityService {
  final EventBus? _eventBus;
  bool _isAccessibilityEnabled = true;
  bool _hasAccessibilityPermission = true;

  AccessibilityService({EventBus? eventBus}) : _eventBus = eventBus;

  bool get isAccessibilityEnabled => _isAccessibilityEnabled;
  bool get hasAccessibilityPermission => _hasAccessibilityPermission;

  void setAccessibilityEnabled(bool enabled) {
    if (_isAccessibilityEnabled != enabled) {
      _isAccessibilityEnabled = enabled;
      _publishEvent(
        enabled
            ? JarvisEventType.accessibilityEnabled
            : JarvisEventType.accessibilityDisabled,
        'Accessibility state changed to ${enabled ? 'enabled' : 'disabled'}',
      );
    }
  }

  void setPermissionStatus(bool granted) {
    _hasAccessibilityPermission = granted;
  }

  Map<String, dynamic> reportStatus() {
    return {
      'isEnabled': _isAccessibilityEnabled,
      'hasPermission': _hasAccessibilityPermission,
      'statusMessage': getAccessibilityGuidance(),
    };
  }

  String getAccessibilityGuidance() {
    if (!_hasAccessibilityPermission) {
      return 'Erişilebilirlik izni gerekli. Lütfen cihaz ayarlarından JARVIS için erişilebilirlik izinlerini etkinleştirin.';
    }
    if (!_isAccessibilityEnabled) {
      return 'Erişilebilirlik özellikleri devre dışı. Sesli yönlendirmeler kapalı.';
    }
    return 'Erişilebilirlik aktif. JARVIS sesli geri bildirim ve yardım modunda çalışıyor.';
  }

  void _publishEvent(JarvisEventType type, String message) {
    _eventBus?.publish(
      JarvisEvent(
        eventType: type,
        sourceEngine: 'AccessibilityService',
        targetEngine: 'VoiceExperienceEngine',
        payload: {
          'message': message,
          'timestamp': DateTime.now().toIso8601String(),
        },
      ),
    );
  }
}
