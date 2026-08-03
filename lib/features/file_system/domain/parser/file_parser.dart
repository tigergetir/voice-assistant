import '../entities/file_category.dart';
import '../entities/file_query_payload.dart';

abstract final class FileParser {
  /// Parses raw command string into FileQueryPayload
  static FileQueryPayload parse(String rawCommand) {
    if (rawCommand.trim().isEmpty) {
      return const FileQueryPayload(actionType: FileActionType.unknown);
    }

    final text = rawCommand.replaceAll('’', "'").replaceAll(RegExp(r'[.!?]+$'), '').trim();
    final lower = text.toLowerCase();

    // 1. Open Latest Downloaded File
    if (lower.contains('son indirilen') || lower.contains('son dosyayı aç') || lower.contains('en son indirilen')) {
      return const FileQueryPayload(
        actionType: FileActionType.openLatest,
        category: FileCategory.downloads,
      );
    }

    // 2. Open Downloads Folder
    if (lower.contains('indirilenleri aç') || lower.contains('indirilenler klasörünü aç') || lower.contains('downloads aç') || lower.contains('indirilenler')) {
      if (lower.contains('aç')) {
        return const FileQueryPayload(
          actionType: FileActionType.openFolder,
          category: FileCategory.downloads,
          targetPath: '/storage/emulated/0/Download',
        );
      }
      return const FileQueryPayload(
        actionType: FileActionType.listCategory,
        category: FileCategory.downloads,
      );
    }

    // 3. Filter & List PDF Documents
    if (lower.contains('pdf') || lower.contains('doküman') || lower.contains('belge')) {
      return const FileQueryPayload(
        actionType: FileActionType.listCategory,
        category: FileCategory.pdf,
        mimeType: 'application/pdf',
      );
    }

    // 4. Photos & Images
    if (lower.contains('fotoğraf') || lower.contains('resim') || lower.contains('görsel') || lower.contains('galeri')) {
      if (lower.contains('klasörünü aç')) {
        return const FileQueryPayload(
          actionType: FileActionType.openFolder,
          category: FileCategory.images,
          targetPath: '/storage/emulated/0/Pictures',
        );
      }
      return const FileQueryPayload(
        actionType: FileActionType.listCategory,
        category: FileCategory.images,
        mimeType: 'image/*',
      );
    }

    // 5. Videos
    if (lower.contains('video') || lower.contains('film') || lower.contains('klip')) {
      return const FileQueryPayload(
        actionType: FileActionType.listCategory,
        category: FileCategory.videos,
        mimeType: 'video/*',
      );
    }

    // 6. Audio / Music
    if (lower.contains('müzik') || lower.contains('ses dosyası') || lower.contains('şarkı')) {
      return const FileQueryPayload(
        actionType: FileActionType.listCategory,
        category: FileCategory.audio,
        mimeType: 'audio/*',
      );
    }

    // Generic file search or list
    if (lower.contains('dosya') || lower.contains('listele') || lower.contains('göster')) {
      return const FileQueryPayload(
        actionType: FileActionType.listCategory,
        category: FileCategory.all,
      );
    }

    return const FileQueryPayload(actionType: FileActionType.unknown);
  }
}
