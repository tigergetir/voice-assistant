import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/extensions/context_extensions.dart';
import '../../../core/widgets/app_button.dart';

class DetailsView extends StatelessWidget {
  const DetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mimari Detaylar'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sprint 1 Mimari Yapısı',
              style: context.textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            Text(
              'GoRouter navigasyon altyapısı ve mimari katmanlar sorunsuz çalışmaktadır.',
              style: context.textTheme.bodyLarge,
            ),
            const Spacer(),
            AppButton(
              text: 'Geri Dön',
              icon: Icons.arrow_back_rounded,
              onPressed: () => context.pop(),
            ),
          ],
        ),
      ),
    );
  }
}
