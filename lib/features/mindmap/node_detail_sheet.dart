import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/database/app_database.dart';

class NodeDetailSheet extends StatelessWidget {
  const NodeDetailSheet({
    super.key,
    required this.note,
    required this.connections,
    required this.allNotes,
    required this.onConnectedNoteTap,
    required this.isDark,
  });

  final Note note;
  final List<Connection> connections;
  final List<Note> allNotes;
  final void Function(Note) onConnectedNoteTap;
  final bool isDark;

  List<(Connection, Note)> get _connectedNotes {
    final result = <(Connection, Note)>[];
    for (final conn in connections) {
      if (conn.noteIdA == note.id || conn.noteIdB == note.id) {
        final otherId =
            conn.noteIdA == note.id ? conn.noteIdB : conn.noteIdA;
        final other =
            allNotes.where((n) => n.id == otherId).firstOrNull;
        if (other != null) result.add((conn, other));
      }
    }
    result.sort((a, b) => b.$1.strength.compareTo(a.$1.strength));
    return result.take(3).toList();
  }

  @override
  Widget build(BuildContext context) {
    final accent = isDark ? AppColors.darkAccent : AppColors.accent;
    final secondaryLabel =
        isDark ? AppColors.darkSecondaryLabel : AppColors.secondaryLabel;
    final labelColor = isDark ? AppColors.darkLabel : AppColors.label;
    final bgColor =
        isDark ? AppColors.darkSecondaryBackground : AppColors.secondaryBackground;

    final connected = _connectedNotes;

    return DraggableScrollableSheet(
      initialChildSize: 0.35,
      minChildSize: 0.2,
      maxChildSize: 0.7,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              // Drag handle.
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(top: 8, bottom: 12),
                  decoration: BoxDecoration(
                    color: secondaryLabel.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // Note content.
              Text(
                note.content,
                style: AppTypography.body.copyWith(
                  fontSize: 17,
                  color: labelColor,
                ),
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),
              // Connected notes.
              if (connected.isNotEmpty) ...[
                Text(
                  'Connected to',
                  style: AppTypography.caption.copyWith(color: secondaryLabel),
                ),
                const SizedBox(height: 8),
                ...connected.map((pair) {
                  final (conn, other) = pair;
                  final initial = other.content.isNotEmpty
                      ? other.content[0].toUpperCase()
                      : '?';
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      radius: 10,
                      backgroundColor: accent.withValues(alpha: 0.15),
                      child: Text(
                        initial,
                        style: TextStyle(
                          fontSize: 10,
                          color: accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    title: Text(
                      other.content,
                      style:
                          AppTypography.caption.copyWith(color: labelColor),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${(conn.strength * 100).round()}% match',
                      style: AppTypography.caption.copyWith(
                        fontSize: 11,
                        color: secondaryLabel,
                      ),
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                      onConnectedNoteTap(other);
                    },
                  );
                }),
              ] else ...[
                Text(
                  'No connections yet',
                  style: AppTypography.caption.copyWith(
                    color: secondaryLabel,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
              // Open Note button.
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Done',
                    style: AppTypography.body.copyWith(color: accent),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
