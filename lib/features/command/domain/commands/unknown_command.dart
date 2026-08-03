import '../../entities/command_entity.dart';
import '../../entities/command_intent.dart';
import 'base_command.dart';

class UnknownCommand extends BaseCommand {
  UnknownCommand()
      : super(
          CommandEntity(
            id: 'cmd_unknown',
            name: 'UnknownCommand',
            description: 'Tanımlanamayan veya desteklenmeyen komutlar.',
            keywords: const [],
            aliases: const [],
            intent: CommandIntent.unknown,
            priority: 0,
          ),
        );

  @override
  double calculateMatchScore(String normalizedInput) {
    return 0.0;
  }

  @override
  Map<String, dynamic> extractParameters(String normalizedInput) {
    return const {};
  }
}
