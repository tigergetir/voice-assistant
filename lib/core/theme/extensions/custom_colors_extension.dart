import 'package:flutter/material.dart';

@immutable
class CustomColorsExtension extends ThemeExtension<CustomColorsExtension> {
  final Color cardBorder;
  final Color accentGlow;
  final Color chatBubbleUser;
  final Color chatBubbleAssistant;
  final Color successContainer;
  final Color warningContainer;
  final Color errorContainer;

  const CustomColorsExtension({
    required this.cardBorder,
    required this.accentGlow,
    required this.chatBubbleUser,
    required this.chatBubbleAssistant,
    required this.successContainer,
    required this.warningContainer,
    required this.errorContainer,
  });

  static const dark = CustomColorsExtension(
    cardBorder: Color(0x1AFFFFFF),
    accentGlow: Color(0x66007AFF),
    chatBubbleUser: Color(0xFF007AFF),
    chatBubbleAssistant: Color(0xFF1C1C1E),
    successContainer: Color(0x2634C759),
    warningContainer: Color(0x26FFCC00),
    errorContainer: Color(0x26FF3B30),
  );

  static const light = CustomColorsExtension(
    cardBorder: Color(0x1A000000),
    accentGlow: Color(0x33007AFF),
    chatBubbleUser: Color(0xFF007AFF),
    chatBubbleAssistant: Color(0xFFE5E5EA),
    successContainer: Color(0x2634C759),
    warningContainer: Color(0x26FFCC00),
    errorContainer: Color(0x26FF3B30),
  );

  @override
  CustomColorsExtension copyWith({
    Color? cardBorder,
    Color? accentGlow,
    Color? chatBubbleUser,
    Color? chatBubbleAssistant,
    Color? successContainer,
    Color? warningContainer,
    Color? errorContainer,
  }) {
    return CustomColorsExtension(
      cardBorder: cardBorder ?? this.cardBorder,
      accentGlow: accentGlow ?? this.accentGlow,
      chatBubbleUser: chatBubbleUser ?? this.chatBubbleUser,
      chatBubbleAssistant: chatBubbleAssistant ?? this.chatBubbleAssistant,
      successContainer: successContainer ?? this.successContainer,
      warningContainer: warningContainer ?? this.warningContainer,
      errorContainer: errorContainer ?? this.errorContainer,
    );
  }

  @override
  CustomColorsExtension lerp(ThemeExtension<CustomColorsExtension>? other, double t) {
    if (other is! CustomColorsExtension) return this;
    return CustomColorsExtension(
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      accentGlow: Color.lerp(accentGlow, other.accentGlow, t)!,
      chatBubbleUser: Color.lerp(chatBubbleUser, other.chatBubbleUser, t)!,
      chatBubbleAssistant: Color.lerp(chatBubbleAssistant, other.chatBubbleAssistant, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t)!,
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
      errorContainer: Color.lerp(errorContainer, other.errorContainer, t)!,
    );
  }
}
