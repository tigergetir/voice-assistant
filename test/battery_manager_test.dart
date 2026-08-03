import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/performance/services/battery/battery_manager.dart';

void main() {
  late BatteryManager batteryManager;

  setUp(() {
    batteryManager = BatteryManager();
  });

  test('updateBatteryStatus updates status and level', () {
    batteryManager.updateBatteryStatus(level: 15, isCharging: false, isPowerSaveMode: true);
    expect(batteryManager.batteryLevel, equals(15));
    expect(batteryManager.isLowBattery, isTrue);
    expect(batteryManager.shouldThrottleNonEssentialTasks(), isTrue);
  });

  test('getOptimizationSuggestions returns low battery advice', () {
    batteryManager.updateBatteryStatus(level: 10, isCharging: false);
    final suggestions = batteryManager.getOptimizationSuggestions();
    expect(suggestions.any((s) => s.contains('%20 altında')), isTrue);
  });
}
