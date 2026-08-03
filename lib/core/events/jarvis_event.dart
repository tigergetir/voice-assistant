import 'package:equatable/equatable.dart';
import 'jarvis_event_type.dart';

class JarvisEvent extends Equatable {
  final String id;
  final DateTime timestamp;
  final String sourceEngine;
  final String targetEngine;
  final dynamic payload;
  final int priority;
  final String status;
  final JarvisEventType eventType;

  JarvisEvent({
    String? id,
    DateTime? timestamp,
    required this.sourceEngine,
    this.targetEngine = 'ALL',
    this.payload,
    this.priority = 1,
    this.status = 'DELIVERED',
    required this.eventType,
  })  : id = id ?? 'evt_${DateTime.now().microsecondsSinceEpoch}',
        timestamp = timestamp ?? DateTime.now();

  @override
  List<Object?> get props => [
        id,
        timestamp,
        sourceEngine,
        targetEngine,
        payload,
        priority,
        status,
        eventType,
      ];
}
