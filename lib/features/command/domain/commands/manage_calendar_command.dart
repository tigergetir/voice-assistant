import '../../entities/command_entity.dart';
import '../../entities/command_intent.dart';
import 'base_command.dart';

class ManageCalendarCommand extends BaseCommand {
  ManageCalendarCommand()
      : super(
          CommandEntity(
            id: 'cmd_calendar',
            name: 'ManageCalendarCommand',
            description: 'Takvim etkinliği ekleme, listeleme veya silme.',
            keywords: const ['takvim', 'takvime', 'takvimime', 'etkinlik', 'etkinlikleri', 'randevu', 'toplantı'],
            aliases: const [
              'bugünkü etkinlikleri göster',
              'yarınki etkinlikleri listele',
              'haftalık etkinlikleri göster',
              'takvime toplantı ekle',
              'takvimime not ekle',
              'etkinliği sil',
            ],
            intent: CommandIntent.manageCalendar,
            priority: 9,
          ),
        );

  @override
  double calculateMatchScore(String normalizedInput) {
    if (normalizedInput.contains('takvim') ||
        normalizedInput.contains('etkinlik') ||
        normalizedInput.contains('randevu') ||
        normalizedInput.contains('toplantı')) {
      return 0.95;
    }
    return 0.0;
  }

  @override
  Map<String, dynamic> extractParameters(String normalizedInput) {
    return {'action': 'manage_calendar'};
  }
}
