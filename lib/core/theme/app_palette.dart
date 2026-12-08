import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.sidebar,
    required this.chatBackground,
    required this.bubble,
    required this.accent,
    required this.onAccent,
    required this.secondaryText,
    required this.divider,
    required this.inputFill,
    required this.skeleton,
    required this.danger,
  });

  final Color sidebar;
  final Color chatBackground;
  final Color bubble;
  final Color accent;
  final Color onAccent;
  final Color secondaryText;
  final Color divider;
  final Color inputFill;
  final Color skeleton;
  final Color danger;

  static const AppPalette light = AppPalette(
    sidebar: AppColors.lightSidebar,
    chatBackground: AppColors.lightChat,
    bubble: AppColors.lightBubble,
    accent: AppColors.accent,
    onAccent: AppColors.white,
    secondaryText: AppColors.lightSecondary,
    divider: AppColors.lightDivider,
    inputFill: AppColors.lightInput,
    skeleton: AppColors.lightSkeleton,
    danger: AppColors.danger,
  );

  static const AppPalette dark = AppPalette(
    sidebar: AppColors.darkSidebar,
    chatBackground: AppColors.darkChat,
    bubble: AppColors.darkBubble,
    accent: AppColors.accent,
    onAccent: AppColors.white,
    secondaryText: AppColors.darkSecondary,
    divider: AppColors.darkDivider,
    inputFill: AppColors.darkInput,
    skeleton: AppColors.darkSkeleton,
    danger: AppColors.danger,
  );

  @override
  AppPalette copyWith({
    Color? sidebar,
    Color? chatBackground,
    Color? bubble,
    Color? accent,
    Color? onAccent,
    Color? secondaryText,
    Color? divider,
    Color? inputFill,
    Color? skeleton,
    Color? danger,
  }) {
    return AppPalette(
      sidebar: sidebar ?? this.sidebar,
      chatBackground: chatBackground ?? this.chatBackground,
      bubble: bubble ?? this.bubble,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      secondaryText: secondaryText ?? this.secondaryText,
      divider: divider ?? this.divider,
      inputFill: inputFill ?? this.inputFill,
      skeleton: skeleton ?? this.skeleton,
      danger: danger ?? this.danger,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      sidebar: Color.lerp(sidebar, other.sidebar, t) ?? sidebar,
      chatBackground:
          Color.lerp(chatBackground, other.chatBackground, t) ?? chatBackground,
      bubble: Color.lerp(bubble, other.bubble, t) ?? bubble,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      onAccent: Color.lerp(onAccent, other.onAccent, t) ?? onAccent,
      secondaryText:
          Color.lerp(secondaryText, other.secondaryText, t) ?? secondaryText,
      divider: Color.lerp(divider, other.divider, t) ?? divider,
      inputFill: Color.lerp(inputFill, other.inputFill, t) ?? inputFill,
      skeleton: Color.lerp(skeleton, other.skeleton, t) ?? skeleton,
      danger: Color.lerp(danger, other.danger, t) ?? danger,
    );
  }
}
