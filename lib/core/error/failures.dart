import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  final int? code;

  const Failure(this.message, [this.code]);

  @override
  List<Object?> get props => [message, code];
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Sunucu hatası.', super.code]);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Önbellek okuma/yazma hatası.', super.code]);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'İnternet bağlantısı mevcut değil.', super.code]);
}

class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'Doğrulama hatası.', super.code]);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Beklenmeyen bir hata oluştu.', super.code]);
}
