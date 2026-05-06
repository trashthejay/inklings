import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/database/app_database.dart';

class NodeWidget extends StatelessWidget {
  const NodeWidget({
    super.key,
    required this.note,
    required this.isSelected,
    required this.projectColor,
    required this.dimmed,
    required this.onTap,
    required this.isDark,
  });

  final Note note;
  final bool isSelected;
  final Color? projectColor;
  final bool dimmed;
  final VoidCallback onTap;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final accent = isDark ? AppColors.darkAccent : AppColors.accent;
    final secondaryBg =
        isDark ? AppColors.darkSecondaryBackground : AppColors.secondaryBackground;
    final separator = isDark ? AppColors.darkSeparator : AppColors.separator;
    final labelColor = isDark ? AppColors.darkLabel : AppColors.label;

    Color fill;
    Color border;
    double borderWidth;

    if (isSelected) {
      fill = accent.withValues(alpha: 0.12);
      border = accent;
      borderWidth = 2.5;
    } else if (projectColor != null) {
      fill = projectColor!.withValues(alpha: 0.15);
      border = projectColor!;
      borderWidth = 1.5;
    } else {
      fill = secondaryBg;
      border = separator;
      borderWidth = 1.0;
    }

    final size = isSelected ? 84.0 : 72.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fill,
        border: Border.all(color: border, width: borderWidth),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Opacity(
        opacity: dimmed ? 0.2 : 1.0,
        child: GestureDetector(
          onTap: onTap,
          child: Center(
            child: note.content.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      note.content.length > 20
                          ? note.content.substring(0, 20)
                          : note.content,
                      style: AppTypography.badgeLabel.copyWith(
                        fontSize: 11,
                        color: labelColor,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
