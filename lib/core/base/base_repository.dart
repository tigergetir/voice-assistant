import '../error/error_handler.dart';
import '../error/failures.dart';

abstract class BaseRepository {
  Future<Result<T>> safeCall<T>(Future<T> Function() action) async {
    try {
      final data = await action();
      return Success<T>(data);
    } catch (e, stackTrace) {
      final failure = ErrorHandler.handleException(e, stackTrace);
      return Error<T>(failure);
    }
  }
}

sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

final class Error<T> extends Result<T> {
  final Failure failure;
  const Error(this.failure);
}
