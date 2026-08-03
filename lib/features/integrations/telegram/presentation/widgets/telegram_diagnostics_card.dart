import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jarvis/core/theme/tokens/app_spacing.dart';
import 'package:jarvis/core/widgets/app_card.dart';
import '../controllers/telegram_controller.dart';

class TelegramDiagnosticsCard extends ConsumerWidget {
  const TelegramDiagnosticsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(telegramControllerProvider);

    final lastLaunchStr = state.lastLaunch != null
        ? '${state.lastLaunch!.hour.toString().padLeft(2, '0')}:${state.lastLaunch!.minute.toString().padLeft(2, '0')}:${state.lastLaunch!.second.toString().padLeft(2, '0')}'
        : 'Henüz açılmadı';

    final lastShareStr = state.lastShare != null
        ? '${state.lastShare!.hour.toString().padLeft(2, '0')}:${state.lastShare!.minute.toString().padLeft(2, '0')}:${state.lastShare!.second.toString().padLeft(2, '0')}'
        : 'Henüz paylaşılmadı';

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.send_rounded, color: Color(0xFF24A1DE)),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  'Telegram Integration Pack',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: AppSpacing.xs),
            _buildRow(
              context,
              'Telegram Durumu',
              state.installed ? 'Kurulu (Aktif)' : 'Kurulu Değil',
              isSuccess: state.installed,
            ),
            _buildRow(context, 'Sürüm', state.version),
            _buildRow(context, 'Son Açılış', lastLaunchStr),
            _buildRow(context, 'Son Paylaşım', lastShareStr),
            _buildRow(context, 'Desteklenen Özellikler', 'Sohbet, Kanal, Paylaşım (Metin/Medya)'),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(BuildContext context, String label, String value, {bool? isSuccess}) {
    final theme = Theme.of(context);
    final valueColor = isSuccess == true
        ? Colors.blue
        : isSuccess == false
            ? Colors.red
            : theme.colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodyMedium),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: valueColor,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
