import 'package:equatable/equatable.dart';
import 'app_integration_action.dart';

class AppIntegrationResult extends Equatable {
  final bool success;
  final AppIntegrationAction action;
  final String packageName;
  final String message;
  final String? deepLinkUri;
  final Duration executionTime;
  final String? error;

  const AppIntegrationResult({
    required this.success,
    required this.action,
    required this.packageName,
    required this.message,
    this.deepLinkUri,
    this.executionTime = Duration.zero,
    this.error,
  });

  factory AppIntegrationResult.success({
    required AppIntegrationAction action,
    required String packageName,
    required String message,
    String? deepLinkUri,
    Duration executionTime = Duration.zero,
  }) {
    return AppIntegrationResult(
      success: true,
      action: action,
      packageName: packageName,
      message: message,
      deepLinkUri: deepLinkUri,
      executionTime: executionTime,
    );
  }

  factory AppIntegrationResult.failure({
    required AppIntegrationAction action,
    required String packageName,
    required String message,
    String? error,
    Duration executionTime = Duration.zero,
  }) {
    return AppIntegrationResult(
      success: false,
      action: action,
      packageName: packageName,
      message: message,
      error: error,
      executionTime: executionTime,
    );
  }

  @override
  List<Object?> get props => [
        success,
        action,
        packageName,
        message,
        deepLinkUri,
        executionTime,
        error,
      ];
}
