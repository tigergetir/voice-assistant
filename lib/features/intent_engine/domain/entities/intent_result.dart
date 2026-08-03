import 'intent_priority.dart';
import 'intent_type.dart';

class IntentResult {
  final bool success;
  final IntentType intentType;
  final IntentPriority priorityUsed;
  final String? targetApplication;
  final String? uri;
  final Duration executionTime;
  final bool fallbackUsed;
  final String? error;
  final Map<String, dynamic> parameters;

  const IntentResult({
    required this.success,
    required this.intentType,
    required this.priorityUsed,
    this.targetApplication,
    this.uri,
    required this.executionTime,
    required this.fallbackUsed,
    this.error,
    this.parameters = const {},
  });

  factory IntentResult.failure({
    required IntentType intentType,
    required IntentPriority priorityUsed,
    String? targetApplication,
    required String error,
    required Duration executionTime,
  }) {
    return IntentResult(
      success: false,
      intentType: intentType,
      priorityUsed: priorityUsed,
      targetApplication: targetApplication,
      executionTime: executionTime,
      fallbackUsed: false,
      error: error,
    );
  }
}
