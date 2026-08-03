import 'package:flutter/material.dart';
import '../../../../core/theme/tokens/app_radius.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../../../../core/utils/extensions/context_extensions.dart';
import '../../../../core/widgets/app_card.dart';
import '../controllers/app_integration_controller.dart';

class AppIntegrationDiagnosticsCard extends StatelessWidget {
  final AppIntegrationState state;
  final VoidCallback? onRefresh;

  const AppIntegrationDiagnosticsCard({
    super.key,
    required this.state,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.apps_rounded, color: Colors.cyanAccent, size: 20),
                  AppSpacing.gapSm,
                  Text(
                    'Uygulama Entegrasyon Platformu (Sprint 23)',
                    style: context.textTheme.titleMedium?.copyWith(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              if (onRefresh != null)
                IconButton(
                  icon: const Icon(Icons.refresh, size: 16, color: Colors.white70),
                  onPressed: onRefresh,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatTile(
                context,
                title: 'Kurulu Uygulamalar',
                value: '${state.installedAppsCount}',
                color: Colors.cyan,
              ),
              _buildStatTile(
                context,
                title: 'Desteklenen Entegrasyon',
                value: '${state.supportedIntegrationsCount}',
                color: Colors.lightBlueAccent,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatTile(
                context,
                title: 'Son Açılan Uygulama',
                value: state.lastOpenedAppName ?? 'Yok',
                color: Colors.greenAccent,
              ),
              _buildStatTile(
                context,
                title: 'Başarısız Entegrasyon',
                value: '${state.failedIntegrationCount}',
                color: state.failedIntegrationCount > 0 ? Colors.redAccent : Colors.white54,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatTile(
    BuildContext context, {
    required String title,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF1C1C1E),
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(color: Colors.white54, fontSize: 10),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
