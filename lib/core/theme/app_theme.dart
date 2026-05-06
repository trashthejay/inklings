import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static const _cardRadius = Radius.circular(10);
  static const _sheetRadius = Radius.circular(14);

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final bg = isDark ? AppColors.darkBackground : AppColors.background;
    final secondaryBg = isDark
        ? AppColors.darkSecondaryBackground
        : AppColors.secondaryBackground;
    final labelColor = isDark ? AppColors.darkLabel : AppColors.label;
    final secondaryLabelColor =
        isDark ? AppColors.darkSecondaryLabel : AppColors.secondaryLabel;
    final accentColor = isDark ? AppColors.darkAccent : AppColors.accent;
    final separatorColor =
        isDark ? AppColors.darkSeparator : AppColors.separator;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: accentColor,
      onPrimary: Colors.white,
      secondary: accentColor,
      onSecondary: Colors.white,
      error: isDark ? AppColors.darkDestructive : AppColors.destructive,
      onError: Colors.white,
      surface: secondaryBg,
      onSurface: labelColor,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: bg,
      fontFamily: '.AppleSystemUIFont',
      textTheme: TextTheme(
        displayLarge: AppTypography.largeTitle.copyWith(color: labelColor),
        // headlineMedium drives SliverAppBar.large expanded title (Flutter source confirmed)
        headlineMedium: AppTypography.largeTitle.copyWith(color: labelColor),
        titleLarge: AppTypography.title.copyWith(color: labelColor),
        bodyMedium: AppTypography.body.copyWith(color: labelColor),
        bodySmall: AppTypography.caption.copyWith(color: secondaryLabelColor),
        labelSmall: AppTypography.badgeLabel,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        foregroundColor: labelColor,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        shadowColor: separatorColor,
        titleTextStyle: AppTypography.title.copyWith(color: labelColor),
      ),
      cardTheme: CardThemeData(
        color: secondaryBg,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(_cardRadius),
        ),
        margin: EdgeInsets.zero,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: secondaryBg,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topLeft: _sheetRadius,
            topRight: _sheetRadius,
          ),
        ),
        showDragHandle: false,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: secondaryBg,
        selectedItemColor: accentColor,
        unselectedItemColor: secondaryLabelColor,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: AppTypography.caption,
        unselectedLabelStyle: AppTypography.caption,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: const CircleBorder(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: InputBorder.none,
        filled: false,
        hintStyle: AppTypography.body.copyWith(color: secondaryLabelColor),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
      dividerColor: separatorColor,
      dividerTheme: DividerThemeData(color: separatorColor, thickness: 0.5),
      extensions: [
        _InklingsThemeExtension(
          tertiaryBackground:
              isDark ? AppColors.darkTertiaryBackground : AppColors.tertiaryBackground,
          success: isDark ? AppColors.darkSuccess : AppColors.success,
          warning: isDark ? AppColors.darkWarning : AppColors.warning,
          destructive: isDark ? AppColors.darkDestructive : AppColors.destructive,
          cardShadow: isDark ? AppColors.darkCardShadow : AppColors.cardShadow,
          cardShadowBlur: isDark ? 12.0 : 8.0,
          cardShadowOffset: isDark ? const Offset(0, 4) : const Offset(0, 2),
        ),
      ],
    );
  }
}

@immutable
class _InklingsThemeExtension
    extends ThemeExtension<_InklingsThemeExtension> {
  const _InklingsThemeExtension({
    required this.tertiaryBackground,
    required this.success,
    required this.warning,
    required this.destructive,
    required this.cardShadow,
    required this.cardShadowBlur,
    required this.cardShadowOffset,
  });

  final Color tertiaryBackground;
  final Color success;
  final Color warning;
  final Color destructive;
  final Color cardShadow;
  final double cardShadowBlur;
  final Offset cardShadowOffset;

  @override
  _InklingsThemeExtension copyWith({
    Color? tertiaryBackground,
    Color? success,
    Color? warning,
    Color? destructive,
    Color? cardShadow,
    double? cardShadowBlur,
    Offset? cardShadowOffset,
  }) =>
      _InklingsThemeExtension(
        tertiaryBackground: tertiaryBackground ?? this.tertiaryBackground,
        success: success ?? this.success,
        warning: warning ?? this.warning,
        destructive: destructive ?? this.destructive,
        cardShadow: cardShadow ?? this.cardShadow,
        cardShadowBlur: cardShadowBlur ?? this.cardShadowBlur,
        cardShadowOffset: cardShadowOffset ?? this.cardShadowOffset,
      );

  @override
  _InklingsThemeExtension lerp(
    ThemeExtension<_InklingsThemeExtension>? other,
    double t,
  ) {
    if (other is! _InklingsThemeExtension) return this;
    return _InklingsThemeExtension(
      tertiaryBackground:
          Color.lerp(tertiaryBackground, other.tertiaryBackground, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      destructive: Color.lerp(destructive, other.destructive, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
      cardShadowBlur:
          cardShadowBlur + (other.cardShadowBlur - cardShadowBlur) * t,
      cardShadowOffset: Offset.lerp(cardShadowOffset, other.cardShadowOffset, t)!,
    );
  }
}

// Convenience accessor
extension InklingsTheme on ThemeData {
  _InklingsThemeExtension get inklings =>
      extension<_InklingsThemeExtension>()!;
}
