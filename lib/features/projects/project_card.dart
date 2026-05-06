import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/database/app_database.dart';
import '../../data/database/tables/projects_table.dart';
import '../../shared/widgets/category_chip.dart';
import '../../shared/widgets/inklings_card.dart';

class ProjectCard extends StatelessWidget {
  const ProjectCard({super.key, required this.data});

  final ProjectWithNoteCount data;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final project = data.project;
    final projectColor = _hexToColor(project.colorHex);
    final labelColor = isDark ? AppColors.darkLabel : AppColors.label;
    final secondaryLabel =
        isDark ? AppColors.darkSecondaryLabel : AppColors.secondaryLabel;
    final noteCount = data.noteCount;

    return InklingsCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push('/projects/${project.id}'),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 4px left color border — clipped to card radius by InklingsCard
            Container(width: 4, color: projectColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top: emoji + name + accent bar
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              project.emoji,
                              style: const TextStyle(fontSize: 20),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                project.name,
                                style: AppTypography.body.copyWith(
                                  color: labelColor,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Container(height: 3, color: projectColor),
                      ],
                    ),

                    // Bottom: note count + category chip
                    Row(
                      children: [
                        Text(
                          '$noteCount ${noteCount == 1 ? 'note' : 'notes'}',
                          style: AppTypography.caption
                              .copyWith(color: secondaryLabel),
                        ),
                        const Spacer(),
                        CategoryChip(
                          category: project.category,
                          emoji: _categoryEmoji(project.category),
                          color: projectColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Color _hexToColor(String hex) {
    final clean = hex.replaceAll('#', '');
    return Color(int.tryParse('FF$clean', radix: 16) ?? 0xFF007AFF);
  }

  static String _categoryEmoji(ProjectCategory cat) => switch (cat) {
        ProjectCategory.idea => '💡',
        ProjectCategory.prayer => '🙏',
        ProjectCategory.work => '💼',
        ProjectCategory.writing => '✍️',
        ProjectCategory.imagination => '🎨',
        ProjectCategory.task => '⚡',
        ProjectCategory.thought => '🧠',
        ProjectCategory.custom => '⭐',
      };
}
