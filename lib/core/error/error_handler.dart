import '../utils/logger/app_logger.dart';
import 'exceptions.dart';
import 'failures.dart';

abstract final class ErrorHandler {
  static Failure handleException(Object exception, [StackTrace? stackTrace]) {
    AppLogger.error('ErrorHandler caught exception: $exception', exception, stackTrace);

    if (exception is ServerException) {
      return ServerFailure(exception.message, exception.statusCode);
    } else if (exception is CacheException) {
      return CacheFailure(exception.message, exception.statusCode);
    } else if (exception is NetworkException) {
      return NetworkFailure(exception.message, exception.statusCode);
    } else if (exception is ValidationException) {
      return ValidationFailure(exception.message, exception.statusCode);
    } else if (exception is AppException) {
      return UnknownFailure(exception.message, exception.statusCode);
    }

    return UnknownFailure(exception.toString());
  }
}
