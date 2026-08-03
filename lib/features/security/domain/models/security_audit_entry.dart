import 'package:equatable/equatable.dart';

enum AuditSeverity {
  info('Bilgi'),
  warning('Uyarı'),
  critical('Kritik');

  final String label;
  const AuditSeverity(this.label);
}

class SecurityAuditEntry extends Equatable {
  final String id;
  final DateTime timestamp;
  final String eventType;
  final String description;
  final AuditSeverity severity;
  final Map<String, dynamic> metadata;

  const SecurityAuditEntry({
    required this.id,
    required this.timestamp,
    required this.eventType,
    required this.description,
    this.severity = AuditSeverity.info,
    this.metadata = const {},
  });

  @override
  List<Object?> get props => [
        id,
        timestamp,
        eventType,
        description,
        severity,
        metadata,
      ];
}
