import '../../entities/command_entity.dart';
import '../../entities/command_intent.dart';
import 'base_command.dart';

class DateCommand extends BaseCommand {
  DateCommand()
      : super(
          CommandEntity(
            id: 'cmd_date',
            name: 'DateCommand',
            description: 'Tarih ve gün bilgisi sorgulama.',
            keywords: const ['tarih', 'gun', 'ayin'],
            aliases: const ['bugun gunlerden ne', 'bugun ayin kaci', 'tarih nedir', 'hangi gundeyiz'],
            intent: CommandIntent.getDate,
            priority: 10,
          ),
        );

  @override
  double calculateMatchScore(String normalizedInput) {
    if (normalizedInput.contains('tarih') ||
        normalizedInput.contains('gunlerden') ||
        normalizedInput.contains('ayin kaci') ||
        normalizedInput.contains('hangi gun')) {
      return 0.98;
    }
    return 0.0;
  }

  @override
  Map<String, dynamic> extractParameters(String normalizedInput) {
    return {'query': 'date'};
  }
}
