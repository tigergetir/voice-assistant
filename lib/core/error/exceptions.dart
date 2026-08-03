abstract class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException(this.message, [this.statusCode]);

  @override
  String toString() => 'AppException: $message (code: $statusCode)';
}

class ServerException extends AppException {
  const ServerException([super.message = 'Sunucu ile iletişim kurulurken bir sorun oluştu.', super.statusCode]);
}

class CacheException extends AppException {
  const CacheException([super.message = 'Yerel önbellek işleminde hata oluştu.', super.statusCode]);
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'İnternet bağlantınızı kontrol ediniz.', super.statusCode]);
}

class ValidationException extends AppException {
  const ValidationException([super.message = 'Geçersiz veri girdisi.', super.statusCode]);
}

class PermissionException extends AppException {
  const PermissionException([super.message = 'Gerekli izin verilmedi.', super.statusCode]);
}
