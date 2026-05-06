import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/database/app_database.dart';
import '../../data/database/tables/projects_table.dart';
import 'projects_providers.dart';

void showCreateProjectSheet(BuildContext context, {Project? existing}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _CreateProjectSheet(existing: existing),
  );
}

const _swatchColors = [
  '#007AFF',
  '#34C759',
  '#FF9500',
  '#FF3B30',
  '#AF52DE',
  '#FF2D55',
  '#5AC8FA',
  '#FFCC00',
];

const _emojiSuggestions = [
  '💡', '🙏', '✍️', '💼', '🎨', '📖',
  '🧠', '⚡', '🌱', '❤️', '🔥', '⭐',
];

class _CreateProjectSheet extends ConsumerStatefulWidget {
  const _CreateProjectSheet({this.existing});

  final Project? existing;

  @override
  ConsumerState<_CreateProjectSheet> createState() =>
      _CreateProjectSheetState();
}

class _CreateProjectSheetState extends ConsumerState<_CreateProjectSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;

  late String _emoji;
  late String _colorHex;
  late ProjectCategory _category;

  bool _showEmojiSuggestions = false;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _descCtrl = TextEditingController(text: p?.description ?? '');
    _emoji = p?.emoji ?? '📁';
    _colorHex = p?.colorHex ?? _swatchColors[0];
    _category = p?.category ?? ProjectCategory.idea;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Color _toColor(String hex) {
    final clean = hex.replaceAll('#', '');
    return Color(int.tryParse('FF$clean', radix: 16) ?? 0xFF007AFF);
  }

  Future<void> _submit() async {
    final dao = ref.read(projectDaoProvider);
    if (widget.existing == null) {
      await dao.insertProject(
        ProjectsCompanion(
          name: Value(_nameCtrl.text.trim()),
          emoji: Value(_emoji),
          colorHex: Value(_colorHex),
          category: Value(_category),
          createdAt: Value(DateTime.now()),
          description: Value(
            _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
          ),
        ),
      );
    } else {
      await dao.updateProject(
        widget.existing!.copyWith(
          name: _nameCtrl.text.trim(),
          emoji: _emoji,
          colorHex: _colorHex,
          category: _category,
          description: Value(_descCtrl.text.trim().isEmpty
              ? null
              : _descCtrl.text.trim()),
        ),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg =
        isDark ? AppColors.darkSecondaryBackground : AppColors.secondaryBackground;
    final labelColor = isDark ? AppColors.darkLabel : AppColors.label;
    final secondaryLabel =
        isDark ? AppColors.darkSecondaryLabel : AppColors.secondaryLabel;
    final accentColor = isDark ? AppColors.darkAccent : AppColors.accent;
    final separatorColor =
        isDark ? AppColors.darkSeparator : AppColors.separator;
    final isEdit = widget.existing != null;

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.6,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: sheetBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
          ),
          child: Column(
            children: [
              // Drag handle
              Container(
                margin: const EdgeInsets.only(top: 8),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: secondaryLabel.withAlpha(80),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header row
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        'Cancel',
                        style: AppTypography.body.copyWith(color: secondaryLabel),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        isEdit ? 'Edit Project' : 'Create Project',
                        style: AppTypography.body.copyWith(
                          color: labelColor,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    ValueListenableBuilder(
                      valueListenable: _nameCtrl,
                      builder: (_, value, __) {
                        final enabled = value.text.trim().isNotEmpty;
                        return TextButton(
                          onPressed: enabled ? _submit : null,
                          child: Text(
                            isEdit ? 'Save Changes' : 'Create Project',
                            style: AppTypography.body.copyWith(
                              color: enabled ? accentColor : secondaryLabel,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              Divider(color: separatorColor, thickness: 0.5, height: 16),

              // Scrollable content
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  children: [
                    // Emoji + Name row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () => setState(
                            () => _showEmojiSuggestions = !_showEmojiSuggestions,
                          ),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: _toColor(_colorHex).withAlpha(30),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Text(_emoji,
                                style: const TextStyle(fontSize: 24)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _nameCtrl,
                            autofocus: true,
                            style: AppTypography.body.copyWith(color: labelColor),
                            decoration: InputDecoration(
                              hintText: 'Project name',
                              hintStyle: AppTypography.body
                                  .copyWith(color: secondaryLabel),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Emoji suggestions
                    if (_showEmojiSuggestions) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 44,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _emojiSuggestions.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (_, i) {
                            final e = _emojiSuggestions[i];
                            return GestureDetector(
                              onTap: () => setState(() {
                                _emoji = e;
                                _showEmojiSuggestions = false;
                              }),
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: _toColor(_colorHex).withAlpha(20),
                                  borderRadius: BorderRadius.circular(10),
                                  border: _emoji == e
                                      ? Border.all(
                                          color: _toColor(_colorHex),
                                          width: 2,
                                        )
                                      : null,
                                ),
                                alignment: Alignment.center,
                                child: Text(e,
                                    style: const TextStyle(fontSize: 22)),
                              ),
                            );
                          },
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),
                    Divider(color: separatorColor, thickness: 0.5, height: 1),
                    const SizedBox(height: 20),

                    // Color picker
                    Text(
                      'Color',
                      style: AppTypography.caption.copyWith(
                        color: secondaryLabel,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: _swatchColors.map((hex) {
                        final color = _toColor(hex);
                        final selected = _colorHex == hex;
                        return GestureDetector(
                          onTap: () => setState(() => _colorHex = hex),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: selected
                                  ? Border.all(
                                      color: color,
                                      width: 2.5,
                                      strokeAlign: BorderSide.strokeAlignOutside,
                                    )
                                  : null,
                            ),
                            child: selected
                                ? const Icon(Icons.check_rounded,
                                    color: Colors.white, size: 18)
                                : null,
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 20),
                    Divider(color: separatorColor, thickness: 0.5, height: 1),
                    const SizedBox(height: 20),

                    // Category picker
                    Text(
                      'Category',
                      style: AppTypography.caption.copyWith(
                        color: secondaryLabel,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 36,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: ProjectCategory.values.map((cat) {
                          final selected = _category == cat;
                          final color = _toColor(_colorHex);
                          return GestureDetector(
                            onTap: () => setState(() => _category = cat),
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? color.withAlpha(30)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: selected ? color : separatorColor,
                                  width: selected ? 1.5 : 0.5,
                                ),
                              ),
                              child: Text(
                                '${_catEmoji(cat)} ${_catLabel(cat)}',
                                style: AppTypography.caption.copyWith(
                                  color: selected ? color : secondaryLabel,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 20),
                    Divider(color: separatorColor, thickness: 0.5, height: 1),
                    const SizedBox(height: 20),

                    // Description
                    Text(
                      'Description (optional)',
                      style: AppTypography.caption.copyWith(
                        color: secondaryLabel,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _descCtrl,
                      maxLines: 3,
                      style: AppTypography.body.copyWith(color: labelColor),
                      decoration: InputDecoration(
                        hintText: 'What is this project about?',
                        hintStyle:
                            AppTypography.body.copyWith(color: secondaryLabel),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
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

  static String _catEmoji(ProjectCategory cat) => switch (cat) {
        ProjectCategory.idea => '💡',
        ProjectCategory.prayer => '🙏',
        ProjectCategory.work => '💼',
        ProjectCategory.writing => '✍️',
        ProjectCategory.imagination => '🎨',
        ProjectCategory.task => '⚡',
        ProjectCategory.thought => '🧠',
        ProjectCategory.custom => '⭐',
      };

  static String _catLabel(ProjectCategory cat) => switch (cat) {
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
