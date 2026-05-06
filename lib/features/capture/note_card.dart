import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/database/app_database.dart';
import '../../shared/widgets/ai_status_badge.dart';
import '../../shared/widgets/inklings_card.dart';
import '../classification/classified_action_sheet.dart';
import '../classification/sort_note_sheet.dart';
import '../projects/projects_providers.dart';
import 'capture_providers.dart';

class NoteCard extends ConsumerWidget {
  const NoteCard({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final destructiveColor =
        isDark ? AppColors.darkDestructive : AppColors.destructive;

    final status = _resolveStatus(note);

    return Dismissible(
      key: ValueKey(note.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: destructiveColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white, size: 22),
      ),
      onDismissed: (_) => ref.read(noteDaoProvider).deleteNote(note.id),
      child: InklingsCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              note.content,
              style: AppTypography.body.copyWith(
                color: isDark ? AppColors.darkLabel : AppColors.label,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                GestureDetector(
                  onTap: status == AiStatus.classifying
                      ? null
                      : () => _onBadgeTap(context, ref, status),
                  child: AiStatusBadge(
                    status: status,
                    projectName: _projectName(ref),
                  ),
                ),
                const Spacer(),
                Text(
                  _formatTime(note.createdAt),
                  style: AppTypography.caption.copyWith(
                    color: isDark
                        ? AppColors.darkSecondaryLabel
                        : AppColors.secondaryLabel,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String? _projectName(WidgetRef ref) {
    if (note.projectId == null) return null;
    final projects = ref.watch(projectsWithCountProvider).value ?? [];
    return projects
        .where((p) => p.project.id == note.projectId)
        .map((p) => p.project.name)
        .firstOrNull;
  }

  void _onBadgeTap(BuildContext context, WidgetRef ref, AiStatus status) {
    final allProjects = (ref.read(projectsWithCountProvider).value ?? [])
        .map((p) => p.project)
        .toList();

    if (status == AiStatus.classified) {
      final project = allProjects
          .where((p) => p.id == note.projectId)
          .firstOrNull;
      if (project == null) return;
      showClassifiedActionSheet(
        context,
        note: note,
        project: project,
        onMoveToProject: () => showSortNoteSheet(
          context,
          ref: ref,
          note: note,
          allProjects: allProjects,
          showAiSuggestions: false,
          onProjectSelected: (pid, conf) =>
              applyProjectSelection(ref, note, pid, conf),
          onLeaveUnclassified: () => applyRemoveFromProject(ref, note),
        ),
        onRemoveFromProject: () async {
          await applyRemoveFromProject(ref, note);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Removed from ${project.name}'),
                action: SnackBarAction(
                  label: 'Undo',
                  onPressed: () =>
                      applyProjectSelection(ref, note, project.id, note.aiConfidence),
                ),
              ),
            );
          }
        },
      );
      return;
    }

    // needsHelp or unclassified
    if (allProjects.isEmpty) {
      _showNoProjectsSheet(context);
      return;
    }

    showSortNoteSheet(
      context,
      ref: ref,
      note: note,
      allProjects: allProjects,
      showAiSuggestions: true,
      onProjectSelected: (pid, conf) =>
          applyProjectSelection(ref, note, pid, conf),
      onLeaveUnclassified: () {},
    );
  }

  void _showNoProjectsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.folder_open_rounded, size: 40),
              const SizedBox(height: 12),
              const Text('No projects yet',
                  style: TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              const Text(
                'Create a project first, then AI can sort your notes automatically.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Dismiss'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  AiStatus _resolveStatus(Note note) {
    if (note.aiSuggestionPending) return AiStatus.classifying;
    if (note.projectId != null) return AiStatus.classified;
    final conf = note.aiConfidence;
    if (conf != null && conf >= 0.50) return AiStatus.needsHelp;
    return AiStatus.unclassified;
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final noteDay = DateTime(dt.year, dt.month, dt.day);
    if (noteDay == today) return DateFormat('h:mm a').format(dt);
    return DateFormat('MMM d').format(dt);
  }
}
