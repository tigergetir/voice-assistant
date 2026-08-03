import 'package:equatable/equatable.dart';
import 'app_integration_action.dart';

class AppInfoEntity extends Equatable {
  final String packageName;
  final String applicationName;
  final String version;
  final bool installed;
  final bool launchable;
  final bool supportsShare;
  final bool supportsDeepLink;
  final List<AppIntegrationAction> supportedActions;
  final String? icon;

  const AppInfoEntity({
    required this.packageName,
    required this.applicationName,
    required this.version,
    this.installed = true,
    this.launchable = true,
    this.supportsShare = true,
    this.supportsDeepLink = true,
    required this.supportedActions,
    this.icon,
  });

  AppInfoEntity copyWith({
    String? packageName,
    String? applicationName,
    String? version,
    bool? installed,
    bool? launchable,
    bool? supportsShare,
    bool? supportsDeepLink,
    List<AppIntegrationAction>? supportedActions,
    String? icon,
  }) {
    return AppInfoEntity(
      packageName: packageName ?? this.packageName,
      applicationName: applicationName ?? this.applicationName,
      version: version ?? this.version,
      installed: installed ?? this.installed,
      launchable: launchable ?? this.launchable,
      supportsShare: supportsShare ?? this.supportsShare,
      supportsDeepLink: supportsDeepLink ?? this.supportsDeepLink,
      supportedActions: supportedActions ?? this.supportedActions,
      icon: icon ?? this.icon,
    );
  }

  @override
  List<Object?> get props => [
        packageName,
        applicationName,
        version,
        installed,
        launchable,
        supportsShare,
        supportsDeepLink,
        supportedActions,
        icon,
      ];
}
