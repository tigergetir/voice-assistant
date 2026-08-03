import 'package:flutter/material.dart';
import '../../../core/theme/tokens/app_radius.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../../core/utils/extensions/context_extensions.dart';
import '../../../core/widgets/app_card.dart';
import '../../../features/capability/models/capability_state_model.dart';
import '../../../features/capability/models/capability_status.dart';

class CapabilityDiagnosticsCard extends StatelessWidget {
  final CapabilityStateModel state;
  final Function(String id, bool enable) onToggleCapability;

  const CapabilityDiagnosticsCard({
    super.key,
    required this.state,
    required this.onToggleCapability,
  });

  Color _getStatusColor(CapabilityStatus status) {
    switch (status) {
      case CapabilityStatus.available:
        return Colors.greenAccent;
      case CapabilityStatus.permissionRequired:
        return Colors.amberAccent;
      case CapabilityStatus.disabled:
      case CapabilityStatus.unavailable:
        return Colors.white38;
      case CapabilityStatus.error:
        return Colors.redAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final capabilitiesList = state.capabilities.values.toList();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.extension_rounded, color: Colors.blueAccent, size: 20),
                  AppSpacing.gapSm,
                  Text(
                    'Yetenek Teşhis Paneli (Capability Engine)',
                    style: context.textTheme.titleMedium?.copyWith(
                      color: Colors.blueAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppRadius.circular),
                  border: Border.all(color: Colors.blue.withValues(alpha: 0.4)),
                ),
                child: Text(
                  'Aktif: ${state.activeCount} / ${state.totalCount}',
                  style: const TextStyle(color: Colors.blueAccent, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Capability List Cards
          ...capabilitiesList.map((model) {
            final status = state.statusMap[model.id] ?? CapabilityStatus.available;
            final color = _getStatusColor(status);

            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1E),
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(color: Colors.white12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              model.name,
                              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                              decoration: BoxDecoration(
                                color: Colors.blueAccent.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(AppRadius.sm),
                              ),
                              child: Text(
                                model.category.label,
                                style: const TextStyle(color: Colors.blueAccent, fontSize: 9),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          model.description,
                          style: const TextStyle(color: Colors.white54, fontSize: 10),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: model.enabled,
                    activeThumbColor: Colors.blueAccent,
                    onChanged: (val) => onToggleCapability(model.id, val),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
