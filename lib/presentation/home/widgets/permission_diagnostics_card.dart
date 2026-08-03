import 'package:flutter/material.dart';
import '../../../core/theme/tokens/app_radius.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../../core/utils/extensions/context_extensions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../features/permission/models/jarvis_permission.dart';
import '../../../features/permission/models/jarvis_permission_status.dart';
import '../../../features/permission/models/permission_state_model.dart';

class PermissionDiagnosticsCard extends StatelessWidget {
  final PermissionStateModel state;
  final Function(JarvisPermission perm) onRequestPermission;
  final VoidCallback onRequestAllMissing;

  const PermissionDiagnosticsCard({
    super.key,
    required this.state,
    required this.onRequestPermission,
    required this.onRequestAllMissing,
  });

  Color _getStatusColor(JarvisPermissionStatus status) {
    switch (status) {
      case JarvisPermissionStatus.granted:
        return Colors.greenAccent;
      case JarvisPermissionStatus.denied:
      case JarvisPermissionStatus.limited:
      case JarvisPermissionStatus.restricted:
        return Colors.amberAccent;
      case JarvisPermissionStatus.permanentlyDenied:
        return Colors.redAccent;
      default:
        return Colors.white38;
    }
  }

  @override
  Widget build(BuildContext context) {
    final grantedCount = state.grantedPermissions.length;
    final missingCount = state.missingPermissions.length;
    final permanentlyDeniedCount = state.permanentlyDeniedPermissions.length;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.security_rounded, color: Colors.purpleAccent, size: 20),
                  AppSpacing.gapSm,
                  Text(
                    'Merkezi İzin Teşhis Paneli (Engine)',
                    style: context.textTheme.titleMedium?.copyWith(
                      color: Colors.purpleAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.purple.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppRadius.circular),
                  border: Border.all(color: Colors.purple.withValues(alpha: 0.4)),
                ),
                child: Text(
                  'Verilen: $grantedCount / ${JarvisPermission.values.length}',
                  style: const TextStyle(color: Colors.purpleAccent, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Permission Status Grid Badges
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: JarvisPermission.values.map((perm) {
              final status = state.permissions[perm] ?? JarvisPermissionStatus.unknown;
              final color = _getStatusColor(status);

              return InkWell(
                onTap: () => onRequestPermission(perm),
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1C1C1E),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(color: color.withValues(alpha: 0.6)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${perm.label}: ${status.label}',
                        style: const TextStyle(color: Colors.white, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 10),

          // Diagnostic Summary Row & Request Queue Button
          Row(
            children: [
              Expanded(
                child: Text(
                  'Eksik: $missingCount • Kalıcı Red: $permanentlyDeniedCount',
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ),
              if (missingCount > 0)
                AppButton(
                  text: 'Eksik İzinleri İstet (Kuyruk)',
                  icon: Icons.playlist_add_check_rounded,
                  height: 36,
                  variant: AppButtonVariant.primary,
                  isLoading: state.isProcessing,
                  onPressed: onRequestAllMissing,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
