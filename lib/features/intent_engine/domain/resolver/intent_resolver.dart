import '../../../app_integration/domain/registry/app_registry.dart';
import '../parser/intent_parser.dart';

class ResolvedIntentTarget {
  final ParsedIntentCommand command;
  final bool isAppInstalled;
  final bool hasDeepLinkSupport;
  final bool hasHandlerSupport;

  const ResolvedIntentTarget({
    required this.command,
    required this.isAppInstalled,
    required this.hasDeepLinkSupport,
    required this.hasHandlerSupport,
  });
}

class IntentResolver {
  final AppRegistry _appRegistry;

  IntentResolver(this._appRegistry);

  ResolvedIntentTarget resolve(ParsedIntentCommand command) {
    if (command.packageName == null) {
      return ResolvedIntentTarget(
        command: command,
        isAppInstalled: false,
        hasDeepLinkSupport: false,
        hasHandlerSupport: false,
      );
    }

    final handler = _appRegistry.getHandler(command.packageName!);
    final isInstalled = handler?.appInfo.installed ?? true; // Default true in simulation unless explicitly uninstalled
    final supportsDeepLink = handler?.appInfo.supportsDeepLink ?? true;

    return ResolvedIntentTarget(
      command: command,
      isAppInstalled: isInstalled,
      hasDeepLinkSupport: supportsDeepLink,
      hasHandlerSupport: handler != null,
    );
  }
}
