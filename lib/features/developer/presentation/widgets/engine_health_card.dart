import 'package:flutter/material.dart';
import 'package:jarvis/core/theme/tokens/app_spacing.dart';
import 'package:jarvis/core/widgets/app_card.dart';
import 'package:jarvis/features/developer/data/models/engine_health_model.dart';

class EngineHealthCard extends StatelessWidget {
  final List<EngineHealthModel> healthList;

  const EngineHealthCard({super.key, required this.healthList});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Motor Sağlık Kontrolü (${healthList.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Icon(
                  healthList.any((h) => h.status == EngineHealthStatus.critical)
                      ? Icons.error_outline
                      : Icons.check_circle_outline,
                  color: healthList.any((h) => h.status == EngineHealthStatus.critical)
                      ? Colors.red
                      : Colors.green,
                ),
              ],
            ),
            const Divider(),
            if (healthList.isEmpty)
              const Text('Kayıtlı motor bulunamadı.')
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: healthList.length,
                itemBuilder: (context, index) {
                  final health = healthList[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(health.engineName, style: Theme.of(context).textTheme.bodyMedium),
                        _buildStatusBadge(health.status),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(EngineHealthStatus status) {
    Color bg;
    String text;

    switch (status) {
      case EngineHealthStatus.ok:
        bg = Colors.green;
        text = 'OK';
        break;
      case EngineHealthStatus.warning:
        bg = Colors.orange;
        text = 'Warning';
        break;
      case EngineHealthStatus.critical:
        bg = Colors.red;
        text = 'Critical';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg.withOpacity(0.2),
        border: Border.all(color: bg),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(color: bg, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }
}
