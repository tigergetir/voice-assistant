import '../entities/file_category.dart';
import '../entities/jarvis_file_entity.dart';

abstract class FileRepository {
  Future<List<JarvisFileEntity>> getFilesByCategory(FileCategory category);
  Future<List<JarvisFileEntity>> searchFiles(String query, {FileCategory category = FileCategory.all});
  Future<JarvisFileEntity?> getLatestFile(FileCategory category);
  Future<void> saveFileCache(List<JarvisFileEntity> files);
  Future<void> setLastOpenedFile(JarvisFileEntity file);
  Future<JarvisFileEntity?> getLastOpenedFile();
}
