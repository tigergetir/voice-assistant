import 'package:equatable/equatable.dart';
import 'jarvis_permission.dart';
import 'jarvis_permission_status.dart';

class PermissionStateModel extends Equatable {
  final Map<JarvisPermission, JarvisPermissionStatus> permissions;
  final bool isProcessing;
  final String? lastError;

  const PermissionStateModel({
    this.permissions = const {},
    this.isProcessing = false,
    this.lastError,
  });

  List<JarvisPermission> get grantedPermissions => permissions.entries
      .where((e) => e.value == JarvisPermissionStatus.granted)
      .map((e) => e.key)
      .toList();

  List<JarvisPermission> get deniedPermissions => permissions.entries
      .where((e) => e.value == JarvisPermissionStatus.denied)
      .map((e) => e.key)
      .toList();

  List<JarvisPermission> get permanentlyDeniedPermissions => permissions.entries
      .where((e) => e.value == JarvisPermissionStatus.permanentlyDenied)
      .map((e) => e.key)
      .toList();

  List<JarvisPermission> get missingPermissions => permissions.entries
      .where((e) => e.value != JarvisPermissionStatus.granted)
      .map((e) => e.key)
      .toList();

  PermissionStateModel copyWith({
    Map<JarvisPermission, JarvisPermissionStatus>? permissions,
    bool? isProcessing,
    String? lastError,
  }) {
    return PermissionStateModel(
      permissions: permissions ?? this.permissions,
      isProcessing: isProcessing ?? this.isProcessing,
      lastError: lastError,
    );
  }

  @override
  List<Object?> get props => [permissions, isProcessing, lastError];
}
