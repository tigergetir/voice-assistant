import 'dart:async';
import '../events/jarvis_event.dart';
import '../events/jarvis_event_type.dart';
import '../utils/logger/app_logger.dart';

class EventBus {
  final StreamController<JarvisEvent> _streamController =
      StreamController<JarvisEvent>.broadcast();

  int _eventCount = 0;
  JarvisEvent? _lastEvent;

  int get eventCount => _eventCount;
  JarvisEvent? get lastEvent => _lastEvent;
  Stream<JarvisEvent> get stream => _streamController.stream;

  void publish(JarvisEvent event) {
    if (_streamController.isClosed) return;
    _eventCount++;
    _lastEvent = event;
    AppLogger.info(
      'EventBus Published [#$_eventCount] [${event.eventType.code}] from ${event.sourceEngine} to ${event.targetEngine}',
    );
    _streamController.add(event);
  }

  Stream<JarvisEvent> onType(JarvisEventType type) {
    return stream.where((event) => event.eventType == type);
  }

  void dispose() {
    if (!_streamController.isClosed) {
      _streamController.close();
    }
  }
}
