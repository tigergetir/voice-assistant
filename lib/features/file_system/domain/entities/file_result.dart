import 'package:equatable/equatable.dart';
import 'jarvis_file_entity.dart';

class FileResult extends Equatable {
  final bool success;
  final String responseMessage;
  final Duration executionTime;
  final List<JarvisFileEntity> foundFiles;
  final String status;
  final String? errorMessage;

  const FileResult({
    required this.success,
    required this.responseMessage,
    required this.executionTime,
    this.foundFiles = const [],
    required this.status,
    this.errorMessage,
  });

  factory FileResult.successful({
    required String responseMessage,
    required Duration executionTime,
    List<JarvisFileEntity> foundFiles = const [],
  }) {
    return FileResult(
      success: true,
      responseMessage: responseMessage,
      executionTime: executionTime,
      foundFiles: foundFiles,
      status: 'SUCCESS',
    );
  }

  factory FileResult.failure({
    required String responseMessage,
    required String errorMessage,
    required Duration executionTime,
    String status = 'FAILED',
  }) {
    return FileResult(
      success: false,
      responseMessage: responseMessage,
      errorMessage: errorMessage,
      executionTime: executionTime,
      foundFiles: const [],
      status: status,
    );
  }

  @override
  List<Object?> get props => [
        success,
        responseMessage,
        executionTime,
        foundFiles,
        status,
        errorMessage,
      ];
}
