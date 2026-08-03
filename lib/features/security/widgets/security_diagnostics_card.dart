import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../presentation/controllers/security_controller.dart';
import '../presentation/views/privacy_dashboard_view.dart';

class SecurityDiagnosticsCard extends ConsumerWidget {
  const SecurityDiagnosticsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(securityControllerProvider);

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(Icons.security, color: Colors.green),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          'Security & Privacy Platform',
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildStatusBadge('ENCRYPTED', Colors.green),
              ],
            ),
            const Divider(),
            _buildMetricRow(
              context,
              'Security Status',
              'Korumalı (Keystore Encrypted)',
              Colors.green,
            ),
            const SizedBox(height: 6),
            _buildMetricRow(
              context,
              'Privacy Status',
              state.isPrivacyFirst ? 'Privacy First (Local Only)' : 'Standart',
              Colors.blue,
            ),
            const SizedBox(height: 6),
            _buildMetricRow(
              context,
              'Permission Summary',
              '${state.grantedPermissions}/${state.totalPermissions} İzin Etkin',
              state.grantedPermissions == state.totalPermissions ? Colors.green : Colors.orange,
            ),
            const SizedBox(height: 6),
            _buildMetricRow(
              context,
              'Audit Log Count',
              '${state.auditLogCount} Güvenlik Olayı Kayıtlı',
              Colors.purple,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PrivacyDashboardView()),
                  );
                },
                icon: const Icon(Icons.admin_panel_settings, size: 18),
                label: const Text('Gizlilik & Güvenlik Panelini Aç'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricRow(
    BuildContext context,
    String label,
    String value,
    Color statusColor,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
