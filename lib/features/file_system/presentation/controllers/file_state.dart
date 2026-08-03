import 'package:equatable/equatable.dart';
import '../../domain/entities/file_result.dart';
import '../../domain/entities/jarvis_file_entity.dart';

class FileState extends Equatable {
  final JarvisFileEntity? lastOpenedFile;
  final FileResult? lastResult;
  final bool isLoading;
  final String? lastQuery;

  const FileState({
    this.lastOpenedFile,
    this.lastResult,
    this.isLoading = false,
    this.lastQuery,
  });

  FileState copyWith({
    JarvisFileEntity? lastOpenedFile,
    FileResult? lastResult,
    bool? isLoading,
    String? lastQuery,
  }) {
    return FileState(
      lastOpenedFile: lastOpenedFile ?? this.lastOpenedFile,
      lastResult: lastResult ?? this.lastResult,
      isLoading: isLoading ?? this.isLoading,
      lastQuery: lastQuery ?? this.lastQuery,
    );
  }

  @override
  List<Object?> get props => [
        lastOpenedFile,
        lastResult,
        isLoading,
        lastQuery,
      ];
}
