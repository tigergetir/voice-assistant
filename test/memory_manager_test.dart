import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/performance/services/memory/memory_manager.dart';

void main() {
  late MemoryManager memoryManager;

  setUp(() {
    memoryManager = MemoryManager(maxCacheItems: 3);
  });

  test('MemoryManager respects maxCacheItems capacity', () {
    memoryManager.putCache('item1', 'data1');
    memoryManager.putCache('item2', 'data2');
    memoryManager.putCache('item3', 'data3');
    expect(memoryManager.currentCacheSize, equals(3));

    memoryManager.putCache('item4', 'data4'); // Overflow item1
    expect(memoryManager.currentCacheSize, equals(3));
    expect(memoryManager.getCache('item1'), isNull);
    expect(memoryManager.getCache('item4'), equals('data4'));
  });

  test('isHighMemoryUsage detects threshold overflow', () {
    expect(memoryManager.isHighMemoryUsage(150.0), isFalse);
    expect(memoryManager.isHighMemoryUsage(300.0), isTrue);
  });
}
