import '../../entities/command_entity.dart';
import '../../entities/command_intent.dart';
import 'base_command.dart';

class OpenCameraCommand extends BaseCommand {
  OpenCameraCommand()
      : super(
          CommandEntity(
            id: 'cmd_camera',
            name: 'OpenCameraCommand',
            description: 'Kamera veya fotoğraf çekme komutu.',
            keywords: const ['kamera', 'kamerayi', 'fotograf', 'resim'],
            aliases: const ['kamerayi ac', 'fotograf cek', 'resim cek'],
            intent: CommandIntent.openCamera,
            priority: 10,
          ),
        );

  @override
  double calculateMatchScore(String normalizedInput) {
    if (normalizedInput.contains('kamera') ||
        normalizedInput.contains('fotograf') ||
        normalizedInput.contains('resim')) {
      return 0.97;
    }
    return 0.0;
  }

  @override
  Map<String, dynamic> extractParameters(String normalizedInput) {
    return {'action': 'open_camera'};
  }
}
