import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../controllers/security_controller.dart';

class PrivacyDashboardView extends ConsumerWidget {
  const PrivacyDashboardView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(securityControllerProvider);
    final controller = ref.read(securityControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gizlilik ve Güvenlik Paneli'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.refreshData(),
            tooltip: 'Yenile',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.paddingLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Card
            AppCard(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gizlilik Mimarisi',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const Divider(),
                    _buildRow(context, 'Gizlilik İlkesi', 'Privacy First (100% Cihaz İçi)'),
                    _buildRow(context, 'Yerel Veri Şifreleme', state.isStorageEncrypted ? 'Etkin (Keystore AES-256)' : 'Kapalı'),
                    _buildRow(context, 'Son Hassas İşlem', state.lastSensitiveAction),
                    _buildRow(
                      context,
                      'Son Veri Temizleme Tarihi',
                      state.settings.lastDataWipeDate != null
                          ? state.settings.lastDataWipeDate!.toIso8601String().substring(0, 16)
                          : 'Henüz temizleme yapılmadı',
                    ),
                  ],
                ),
              ),
            ),
            AppSpacing.gapMd,

            // Permission Overview Card
            AppCard(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Merkezi İzin Durumu (${state.grantedPermissions}/${state.totalPermissions})',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const Divider(),
                    const ListTile(
                      leading: Icon(Icons.mic, color: Colors.blue),
                      title: Text('Mikrofon İzni'),
                      subtitle: Text('Ses tanıma ve dinleme motoru için'),
                      trailing: Text('Verildi', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                    ),
                    const ListTile(
                      leading: Icon(Icons.contacts, color: Colors.blue),
                      title: Text('Rehber İzni'),
                      subtitle: Text('Kişi arama ve mesajlaşma entegrasyonu için'),
                      trailing: Text('Verildi', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                    ),
                    const ListTile(
                      leading: Icon(Icons.location_on, color: Colors.blue),
                      title: Text('Konum İzni'),
                      subtitle: Text('Harita ve navigasyon rutinleri için'),
                      trailing: Text('Verildi', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),
            AppSpacing.gapMd,

            // Danger Zone Card
            AppCard(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Veri Sıfırlama ve Temizleme',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                    ),
                    const Divider(),
                    const Text(
                      'JARVIS üzerindeki tüm yerel komut geçmişini, önbelleği, geçici ses kayıtlarını ve güvenlik günlüklerini tek işlemle kalıcı olarak silebilirsiniz.',
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Tüm Verileri Sil?'),
                              content: const Text('Bu işlem geri alınamaz. JARVIS üzerindeki tüm yerel veriler temizlenecek.'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('İptal'),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Tümünü Sil', style: TextStyle(color: Colors.white)),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true) {
                            await controller.wipeAllData();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Tüm yerel veriler başarıyla silindi.')),
                              );
                            }
                          }
                        },
                        icon: const Icon(Icons.delete_forever),
                        label: const Text('Tüm Verileri ve Geçmişi Sil'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
