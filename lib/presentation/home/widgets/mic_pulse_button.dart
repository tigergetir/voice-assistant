import 'package:flutter/material.dart';
import '../../../core/theme/tokens/app_shadows.dart';
import '../../../core/utils/extensions/context_extensions.dart';

class MicPulseButton extends StatefulWidget {
  final bool isListening;
  final VoidCallback? onTap;
  final double size;

  const MicPulseButton({
    super.key,
    this.isListening = false,
    this.onTap,
    this.size = 160.0,
  });

  @override
  State<MicPulseButton> createState() => _MicPulseButtonState();
}

class _MicPulseButtonState extends State<MicPulseButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = widget.isListening
        ? const Color(0xFFFF3B30) // Dynamic Red when listening
        : context.colors.primary; // Electric Blue default

    return GestureDetector(
      onTap: widget.onTap,
      child: SizedBox(
        width: widget.size + 40,
        height: widget.size + 40,
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            final pulseScale = 1.0 + (_animationController.value * 0.08);
            final ringScale = 1.0 + (_animationController.value * 0.22);

            return Stack(
              alignment: Alignment.center,
              children: [
                // Outer Pulsing Neon Ring
                Transform.scale(
                  scale: ringScale,
                  child: Container(
                    width: widget.size,
                    height: widget.size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: primaryColor.withValues(
                        alpha: (1.0 - _animationController.value) * 0.2,
                      ),
                    ),
                  ),
                ),
                // Middle Glowing Ring
                Transform.scale(
                  scale: pulseScale,
                  child: Container(
                    width: widget.size - 20,
                    height: widget.size - 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: AppShadows.glow(
                        primaryColor,
                        opacity: widget.isListening ? 0.6 : 0.4,
                        blur: widget.isListening ? 30 : 20,
                      ),
                      gradient: RadialGradient(
                        colors: [
                          primaryColor.withValues(alpha: 0.9),
                          primaryColor.withValues(alpha: 0.3),
                        ],
                      ),
                    ),
                  ),
                ),
                // Inner Dark Core Button
                Container(
                  width: widget.size - 50,
                  height: widget.size - 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF0F0F12),
                    border: Border.all(
                      color: primaryColor,
                      width: 3.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.6),
                        blurRadius: 15,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      widget.isListening
                          ? Icons.mic_rounded
                          : Icons.mic_none_rounded,
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
