import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/storage_keys.dart';
import '../../../core/kernel/kernel_provider.dart';
import '../../../core/theme/theme_notifier.dart';
import '../../../core/theme/tokens/app_radius.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../../core/utils/extensions/context_extensions.dart';
import '../../../core/utils/feedback/app_snackbar.dart';
import '../../../core/utils/logger/app_logger.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../features/action/entities/action_result_entity.dart';
import '../../../features/action/presentation/controllers/action_controller.dart';
import '../../../features/command/presentation/controllers/command_controller.dart';
import '../../../features/response/presentation/controllers/response_controller.dart';
import '../../../features/voice/presentation/controllers/voice_controller.dart';
import '../widgets/jarvis_header.dart';
import '../widgets/mic_pulse_button.dart';

class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});

  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView> {
  final TextEditingController _textInputController = TextEditingController();
  static const _channel = MethodChannel('com.jarvis.assistant/intent');
  bool _spotifyConnected = false;
  bool _continuousListeningEnabled = false;

  @override
  void initState() {
    super.initState();
    _checkSpotifyConnection();
    _restoreContinuousListeningPreference();
    // Debug-only: lets the native side feed in text as if it were a
    // finished voice-recognition result, for on-device testing without a
    // physical tap or spoken audio (see MainActivity.handleDebugSimulateVoice).
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'simulateVoiceCommand') {
        final text = (call.arguments as Map?)?['text'] as String? ?? '';
        if (text.isNotEmpty) {
          AppLogger.info('[DEBUG] Simulated voice command received: "$text"');
          _analyzeAndExecuteInput(text);
        }
      }
    });
  }

  Future<void> _checkSpotifyConnection() async {
    try {
      final connected =
          await _channel.invokeMethod<bool>('hasSpotifyToken') ?? false;
      if (mounted) setState(() => _spotifyConnected = connected);
    } catch (e) {
      AppLogger.warning('hasSpotifyToken check failed: $e');
    }
  }

  Future<void> _restoreContinuousListeningPreference() async {
    final enabled = ref
        .read(storageHelperProvider)
        .getBool(StorageKeys.wakeWordEnabled);
    if (enabled) {
      await _setContinuousListeningEnabled(true);
    }
  }

  /// A command capture session just ended — if continuous listening mode is
  /// still on, immediately start the next one so the user never has to touch
  /// the mic button.
  Future<void> _resumeContinuousListeningIfEnabled() async {
    if (!mounted || !_continuousListeningEnabled) return;
    await ref.read(voiceControllerProvider.notifier).startListening();
  }

  Future<void> _setContinuousListeningEnabled(bool enabled) async {
    final voiceController = ref.read(voiceControllerProvider.notifier);
    if (enabled) {
      if (!ref.read(voiceControllerProvider).hasPermission) {
        await voiceController.requestPermission();
        if (!ref.read(voiceControllerProvider).hasPermission) {
          if (mounted) {
            AppSnackBar.showError(
              context,
              'Sürekli dinleme için mikrofon izni gerekli.',
            );
          }
          return;
        }
      }
    }

    if (mounted) setState(() => _continuousListeningEnabled = enabled);
    await ref
        .read(storageHelperProvider)
        .setBool(StorageKeys.wakeWordEnabled, enabled);

    if (enabled) {
      if (!ref.read(voiceControllerProvider).isListening) {
        await voiceController.startListening();
      }
    } else {
      if (ref.read(voiceControllerProvider).isListening) {
        await voiceController.stopListening();
      }
    }
  }

  @override
  void dispose() {
    _textInputController.dispose();
    super.dispose();
  }

  Future<void> _connectSpotify() async {
    try {
      AppLogger.info('Triggering Spotify login...');
      final result = await _channel.invokeMethod<bool>('spotifyLogin') ?? false;
      if (mounted) {
        setState(() => _spotifyConnected = result);
        if (result) {
          AppSnackBar.showSuccess(
            context,
            'Spotify baglandi! Artik sarkilar otomatik calar.',
          );
        } else {
          AppSnackBar.showError(context, 'Spotify baglantisi iptal edildi.');
        }
      }
    } catch (e) {
      AppLogger.error('Spotify login error', e);
      if (mounted) AppSnackBar.showError(context, 'Spotify baglanti hatasi.');
    }
  }

  void _submitCommand() {
    final text = _textInputController.text.trim();
    AppLogger.info('Submit button pressed. Text: "$text"');
    if (text.isEmpty) {
      AppLogger.info('Submit ignored: empty text.');
      return;
    }
    _textInputController.clear();
    FocusScope.of(context).unfocus();
    _analyzeAndExecuteInput(text);
  }

  Future<void> _analyzeAndExecuteInput(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    AppLogger.info('Analyzing command: "$trimmed"');

    ActionResultEntity? actionResult;
    try {
      // 1. Analyze text in Command Engine
      final commandResult = ref
          .read(commandControllerProvider.notifier)
          .processText(trimmed);
      AppLogger.info(
        'Command analyzed: ${commandResult.intentCode} (confidence: ${commandResult.confidence})',
      );

      // 2. Generate natural response & trigger TTS
      ref
          .read(responseControllerProvider.notifier)
          .generateResponse(commandResult);

      // 3. Dispatch & execute system action in Action Engine
      actionResult = await ref
          .read(actionControllerProvider.notifier)
          .executeAction(commandResult);
      AppLogger.info(
        'Action result: ${actionResult.status} - ${actionResult.message}',
      );
    } catch (e, st) {
      AppLogger.error('Error executing command: $trimmed', e);
      AppLogger.error('Stack: $st', null);
    }

    if (!mounted) return;
    if (actionResult != null) {
      if (actionResult.success) {
        AppSnackBar.showSuccess(context, actionResult.message);
      } else {
        AppSnackBar.showWarning(context, actionResult.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Ensure ApplicationKernel is booted
    ref.watch(applicationKernelProvider);

    final voiceState = ref.watch(voiceControllerProvider);
    final voiceController = ref.read(voiceControllerProvider.notifier);
    final responseState = ref.watch(responseControllerProvider);

    // Listen to voice recognition results and auto-analyze + execute when STT delivers text
    ref.listen(voiceControllerProvider, (previous, next) {
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        AppSnackBar.showError(context, next.errorMessage!);
      }
      // Only act once the sentence is actually finished — partial results
      // change on every word and would otherwise fire the command pipeline
      // repeatedly with half-spoken text (e.g. "tarkan", then "tarkan kuzu",
      // then "tarkan kuzu kuzu çal").
      if (next.recognizedText.isNotEmpty &&
          next.isFinalResult &&
          (next.recognizedText != previous?.recognizedText ||
              !(previous?.isFinalResult ?? false))) {
        _analyzeAndExecuteInput(next.recognizedText);
      }
      // Command capture just ended — immediately start the next one if
      // continuous listening mode is still on.
      if (previous?.isListening == true && !next.isListening) {
        _resumeContinuousListeningIfEnabled();
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0C), // Minimalist Dark Obsidian
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: AppSpacing.paddingLg,
              // The keyboard shrinks the available height when the text field
              // is focused; a plain Column with Spacer()s would overflow by a
              // few pixels in that case. Giving the Column a minHeight (instead
              // of letting it assume the full, un-shrunk screen height) and
              // wrapping it in a scroll view means it degrades to scrolling
              // instead of overflowing whenever content doesn't fit.
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        // Spotify Status Bar — always visible
                        GestureDetector(
                          onTap: _spotifyConnected ? null : _connectSpotify,
                          child: Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: _spotifyConnected
                                    ? [
                                        const Color(0xFF1DB954),
                                        const Color(0xFF158a3e),
                                      ]
                                    : [
                                        const Color(0xFF2a1a00),
                                        const Color(0xFF3d2500),
                                      ],
                              ),
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(
                                color: _spotifyConnected
                                    ? const Color(0xFF1DB954)
                                    : const Color(0xFFFF9500),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _spotifyConnected
                                      ? Icons.music_note_rounded
                                      : Icons.link_off_rounded,
                                  color: _spotifyConnected
                                      ? Colors.white
                                      : const Color(0xFFFF9500),
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _spotifyConnected
                                        ? 'Spotify bagli — otomatik calma aktif'
                                        : 'Spotify bagla — otomatik calma icin dokun',
                                    style: TextStyle(
                                      color: _spotifyConnected
                                          ? Colors.white
                                          : const Color(0xFFFF9500),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (!_spotifyConnected)
                                  const Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    color: Color(0xFFFF9500),
                                    size: 14,
                                  ),
                              ],
                            ),
                          ),
                        ),

                        // Continuous (hands-free) Listening Toggle — always visible
                        GestureDetector(
                          onTap: () => _setContinuousListeningEnabled(
                            !_continuousListeningEnabled,
                          ),
                          child: Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: _continuousListeningEnabled
                                  ? const Color(
                                      0xFF1DB954,
                                    ).withValues(alpha: 0.12)
                                  : Colors.white.withValues(alpha: 0.04),
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(
                                color: _continuousListeningEnabled
                                    ? const Color(0xFF1DB954)
                                    : Colors.white24,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _continuousListeningEnabled
                                      ? Icons.mic_rounded
                                      : Icons.mic_off_rounded,
                                  color: _continuousListeningEnabled
                                      ? const Color(0xFF1DB954)
                                      : Colors.white54,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _continuousListeningEnabled
                                        ? 'Sürekli dinleme açık — mikrofona basmadan konuşun'
                                        : 'Sürekli dinleme kapalı — açmak için dokunun',
                                    style: TextStyle(
                                      color: _continuousListeningEnabled
                                          ? const Color(0xFF1DB954)
                                          : Colors.white54,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Switch(
                                  value: _continuousListeningEnabled,
                                  activeTrackColor: const Color(0xFF1DB954),
                                  onChanged: _setContinuousListeningEnabled,
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Top Header (JARVIS ONLINE)
                        const JarvisHeader(),
                      ],
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Centered Animated Mic Pulse Button
                        MicPulseButton(
                          isListening: voiceState.isListening,
                          size: 160,
                          onTap: () async {
                            if (voiceState.isListening) {
                              // Tapping mic mid-session is a "stop" — also
                              // turn continuous mode off so it doesn't
                              // immediately restart listening right back up.
                              if (_continuousListeningEnabled) {
                                await _setContinuousListeningEnabled(false);
                              } else {
                                await voiceController.stopListening();
                              }
                            } else {
                              if (!voiceState.hasPermission) {
                                await voiceController.requestPermission();
                              }
                              await voiceController.startListening();
                            }
                          },
                        ),

                        // Dynamic Status / Response Bubble (Shown when listening or responding)
                        if (voiceState.isListening ||
                            (responseState != null &&
                                responseState.displayMessage.isNotEmpty))
                          Padding(
                            padding: const EdgeInsets.only(top: 24.0),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              child: voiceState.isListening
                                  ? Container(
                                      key: const ValueKey('listening'),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(
                                          0xFFFF3B30,
                                        ).withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.circular,
                                        ),
                                        border: Border.all(
                                          color: const Color(
                                            0xFFFF3B30,
                                          ).withValues(alpha: 0.4),
                                        ),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.graphic_eq_rounded,
                                            color: Color(0xFFFF3B30),
                                            size: 18,
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            'Sizi dinliyorum...',
                                            style: TextStyle(
                                              color: Color(0xFFFF3B30),
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  : Container(
                                      key: const ValueKey('response'),
                                      constraints: const BoxConstraints(
                                        maxWidth: 340,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: context.colors.surface,
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.md,
                                        ),
                                        border: Border.all(
                                          color:
                                              context.customColors.cardBorder,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: context.colors.primary
                                                .withValues(alpha: 0.1),
                                            blurRadius: 16,
                                            spreadRadius: 1,
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        responseState!.displayMessage,
                                        textAlign: TextAlign.center,
                                        style: context.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: Colors.white,
                                              fontSize: 14,
                                              height: 1.4,
                                            ),
                                      ),
                                    ),
                            ),
                          ),
                      ],
                    ),
                    // Text Command Input Bar at bottom
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            controller: _textInputController,
                            hintText: 'Veya bir komut yazın (örn: Opera aç)...',
                            prefixIcon: const Icon(
                              Icons.keyboard_outlined,
                              size: 20,
                            ),
                            onSubmitted: (text) {
                              _analyzeAndExecuteInput(text);
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          style: IconButton.styleFrom(
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.primary,
                          ),
                          icon: const Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          onPressed: _submitCommand,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
