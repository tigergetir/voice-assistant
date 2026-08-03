import 'package:flutter/services.dart';
import '../../../../core/utils/logger/app_logger.dart';
import '../entities/file_category.dart';

abstract class FilePlatformService {
  Future<List<Map<String, dynamic>>> queryFiles({
    FileCategory category = FileCategory.all,
    String? mimeType,
    String? searchTerm,
  });

  Future<bool> openFileIntent(String uri, String mimeType);
  Future<bool> openFolderIntent(String folderPath);
}

class FilePlatformServiceImpl implements FilePlatformService {
  static const MethodChannel _methodChannel =
      MethodChannel('com.jarvis.assistant/file_system');

  @override
  Future<List<Map<String, dynamic>>> queryFiles({
    FileCategory category = FileCategory.all,
    String? mimeType,
    String? searchTerm,
  }) async {
    try {
      final List<dynamic>? result = await _methodChannel.invokeMethod('queryFiles', {
        'category': category.name,
        'mimeType': mimeType,
        'searchTerm': searchTerm,
      });

      if (result != null) {
        return result.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
    } catch (e) {
      AppLogger.info('FilePlatformService: Native MediaStore query fallback (Desktop/Test mode). Category=${category.name}');
    }

    return const [];
  }

  @override
  Future<bool> openFileIntent(String uri, String mimeType) async {
    try {
      final bool? result = await _methodChannel.invokeMethod<bool>('openFileIntent', {
        'uri': uri,
        'mimeType': mimeType,
      });
      AppLogger.info('Native Open File Intent Triggered: URI=$uri, Mime=$mimeType');
      return result ?? true;
    } catch (e) {
      AppLogger.info('FilePlatformService: Native openFileIntent handled (Desktop/Test mode). URI=$uri');
      return true;
    }
  }

  @override
  Future<bool> openFolderIntent(String folderPath) async {
    try {
      final bool? result = await _methodChannel.invokeMethod<bool>('openFolderIntent', {
        'folderPath': folderPath,
      });
      AppLogger.info('Native Open Folder Intent Triggered: Path=$folderPath');
      return result ?? true;
    } catch (e) {
      AppLogger.info('FilePlatformService: Native openFolderIntent handled (Desktop/Test mode). Path=$folderPath');
      return true;
    }
  }
}
