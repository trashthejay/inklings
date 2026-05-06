import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/database/app_database.dart';
import '../../services/ai_classification_service.dart';
import '../../services/settings_service.dart';
import '../capture/capture_providers.dart';

typedef _Suggestion = ({Project project, double confidence});

void showSortNoteSheet(
  BuildContext context, {
  required WidgetRef ref,
  required Note note,
  required List<Project> allProjects,
  bool showAiSuggestions = true,
  required void Function(int projectId, double? confidence) onProjectSelected,
  required VoidCallback onLeaveUnclassified,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _SortNoteSheet(
      note: note,
      allProjects: allProjects,
      showAiSuggestions: showAiSuggestions,
      onProjectSelected: onProjectSelected,
      onLeaveUnclassified: onLeaveUnclassified,
    ),
  );
}

class _SortNoteSheet extends StatefulWidget {
  const _SortNoteSheet({
    required this.note,
    required this.allProjects,
    required this.showAiSuggestions,
    required this.onProjectSelected,
    required this.onLeaveUnclassified,
  });

  final Note note;
  final List<Project> allProjects;
  final bool showAiSuggestions;
  final void Function(int projectId, double? confidence) onProjectSelected;
  final VoidCallback onLeaveUnclassified;

  @override
  State<_SortNoteSheet> createState() => _SortNoteSheetState();
}

class _SortNoteSheetState extends State<_SortNoteSheet> {
  List<_Suggestion>? _suggestions;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.showAiSuggestions) _loadSuggestions();
  }

  Future<void> _loadSuggestions() async {
    final apiKey = await SettingsService.getApiKey();
    if (apiKey == null || !mounted) {
      setState(() => _suggestions = []);
      return;
    }
    setState(() => _loading = true);
    final results = await AiClassificationService.classify(
      noteContent: widget.note.content,
      projects: widget.allProjects,
      apiKey: apiKey,
    );
    if (!mounted) return;
    setState(() {
      _suggestions = results
          .take(3)
          .map((r) => (project: r.project, confidence: r.confidence))
          .toList();
      _loading = false;
    });
  }

  Color _hexToColor(String hex) {
    final clean = hex.replaceAll('#', '');
    return Color(int.tryParse('FF$clean', radix: 16) ?? 0xFF007AFF);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? AppColors.darkSecondaryBackground : AppColors.secondaryBackground;
    final labelColor = isDark ? AppColors.darkLabel : AppColors.label;
    final secondaryLabel =
        isDark ? AppColors.darkSecondaryLabel : AppColors.secondaryLabel;
    final accentColor = isDark ? AppColors.darkAccent : AppColors.accent;
    final separatorColor =
        isDark ? AppColors.darkSeparator : AppColors.separator;

    final preview = widget.note.content.length > 80
        ? '${widget.note.content.substring(0, 80)}…'
        : widget.note.content;

    return DraggableScrollableSheet(
      initialChildSize: 0.55,
      minChildSize: 0.4,
      maxChildSize: 0.85,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 8),
                width: 32,
                height: 4,
                decoration: BoxDecoration(
                  color: secondaryLabel.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                  children: [
                    Text(
                      'Sort this note',
                      style: AppTypography.title.copyWith(color: labelColor),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '"$preview"',
                      style: AppTypography.body.copyWith(
                        color: secondaryLabel,
                        fontStyle: FontStyle.italic,
                        fontSize: 15,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 16),
                    Divider(color: separatorColor, thickness: 0.5, height: 1),
                    const SizedBox(height: 16),

                    // AI suggestions
                    if (widget.showAiSuggestions) ...[
                      Text(
                        'AI SUGGESTIONS',
                        style: AppTypography.caption.copyWith(
                          color: secondaryLabel,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_loading)
                        const Center(child: CircularProgressIndicator())
                      else if (_suggestions?.isEmpty ?? true)
                        Text(
                          'No suggestions available.',
                          style: AppTypography.body.copyWith(
                              color: secondaryLabel),
                        )
                      else
                        ..._suggestions!.asMap().entries.map((entry) {
                          final i = entry.key;
                          final s = entry.value;
                          final isTop = i == 0;
                          final projectColor = _hexToColor(s.project.colorHex);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: GestureDetector(
                              onTap: () {
                                HapticFeedback.mediumImpact();
                                Navigator.of(context).pop();
                                widget.onProjectSelected(
                                    s.project.id, s.confidence);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.darkBackground
                                      : AppColors.background,
                                  borderRadius: BorderRadius.circular(10),
                                  border: isTop
                                      ? Border(
                                          left: BorderSide(
                                              color: projectColor, width: 3))
                                      : Border.all(
                                          color: separatorColor, width: 0.5),
                                ),
                                child: Row(
                                  children: [
                                    Text(s.project.emoji,
                                        style:
                                            const TextStyle(fontSize: 18)),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            s.project.name,
                                            style:
                                                AppTypography.body.copyWith(
                                              color: labelColor,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          if (isTop)
                                            Text(
                                              'Top match',
                                              style:
                                                  AppTypography.caption.copyWith(
                                                color: accentColor,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '${(s.confidence * 100).round()}%',
                                      style: AppTypography.caption.copyWith(
                                          color: secondaryLabel),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      const SizedBox(height: 16),
                      Divider(
                          color: separatorColor, thickness: 0.5, height: 1),
                      const SizedBox(height: 16),
                    ],

                    // Manual project list
                    Text(
                      'OR CHOOSE A PROJECT',
                      style: AppTypography.caption.copyWith(
                        color: secondaryLabel,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...widget.allProjects.map((p) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Text(p.emoji,
                              style: const TextStyle(fontSize: 20)),
                          title: Text(
                            p.name,
                            style:
                                AppTypography.body.copyWith(color: labelColor),
                          ),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            Navigator.of(context).pop();
                            widget.onProjectSelected(p.id, null);
                          },
                        )),
                    Divider(color: separatorColor, thickness: 0.5, height: 1),
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          widget.onLeaveUnclassified();
                        },
                        child: Text(
                          'Leave unclassified',
                          style: AppTypography.body
                              .copyWith(color: secondaryLabel),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Helper used by NoteCard to apply the project assignment and update the DB.
Future<void> applyProjectSelection(
  WidgetRef ref,
  Note note,
  int projectId,
  double? confidence,
) async {
  final noteDao = ref.read(noteDaoProvider);
  await noteDao.updateNote(
    note.copyWith(
      projectId: Value(projectId),
      aiConfidence:
          confidence != null ? Value(confidence) : const Value(null),
      aiSuggestionPending: false,
    ),
  );
}

Future<void> applyRemoveFromProject(WidgetRef ref, Note note) async {
  final noteDao = ref.read(noteDaoProvider);
  await noteDao.updateNote(
    note.copyWith(
      projectId: const Value(null),
      aiConfidence: const Value(null),
      aiSuggestionPending: false,
    ),
  );
}
