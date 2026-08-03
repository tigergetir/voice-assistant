import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/responsive/screen_utils.dart';
import '../../../core/theme/theme_notifier.dart';
import '../../../core/theme/tokens/app_radius.dart';
import '../../../core/theme/tokens/app_shadows.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../../core/utils/extensions/context_extensions.dart';
import '../../../core/utils/feedback/app_snackbar.dart';
import '../../../core/utils/feedback/app_toast.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_loading_indicator.dart';
import '../../../core/widgets/app_success_view.dart';
import '../../../core/widgets/app_text_field.dart';

class DesignSystemView extends ConsumerWidget {
  const DesignSystemView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeNotifierProvider);
    final themeNotifier = ref.read(themeNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jarvis Design System M3'),
        actions: [
          IconButton(
            icon: Icon(
              themeMode == ThemeMode.dark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
            tooltip: 'Temayı Değiştir',
            onPressed: () => themeNotifier.toggleTheme(),
          ),
        ],
      ),
      body: ResponsiveLayout(
        mobile: _buildShowcaseBody(context, columns: 1),
        tablet: _buildShowcaseBody(context, columns: 2),
        desktop: _buildShowcaseBody(context, columns: 3),
      ),
    );
  }

  Widget _buildShowcaseBody(BuildContext context, {required int columns}) {
    final deviceTypeStr = ScreenUtils.getDeviceType(context).name.toUpperCase();

    return SingleChildScrollView(
      padding: AppSpacing.paddingLg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Device Breakpoint Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: context.colors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppRadius.circular),
              border: Border.all(color: context.colors.primary),
            ),
            child: Text(
              'RESPONSIVE MOD: $deviceTypeStr (${context.width.toInt()}px)',
              style: TextStyle(
                color: context.colors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          AppSpacing.gapLg,

          // 1. Color System Swatches
          Text('1. Renk Sistemi (Color Tokens)', style: context.textTheme.titleLarge),
          AppSpacing.gapSm,
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _buildColorChip(context, 'Primary', context.colors.primary),
              _buildColorChip(context, 'Secondary', context.colors.secondary),
              _buildColorChip(context, 'Surface', context.colors.surface),
              _buildColorChip(context, 'CardBorder', context.customColors.cardBorder),
              _buildColorChip(context, 'User Bubble', context.customColors.chatBubbleUser),
            ],
          ),
          AppSpacing.gapLg,

          // 2. Buttons Gallery
          Text('2. Düğmeler (AppButton Variants)', style: context.textTheme.titleLarge),
          AppSpacing.gapSm,
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              SizedBox(
                width: 160,
                child: AppButton(
                  text: 'Primary',
                  icon: Icons.check,
                  onPressed: () {},
                ),
              ),
              SizedBox(
                width: 160,
                child: AppButton(
                  text: 'Secondary',
                  variant: AppButtonVariant.secondary,
                  onPressed: () {},
                ),
              ),
              SizedBox(
                width: 160,
                child: AppButton(
                  text: 'Outlined',
                  variant: AppButtonVariant.outlined,
                  onPressed: () {},
                ),
              ),
              SizedBox(
                width: 160,
                child: AppButton(
                  text: 'Loading',
                  isLoading: true,
                  onPressed: () {},
                ),
              ),
            ],
          ),
          AppSpacing.gapLg,

          // 3. AppCard & Input Fields
          Text('3. Kartlar ve Metin Alanları', style: context.textTheme.titleLarge),
          AppSpacing.gapSm,
          AppCard(
            onTap: () {
              AppToast.show(context, 'AppCard Tıklandı!');
            },
            child: Row(
              children: [
                Icon(Icons.touch_app_rounded, color: context.colors.primary),
                AppSpacing.gapMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Dokunulabilir AppCard', style: context.textTheme.titleLarge),
                      Text('Ripple efekti ve AppShadows.low içerir.', style: context.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.gapSm,
          const AppTextField(
            hintText: 'Arama yapın veya komut girin...',
            prefixIcon: Icon(Icons.search_rounded),
          ),
          AppSpacing.gapLg,

          // 4. Modals & Dialogs
          Text('4. Diyalog ve Alt Sayfalar', style: context.textTheme.titleLarge),
          AppSpacing.gapSm,
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: 'Dialog Aç',
                  icon: Icons.open_in_new_rounded,
                  onPressed: () {
                    AppDialog.show(
                      context: context,
                      title: 'Onay Diyalogu',
                      message: 'Design System diyalog penceresi başarıyla açıldı.',
                      cancelText: 'Vazgeç',
                      confirmText: 'Onayla',
                    );
                  },
                ),
              ),
              AppSpacing.gapSm,
              Expanded(
                child: AppButton(
                  text: 'BottomSheet Aç',
                  variant: AppButtonVariant.secondary,
                  icon: Icons.layers_rounded,
                  onPressed: () {
                    AppBottomSheet.show(
                      context: context,
                      title: 'Özelleştirilmiş Alt Sayfa',
                      child: const AppSuccessView(
                        title: 'Tamamlandı!',
                        message: 'AppBottomSheet içeriği düzgün şekilde işlendi.',
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          AppSpacing.gapLg,

          // 5. Feedback (SnackBar & Toast)
          Text('5. Bildirim ve Toast Sistemleri', style: context.textTheme.titleLarge),
          AppSpacing.gapSm,
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppButton(
                text: 'Success SnackBar',
                width: 170,
                backgroundColor: Colors.green,
                onPressed: () => AppSnackBar.showSuccess(context, 'İşlem başarılı!'),
              ),
              AppButton(
                text: 'Error SnackBar',
                width: 170,
                backgroundColor: Colors.redAccent,
                onPressed: () => AppSnackBar.showError(context, 'Hata oluştu!'),
              ),
              AppButton(
                text: 'Floating Toast',
                width: 170,
                variant: AppButtonVariant.secondary,
                onPressed: () => AppToast.show(context, 'Bu bir AppToast mesajıdır.'),
              ),
            ],
          ),
          AppSpacing.gapLg,

          // 6. Loading Indicator
          Text('6. Yüklenme Göstergesi', style: context.textTheme.titleLarge),
          AppSpacing.gapSm,
          const AppCard(
            child: AppLoadingIndicator(
              message: 'Design System bileşenleri yükleniyor...',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorChip(BuildContext context, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: AppShadows.low,
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color.computeLuminance() > 0.5 ? Colors.black : Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
