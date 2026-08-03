import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jarvis/core/theme/tokens/app_spacing.dart';
import 'package:jarvis/core/widgets/app_card.dart';
import '../views/developer_dashboard_view.dart';
import '../views/log_viewer_view.dart';

class DeveloperShortcutCard extends ConsumerWidget {
  const DeveloperShortcutCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.developer_mode, color: Colors.purpleAccent),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  'Geliştirici & Teşhis Paneli',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple.shade900,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.dashboard_customize, size: 18),
                    label: const Text('Dashboard'),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const DeveloperDashboardView()),
                      );
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo.shade900,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.list_alt, size: 18),
                    label: const Text('Log Viewer'),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LogViewerView()),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
