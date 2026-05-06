import 'package:flutter/material.dart';

abstract final class AppColors {
  // ── Light ──────────────────────────────────────────────────────────────
  static const Color background = Color(0xFFF2F2F7);
  static const Color secondaryBackground = Color(0xFFFFFFFF);
  static const Color tertiaryBackground = Color(0xFFE5E5EA);
  static const Color accent = Color(0xFF007AFF);
  static const Color success = Color(0xFF34C759);
  static const Color warning = Color(0xFFFF9500);
  static const Color destructive = Color(0xFFFF3B30);
  static const Color label = Color(0xFF000000);
  static const Color secondaryLabel = Color(0xFF8E8E93);
  static const Color separator = Color(0xFFC6C6C8);
  static const Color cardShadow = Color(0x0F000000); // 6% black

  // ── Dark ───────────────────────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF1C1C1E);
  static const Color darkSecondaryBackground = Color(0xFF2C2C2E);
  static const Color darkTertiaryBackground = Color(0xFF3A3A3C);
  static const Color darkAccent = Color(0xFF0A84FF);
  static const Color darkSuccess = Color(0xFF30D158);
  static const Color darkWarning = Color(0xFFFF9F0A);
  static const Color darkDestructive = Color(0xFFFF453A);
  static const Color darkLabel = Color(0xFFFFFFFF);
  static const Color darkSecondaryLabel = Color(0xFF8D8D93);
  static const Color darkSeparator = Color(0xFF38383A);
  static const Color darkCardShadow = Color(0x33000000); // 20% black

  // ── Semantic helpers (brightness-aware) ───────────────────────────────
  static Color adaptiveBackground(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkBackground
          : background;

  static Color adaptiveSecondaryBackground(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkSecondaryBackground
          : secondaryBackground;

  static Color adaptiveAccent(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkAccent : accent;

  static Color adaptiveLabel(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkLabel : label;

  static Color adaptiveSecondaryLabel(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkSecondaryLabel
          : secondaryLabel;

  static Color adaptiveDestructive(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkDestructive
          : destructive;

  static Color adaptiveShadow(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkCardShadow
          : cardShadow;
}
