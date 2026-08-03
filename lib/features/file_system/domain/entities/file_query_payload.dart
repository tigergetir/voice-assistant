import 'package:equatable/equatable.dart';
import 'file_category.dart';

enum FileActionType {
  openFolder,
  listCategory,
  searchFiles,
  openLatest,
  openFileByPath,
  unknown,
}

class FileQueryPayload extends Equatable {
  final FileActionType actionType;
  final FileCategory category;
  final String? mimeType;
  final String? searchTerm;
  final String? targetPath;

  const FileQueryPayload({
    required this.actionType,
    this.category = FileCategory.all,
    this.mimeType,
    this.searchTerm,
    this.targetPath,
  });

  @override
  List<Object?> get props => [
        actionType,
        category,
        mimeType,
        searchTerm,
        targetPath,
      ];
}
