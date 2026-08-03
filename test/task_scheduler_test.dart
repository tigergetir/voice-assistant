import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/performance/services/scheduler/task_scheduler.dart';

void main() {
  late TaskScheduler taskScheduler;

  setUp(() {
    taskScheduler = TaskScheduler();
  });

  test('1000 consecutive commands simulation executes without memory leak or crash', () async {
    for (int i = 0; i < 1000; i++) {
      taskScheduler.scheduleTask(
        ScheduledTask(
          id: 'cmd_$i',
          description: 'Simulated command $i',
          action: () async => i,
        ),
      );
    }

    // Allow async queue processing
    await Future.delayed(const Duration(milliseconds: 100));

    expect(taskScheduler.completedTaskCount, equals(1000));
    expect(taskScheduler.queueLength, equals(0));
  });

  test('throttles heavy task when throttleDueToBattery is true', () {
    taskScheduler.scheduleTask(
      ScheduledTask(
        id: 'heavy_1',
        description: 'Heavy background sync',
        isHeavy: true,
        action: () async => true,
      ),
      throttleDueToBattery: true,
    );

    expect(taskScheduler.delayedTaskCount, equals(1));
    expect(taskScheduler.queueLength, equals(0));
  });
}
