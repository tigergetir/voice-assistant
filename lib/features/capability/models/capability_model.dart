import 'package:equatable/equatable.dart';
import 'capability_category.dart';

class CapabilityModel extends Equatable {
  final String id;
  final String name;
  final String description;
  final CapabilityCategory category;
  final String version;
  final bool enabled;
  final bool requiresPermission;
  final List<String> supportedPlatforms;
  final int priority;

  const CapabilityModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    this.version = '1.0.0',
    this.enabled = true,
    this.requiresPermission = false,
    this.supportedPlatforms = const ['android', 'ios', 'windows'],
    this.priority = 1,
  });

  CapabilityModel copyWith({
    String? id,
    String? name,
    String? description,
    CapabilityCategory? category,
    String? version,
    bool? enabled,
    bool? requiresPermission,
    List<String>? supportedPlatforms,
    int? priority,
  }) {
    return CapabilityModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      version: version ?? this.version,
      enabled: enabled ?? this.enabled,
      requiresPermission: requiresPermission ?? this.requiresPermission,
      supportedPlatforms: supportedPlatforms ?? this.supportedPlatforms,
      priority: priority ?? this.priority,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        category,
        version,
        enabled,
        requiresPermission,
        supportedPlatforms,
        priority,
      ];
}
