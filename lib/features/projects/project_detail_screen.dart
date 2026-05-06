import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/database/app_database.dart';
import '../../data/database/tables/projects_table.dart';
import '../../shared/widgets/category_chip.dart';
import '../capture/note_card.dart';
import 'create_project_sheet.dart';
import 'projects_providers.dart';

class ProjectDetailScreen extends ConsumerWidget {
  const ProjectDetailScreen({super.key, required this.projectId});

  final int projectId;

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark ? AppColors.darkLabel : AppColors.label;
    final secondaryLabel =
        isDark ? AppColors.darkSecondaryLabel : AppColors.secondaryLabel;
    final bgColor = isDark ? AppColors.darkBackground : AppColors.background;
    final separatorColor =
        isDark ? AppColors.darkSeparator : AppColors.separator;

    final projectAsync = ref.watch(projectByIdProvider(projectId));
    final notesAsync = ref.watch(notesByProjectProvider(projectId));

    return projectAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Error: $e')),
      ),
      data: (project) {
        if (project == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Project not found')),
          );
        }

        final projectColor = _hexToColor(project.colorHex);

        return Scaffold(
          backgroundColor: bgColor,
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                backgroundColor: projectColor.withValues(alpha: 0.12),
                surfaceTintColor: Colors.transparent,
                pinned: true,
                title: Text(
                  '${project.emoji} ${project.name}',
                  style: AppTypography.title.copyWith(color: labelColor),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.more_vert_rounded),
                    onPressed: () =>
                        _showActionsSheet(context, ref, project),
                  ),
                ],
              ),

              // Project info card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSecondaryBackground
                          : AppColors.secondaryBackground,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CategoryChip(
                              category: project.category,
                              emoji: _categoryEmoji(project.category),
                              color: projectColor,
                            ),
                            const SizedBox(width: 12),
                            notesAsync.when(
                              loading: () => const SizedBox.shrink(),
                              error: (_, __) => const SizedBox.shrink(),
                              data: (notes) => Text(
                                '${notes.length} ${notes.length == 1 ? 'note' : 'notes'}',
                                style: AppTypography.caption
                                    .copyWith(color: secondaryLabel),
                              ),
                            ),
                          ],
                        ),
                        if (project.description != null &&
                            project.description!.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Divider(
                              color: separatorColor,
                              thickness: 0.5,
                              height: 1),
                          const SizedBox(height: 10),
                          Text(
                            project.description!,
                            style:
                                AppTypography.body.copyWith(color: labelColor),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),

              // Notes section header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                  child: Text(
                    'Notes',
                    style: AppTypography.title.copyWith(color: labelColor),
                  ),
                ),
              ),

              // Notes list
              notesAsync.when(
                loading: () => const SliverToBoxAdapter(
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => SliverToBoxAdapter(
                  child: Center(child: Text('Error: $e')),
                ),
                data: (notes) {
                  if (notes.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: _NotesEmptyState(color: secondaryLabel),
                    );
                  }
                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                    sliver: SliverList.separated(
                      itemCount: notes.length,
                      itemBuilder: (_, i) => NoteCard(note: notes[i]),
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showActionsSheet(
      BuildContext context, WidgetRef ref, Project project) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark
        ? AppColors.darkSecondaryBackground
        : AppColors.secondaryBackground;
    final labelColor = isDark ? AppColors.darkLabel : AppColors.label;
    final destructiveColor =
        isDark ? AppColors.darkDestructive : AppColors.destructive;

    showModalBottomSheet(
      context: context,
      backgroundColor: sheetBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_rounded),
              title: Text('Edit', style: TextStyle(color: labelColor)),
              onTap: () {
                Navigator.of(context).pop();
                showCreateProjectSheet(context, existing: project);
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_rounded, color: destructiveColor),
              title: Text('Delete',
                  style: TextStyle(color: destructiveColor)),
              onTap: () {
                Navigator.of(context).pop();
                _confirmDelete(context, ref, project);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(
      BuildContext context, WidgetRef ref, Project project) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final destructiveColor =
        isDark ? AppColors.darkDestructive : AppColors.destructive;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete ${project.emoji} ${project.name}?'),
        content: const Text(
          'This will remove the project. Your notes will be moved to Unclassified.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop(); // dismiss dialog
              if (context.mounted) Navigator.of(context).pop(); // leave detail screen before stream emits
              await _deleteProject(ref, project);
            },
            child: Text('Delete',
                style: TextStyle(color: destructiveColor)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteProject(WidgetRef ref, Project project) async {
    final noteDao = ref.read(noteDaoProvider);
    final projectDao = ref.read(projectDaoProvider);

    // Move all notes to unclassified
    final notes = await noteDao.getNotesByProject(project.id).first;
    for (final note in notes) {
      await noteDao.updateNote(note.copyWith(projectId: const Value(null)));
    }

    await projectDao.deleteProject(project.id);
  }
}

class _NotesEmptyState extends StatelessWidget {
  const _NotesEmptyState({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.note_add_rounded, size: 52, color: color),
        const SizedBox(height: 12),
        Text(
          'No notes yet',
          style: AppTypography.title.copyWith(color: color),
        ),
        const SizedBox(height: 8),
        Text(
          'Capture notes and they\'ll appear here\nonce classified to this project',
          style: AppTypography.body.copyWith(color: color),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
