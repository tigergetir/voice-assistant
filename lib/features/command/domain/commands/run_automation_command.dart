import '../../entities/command_entity.dart';
import '../../entities/command_intent.dart';
import 'base_command.dart';

class RunAutomationCommand extends BaseCommand {
  RunAutomationCommand()
      : super(
          CommandEntity(
            id: 'cmd_automation',
            name: 'RunAutomationCommand',
            description: 'Çok adımlı sesli makro ve otomasyon senaryolarını çalıştırma.',
            keywords: const ['modu', 'otomasyon', 'otomasyonu', 'makro', 'oyun', 'ev', 'toplantı', 'uyku', 'sürüş'],
            aliases: const [
              'oyun modunu çalıştır',
              'ev modunu başlat',
              'toplantı modunu aç',
              'uyku modunu etkinleştir',
              'sürüş modunu başlat',
              'otomasyonları listele',
            ],
            intent: CommandIntent.runAutomation,
            priority: 10,
          ),
        );

  @override
  double calculateMatchScore(String normalizedInput) {
    if (normalizedInput.contains('modu') ||
        normalizedInput.contains('otomasyon') ||
        normalizedInput.contains('makro')) {
      return 0.98;
    }
    return 0.0;
  }

  @override
  Map<String, dynamic> extractParameters(String normalizedInput) {
    return {'action': 'run_automation'};
  }
}
