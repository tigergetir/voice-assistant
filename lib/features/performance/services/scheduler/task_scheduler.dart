import 'dart:async';
import '../../../../core/bus/event_bus.dart';
import '../../../../core/events/jarvis_event.dart';
import '../../../../core/events/jarvis_event_type.dart';

class ScheduledTask {
  final String id;
  final String description;
  final Future<dynamic> Function() action;
  final bool isHeavy;

  ScheduledTask({
    required this.id,
    required this.description,
    required this.action,
    this.isHeavy = false,
  });
}

class TaskScheduler {
  final EventBus? _eventBus;
  final List<ScheduledTask> _queue = [];
  bool _isProcessing = false;
  int _completedTaskCount = 0;
  int _delayedTaskCount = 0;

  TaskScheduler({EventBus? eventBus}) : _eventBus = eventBus;

  int get queueLength => _queue.length;
  int get completedTaskCount => _completedTaskCount;
  int get delayedTaskCount => _delayedTaskCount;
  bool get isProcessing => _isProcessing;

  void scheduleTask(ScheduledTask task, {bool throttleDueToBattery = false}) {
    if (throttleDueToBattery && task.isHeavy) {
      _delayedTaskCount++;
      _eventBus?.publish(
        JarvisEvent(
          eventType: JarvisEventType.taskDelayed,
          sourceEngine: 'TaskScheduler',
          targetEngine: 'PerformanceEngine',
          payload: {
            'taskId': task.id,
            'reason': 'Düşük pil ve tasarruf modu nedeniyle ertelendi',
          },
        ),
      );
      return;
    }

    _queue.add(task);
    _processQueue();
  }

  Future<void> _processQueue() async {
    if (_isProcessing || _queue.isEmpty) return;
    _isProcessing = true;

    while (_queue.isNotEmpty) {
      final task = _queue.removeAt(0);
      try {
        await task.action();
        _completedTaskCount++;
        _eventBus?.publish(
          JarvisEvent(
            eventType: JarvisEventType.taskCompleted,
            sourceEngine: 'TaskScheduler',
            targetEngine: 'PerformanceEngine',
            payload: {'taskId': task.id, 'description': task.description},
          ),
        );
      } catch (_) {}
    }

    _isProcessing = false;
  }

  void cancelAllPendingTasks() {
    _queue.clear();
  }
}
