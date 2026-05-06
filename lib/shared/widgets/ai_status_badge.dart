import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

enum AiStatus {
  classifying,
  classified,
  needsHelp,
  unclassified,
}

class AiStatusBadge extends StatelessWidget {
  const AiStatusBadge({
    super.key,
    required this.status,
    this.projectName,
  });

  final AiStatus status;

  /// Required when [status] is [AiStatus.classified].
  final String? projectName;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (label, bgColor, textColor) = _resolve(status, projectName, isDark);

    Widget badge = Container(
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: AppTypography.badgeLabel.copyWith(color: textColor),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );

    if (status == AiStatus.classifying) {
      badge = badge
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .fadeIn(
            duration: 800.ms,
            begin: 0.4,
            curve: Curves.easeInOut,
          );
    }

    return badge;
  }

  (String, Color, Color) _resolve(
    AiStatus status,
    String? projectName,
    bool isDark,
  ) =>
      switch (status) {
        AiStatus.classifying => (
            'Classifying…',
            isDark ? const Color(0xFF3A3A3C) : const Color(0xFFE5E5EA),
            isDark ? AppColors.darkSecondaryLabel : AppColors.secondaryLabel,
          ),
        AiStatus.classified => (
            'Added to ${projectName ?? 'Project'} ✓',
            isDark
                ? AppColors.darkSuccess.withValues(alpha: 0.2)
                : AppColors.success.withValues(alpha: 0.15),
            isDark ? AppColors.darkSuccess : AppColors.success,
          ),
        AiStatus.needsHelp => (
            'Help me sort this',
            isDark
                ? AppColors.darkWarning.withValues(alpha: 0.2)
                : AppColors.warning.withValues(alpha: 0.15),
            isDark ? AppColors.darkWarning : AppColors.warning,
          ),
        AiStatus.unclassified => (
            'Unclassified',
            isDark ? const Color(0xFF3A3A3C) : const Color(0xFFE5E5EA),
            isDark ? AppColors.darkSecondaryLabel : AppColors.secondaryLabel,
          ),
      };
}
