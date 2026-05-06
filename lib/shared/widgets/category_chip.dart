import 'package:flutter/material.dart';

import '../../core/theme/app_typography.dart';
import '../../data/database/tables/projects_table.dart';

class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.category,
    required this.emoji,
    required this.color,
  });

  final ProjectCategory category;
  final String emoji;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
      ),
      alignment: Alignment.center,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          Text(
            _label(category),
            style: AppTypography.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _label(ProjectCategory cat) => switch (cat) {
        ProjectCategory.idea => 'Idea',
        ProjectCategory.prayer => 'Prayer',
        ProjectCategory.work => 'Work',
        ProjectCategory.writing => 'Writing',
        ProjectCategory.imagination => 'Imagination',
        ProjectCategory.task => 'Task',
        ProjectCategory.thought => 'Thought',
        ProjectCategory.custom => 'Custom',
      };
}
