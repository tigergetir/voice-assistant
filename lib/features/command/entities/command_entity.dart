import 'package:equatable/equatable.dart';
import 'command_intent.dart';

class CommandEntity extends Equatable {
  final String id;
  final String name;
  final String description;
  final List<String> keywords;
  final List<String> aliases;
  final CommandIntent intent;
  final int priority;
  final bool enabled;
  final DateTime createdAt;
  final DateTime updatedAt;

  CommandEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.keywords,
    required this.aliases,
    required this.intent,
    this.priority = 1,
    this.enabled = true,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        keywords,
        aliases,
        intent,
        priority,
        enabled,
        createdAt,
        updatedAt,
      ];
}
