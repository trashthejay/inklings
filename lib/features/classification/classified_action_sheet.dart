import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/database/app_database.dart';

void showClassifiedActionSheet(
  BuildContext context, {
  required Note note,
  required Project project,
  required VoidCallback onMoveToProject,
  required VoidCallback onRemoveFromProject,
}) {
  final isDark =
      Theme.of(context).brightness == Brightness.dark;
  final bgColor =
      isDark ? AppColors.darkSecondaryBackground : AppColors.secondaryBackground;
  final labelColor = isDark ? AppColors.darkLabel : AppColors.label;
  final secondaryLabel =
      isDark ? AppColors.darkSecondaryLabel : AppColors.secondaryLabel;
  final destructiveColor =
      isDark ? AppColors.darkDestructive : AppColors.destructive;
  final separatorColor =
      isDark ? AppColors.darkSeparator : AppColors.separator;

  showModalBottomSheet(
    context: context,
    backgroundColor: bgColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
    ),
    builder: (_) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Added to ${project.emoji} ${project.name}',
              style: AppTypography.body.copyWith(
                color: labelColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (note.aiConfidence != null)
              Text(
                'AI was ${(note.aiConfidence! * 100).round()}% confident',
                style: AppTypography.caption.copyWith(color: secondaryLabel),
              ),
            const SizedBox(height: 16),
            Divider(color: separatorColor, thickness: 0.5, height: 1),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.drive_file_move_rounded, color: labelColor),
              title: Text(
                'Move to a different project',
                style: AppTypography.body.copyWith(color: labelColor),
              ),
              onTap: () {
                Navigator.of(context).pop();
                onMoveToProject();
              },
            ),
            Divider(color: separatorColor, thickness: 0.5, height: 1),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading:
                  Icon(Icons.folder_off_rounded, color: destructiveColor),
              title: Text(
                'Remove from project',
                style: AppTypography.body.copyWith(color: destructiveColor),
              ),
              onTap: () {
                Navigator.of(context).pop();
                onRemoveFromProject();
              },
            ),
            Divider(color: separatorColor, thickness: 0.5, height: 1),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'Cancel',
                  style: AppTypography.body.copyWith(color: secondaryLabel),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
