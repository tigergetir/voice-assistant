import '../../entities/command_entity.dart';
import '../../entities/command_intent.dart';
import 'base_command.dart';

class TimeCommand extends BaseCommand {
  TimeCommand()
      : super(
          CommandEntity(
            id: 'cmd_time',
            name: 'TimeCommand',
            description: 'Anlık saat bilgisi sorgulama.',
            keywords: const ['saat', 'saati'],
            aliases: const ['saat kac', 'saati soyle', 'saat kac acaba'],
            intent: CommandIntent.getTime,
            priority: 10,
          ),
        );

  @override
  double calculateMatchScore(String normalizedInput) {
    if (normalizedInput.contains('saat')) {
      return 0.99;
    }
    return 0.0;
  }

  @override
  Map<String, dynamic> extractParameters(String normalizedInput) {
    return {'query': 'time'};
  }
}
