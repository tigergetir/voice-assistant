import '../../../app_integration/domain/platform/platform_intent_launcher.dart';
import '../../../app_integration/domain/registry/app_registry.dart';
import '../entities/intent_priority.dart';
import '../entities/intent_result.dart';
import '../entities/intent_type.dart';
import '../registry/deep_link_registry.dart';
import '../resolver/intent_resolver.dart';

class IntentRouter {
  final DeepLinkRegistry _deepLinkRegistry;
  final PlatformIntentLauncher _launcher;

  IntentRouter(
    this._deepLinkRegistry, [
    this._launcher = const PlatformIntentLauncher(),
  ]);

  Future<IntentResult> routeAndExecute(ResolvedIntentTarget resolvedTarget, AppRegistry appRegistry) async {
    final stopwatch = Stopwatch()..start();
    final cmd = resolvedTarget.command;

    // Stage 1: Deep Link
    if (cmd.packageName != null) {
      final deepLinkUri = _deepLinkRegistry.buildDeepLink(cmd.packageName!, cmd.intentType, cmd.params);
      if (deepLinkUri != null) {
        final launched = await _launcher.launchUri(deepLinkUri, fallbackUrl: cmd.fallbackWebUrl);
        stopwatch.stop();
        if (launched) {
          return IntentResult(
            success: true,
            intentType: cmd.intentType,
            priorityUsed: IntentPriority.deepLink,
            targetApplication: cmd.appName ?? cmd.packageName,
            uri: deepLinkUri,
            executionTime: stopwatch.elapsed,
            fallbackUsed: false,
            parameters: cmd.params,
          );
        }
      }
    }

    // Stage 2: Explicit Intent via Application Integration Handler
    if (cmd.packageName != null && resolvedTarget.isAppInstalled) {
      final handler = appRegistry.getHandler(cmd.packageName!);
      if (handler != null) {
        final launched = await _launcher.launchAppPackage(cmd.packageName!);
        stopwatch.stop();
        if (launched) {
          return IntentResult(
            success: true,
            intentType: cmd.intentType,
            priorityUsed: IntentPriority.explicitIntent,
            targetApplication: cmd.appName ?? cmd.packageName,
            executionTime: stopwatch.elapsed,
            fallbackUsed: false,
            parameters: cmd.params,
          );
        }
      }
    }

    // Stage 3: Implicit Intent (Settings, System Intents)
    if (cmd.intentType == IntentType.bluetooth ||
        cmd.intentType == IntentType.wifiSettings ||
        cmd.intentType == IntentType.settings) {
      stopwatch.stop();
      return IntentResult(
        success: true,
        intentType: cmd.intentType,
        priorityUsed: IntentPriority.implicitIntent,
        targetApplication: cmd.appName,
        executionTime: stopwatch.elapsed,
        fallbackUsed: false,
        parameters: cmd.params,
      );
    }

    // Stage 4: Share Intent
    if (cmd.intentType == IntentType.share) {
      stopwatch.stop();
      return IntentResult(
        success: true,
        intentType: cmd.intentType,
        priorityUsed: IntentPriority.shareIntent,
        targetApplication: cmd.appName,
        executionTime: stopwatch.elapsed,
        fallbackUsed: false,
        parameters: cmd.params,
      );
    }

    // Stage 5: Web Browser Fallback
    if (cmd.fallbackWebUrl != null) {
      final launched = await _launcher.launchUri(cmd.fallbackWebUrl!);
      stopwatch.stop();
      return IntentResult(
        success: launched,
        intentType: cmd.intentType,
        priorityUsed: IntentPriority.browser,
        targetApplication: cmd.appName,
        uri: cmd.fallbackWebUrl,
        executionTime: stopwatch.elapsed,
        fallbackUsed: true,
        error: launched ? null : 'Fallback web URL could not be opened.',
        parameters: cmd.params,
      );
    }

    stopwatch.stop();
    return IntentResult.failure(
      intentType: cmd.intentType,
      priorityUsed: IntentPriority.browser,
      targetApplication: cmd.appName,
      error: 'No suitable intent, deep link, or fallback found for command.',
      executionTime: stopwatch.elapsed,
    );
  }
}
