import 'package:flutter/foundation.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/database/app_database.dart';
import '../projects/projects_providers.dart';
import 'mind_map_layout.dart';
import 'mind_map_painter.dart';
import 'mindmap_providers.dart';
import 'node_detail_sheet.dart';
import 'node_widget.dart';

/// Cycling palette for project color assignment.
const List<Color> _projectPalette = [
  Color(0xFF007AFF),
  Color(0xFF34C759),
  Color(0xFFFF9500),
  Color(0xFFFF2D55),
  Color(0xFFAF52DE),
  Color(0xFF5AC8FA),
];

class MindMapScreen extends ConsumerStatefulWidget {
  const MindMapScreen({super.key});

  @override
  ConsumerState<MindMapScreen> createState() => _MindMapScreenState();
}

class _MindMapScreenState extends ConsumerState<MindMapScreen> {
  final int _navIndex = 2;
  final TransformationController _transformController =
      TransformationController();

  int? _selectedNoteId;
  bool _initialFitDone = false;

  /// Active filter: null = "All", 'strong', 'medium', or a project name.
  String? _activeFilter;

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  void _onNavTap(int index) {
    if (index == _navIndex) return;
    switch (index) {
      case 0:
        context.go('/');
      case 1:
        context.go('/projects');
    }
  }

  Map<int, Color> _buildProjectColorMap(List<Note> notes) {
    final map = <int, Color>{};
    int colorIndex = 0;
    for (final note in notes) {
      final pid = note.projectId;
      if (pid != null && !map.containsKey(pid)) {
        map[pid] = _projectPalette[colorIndex % _projectPalette.length];
        colorIndex++;
      }
    }
    return map;
  }

  double _filterMinStrength() {
    if (_activeFilter == 'strong') return 0.7;
    if (_activeFilter == 'medium') return 0.4;
    return 0.0;
  }

  void _fitToNodes(
    Map<int, (double, double)> positions,
    BuildContext context,
  ) {
    if (positions.isEmpty) return;
    final (minX, minY, maxX, maxY) = computeBoundingBox(positions);
    final size = MediaQuery.sizeOf(context);
    final viewportW = size.width;
    final viewportH = size.height - kToolbarHeight - kBottomNavigationBarHeight;
    const nodeRadius = 42.0;
    final contentW = (maxX - minX) + nodeRadius * 2;
    final contentH = (maxY - minY) + nodeRadius * 2;
    final scale = (contentW > 0 && contentH > 0)
        ? ((viewportW / contentW) < (viewportH / contentH)
                ? viewportW / contentW
                : viewportH / contentH) *
            0.85
        : 1.0;
    final clampedScale = scale.clamp(0.3, 1.5);
    final midX = (minX + maxX) / 2;
    final midY = (minY + maxY) / 2;
    final tx = viewportW / 2 - midX * clampedScale;
    final ty = viewportH / 2 - midY * clampedScale;
    final m = Matrix4.identity()
      ..translate(tx, ty)
      ..scale(clampedScale);
    _transformController.value = m;
  }

  void _animateTo(Note note, Map<int, (double, double)> positions) {
    final pos = positions[note.id];
    if (pos == null) return;
    final (nx, ny) = pos;
    final size = MediaQuery.sizeOf(context);
    final viewportW = size.width;
    final viewportH = size.height - kToolbarHeight - kBottomNavigationBarHeight;
    const scale = 1.2;
    final tx = viewportW / 2 - nx * scale;
    final ty = viewportH / 2 - ny * scale;
    final m = Matrix4.identity()
      ..translate(tx, ty)
      ..scale(scale);
    _transformController.value = m;
  }

  void _showNodeSheet(
    BuildContext context,
    Note note,
    List<Connection> connections,
    List<Note> allNotes,
    Map<int, (double, double)> positions,
    bool isDark,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => NodeDetailSheet(
        note: note,
        connections: connections,
        allNotes: allNotes,
        isDark: isDark,
        onConnectedNoteTap: (other) {
          setState(() => _selectedNoteId = other.id);
          _animateTo(other, positions);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.darkAccent : AppColors.accent;
    final navBg = isDark
        ? AppColors.darkSecondaryBackground
        : AppColors.secondaryBackground;
    final bgColor =
        isDark ? AppColors.darkBackground : AppColors.background;
    final labelColor = isDark ? AppColors.darkLabel : AppColors.label;
    final secondaryLabel =
        isDark ? AppColors.darkSecondaryLabel : AppColors.secondaryLabel;

    final notesAsync = ref.watch(allNotesProvider);
    final connectionsAsync = ref.watch(allConnectionsProvider);
    final projectsAsync = ref.watch(projectsWithCountProvider);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 16,
        title: Text(
          'Mind Map',
          style: AppTypography.title.copyWith(color: labelColor),
        ),
        centerTitle: false,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: navBg,
          border: Border(
            top: BorderSide(
              color:
                  isDark ? AppColors.darkSeparator : AppColors.separator,
              width: 0.5,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _navIndex,
          onTap: _onNavTap,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: accentColor,
          unselectedItemColor: secondaryLabel,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: 'Capture',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.folder_rounded),
              label: 'Projects',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bubble_chart_rounded),
              label: 'Mind Map',
            ),
          ],
        ),
      ),
      body: notesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (notes) {
          if (notes.isEmpty) {
            return _EmptyState(isDark: isDark);
          }

          return connectionsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (connections) {
              final projectColorMap = _buildProjectColorMap(notes);
              final positions = computeLayout(notes, connections);

              // Fit to nodes on first build only.
              if (!_initialFitDone) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!_initialFitDone) {
                    _initialFitDone = true;
                    _fitToNodes(positions, context);
                  }
                });
              }

              // Build project name → id map for filter chips using real project names.
              final projectIdToName = {
                for (final pwc in (projectsAsync.value ?? []))
                  pwc.project.id: pwc.project.name,
              };
              final projectNames = <String, int>{};
              for (final note in notes) {
                final pid = note.projectId;
                if (pid != null && !projectNames.containsValue(pid)) {
                  final name = projectIdToName[pid] ?? 'Project $pid';
                  projectNames[name] = pid;
                }
              }

              final hasConnections = connections.isNotEmpty;
              final minStrength = _filterMinStrength();

              // Determine if project filter is active.
              int? filterProjectId;
              if (_activeFilter != null &&
                  _activeFilter != 'strong' &&
                  _activeFilter != 'medium') {
                filterProjectId = projectNames[_activeFilter];
              }

              return Column(
                children: [
                  // Notes-only banner.
                  if (!hasConnections)
                    Container(
                      height: 40,
                      color: accentColor.withValues(alpha: 0.08),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Icon(Icons.auto_awesome,
                              size: 14, color: accentColor),
                          const SizedBox(width: 4),
                          Text(
                            'Connections will appear after AI analysis.',
                            style: TextStyle(fontSize: 13, color: accentColor),
                          ),
                        ],
                      ),
                    ),
                  // Filter row.
                  SizedBox(
                    height: 44,
                    child: _FilterRow(
                      activeFilter: _activeFilter,
                      projectNames: projectNames.keys.toList(),
                      hasConnections: hasConnections,
                      accentColor: accentColor,
                      isDark: isDark,
                      onFilterChanged: (f) =>
                          setState(() => _activeFilter = f),
                    ),
                  ),
                  // Canvas + zoom buttons.
                  Expanded(
                    child: Stack(
                      children: [
                        InteractiveViewer(
                          transformationController: _transformController,
                          minScale: 0.3,
                          maxScale: 3.0,
                          boundaryMargin: const EdgeInsets.all(200),
                          constrained: false,
                          child: SizedBox(
                            width: 2000,
                            height: 2000,
                            child: Stack(
                              children: [
                                // Painter for edges.
                                Positioned.fill(
                                  child: CustomPaint(
                                    painter: MindMapPainter(
                                      positions: positions,
                                      connections: connections,
                                      selectedNoteId: _selectedNoteId,
                                      filterMinStrength: minStrength,
                                      isDark: isDark,
                                    ),
                                  ),
                                ),
                                // Node widgets.
                                ...notes.map((note) {
                                  final pos = positions[note.id];
                                  if (pos == null) return const SizedBox.shrink();
                                  final (nx, ny) = pos;
                                  final isSelected =
                                      _selectedNoteId == note.id;
                                  final nodeSize = isSelected ? 84.0 : 72.0;
                                  final projectColor = note.projectId != null
                                      ? projectColorMap[note.projectId]
                                      : null;
                                  final dimmed = filterProjectId != null &&
                                      note.projectId != filterProjectId;
                                  return Positioned(
                                    left: nx - nodeSize / 2,
                                    top: ny - nodeSize / 2,
                                    child: NodeWidget(
                                      note: note,
                                      isSelected: isSelected,
                                      projectColor: projectColor,
                                      dimmed: dimmed,
                                      onTap: () {
                                        setState(() =>
                                            _selectedNoteId = note.id);
                                        _showNodeSheet(
                                          context,
                                          note,
                                          connections,
                                          notes,
                                          positions,
                                          isDark,
                                        );
                                      },
                                      isDark: isDark,
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),
                        // Zoom buttons (macOS only).
                        if (!kIsWeb && defaultTargetPlatform == TargetPlatform.macOS)
                          Positioned(
                            bottom: 16,
                            right: 16,
                            child: _ZoomButtons(
                              controller: _transformController,
                              isDark: isDark,
                              onReset: () => _fitToNodes(positions, context),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({
    required this.activeFilter,
    required this.projectNames,
    required this.hasConnections,
    required this.accentColor,
    required this.isDark,
    required this.onFilterChanged,
  });

  final String? activeFilter;
  final List<String> projectNames;
  final bool hasConnections;
  final Color accentColor;
  final bool isDark;
  final void Function(String?) onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final secondaryBg = isDark
        ? AppColors.darkSecondaryBackground
        : AppColors.secondaryBackground;
    final separator =
        isDark ? AppColors.darkSeparator : AppColors.separator;
    final labelColor =
        isDark ? AppColors.darkLabel : AppColors.label;

    final chips = <(String, String?)>[
      ('All', null),
      if (hasConnections) ...const [('Strong', 'strong'), ('Medium', 'medium')],
      ...projectNames.map((name) => (name, name)),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: chips.map((chip) {
          final (label, value) = chip;
          final isSelected = activeFilter == value;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onFilterChanged(value),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected ? accentColor : secondaryBg,
                  borderRadius: BorderRadius.circular(20),
                  border: isSelected
                      ? null
                      : Border.all(color: separator, width: 1),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: isSelected ? Colors.white : labelColor,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ZoomButtons extends StatelessWidget {
  const _ZoomButtons({
    required this.controller,
    required this.isDark,
    required this.onReset,
  });

  final TransformationController controller;
  final bool isDark;
  final VoidCallback onReset;

  void _zoom(double factor) {
    final current = controller.value.clone();
    final scale = current.getMaxScaleOnAxis();
    final newScale = (scale * factor).clamp(0.3, 3.0);
    final m = controller.value.clone();
    m.scale(newScale / scale);
    controller.value = m;
  }

  @override
  Widget build(BuildContext context) {
    final secondaryBg = isDark
        ? AppColors.darkSecondaryBackground
        : AppColors.secondaryBackground;
    final separator =
        isDark ? AppColors.darkSeparator : AppColors.separator;
    final labelColor =
        isDark ? AppColors.darkLabel : AppColors.label;

    Widget btn(IconData icon, VoidCallback onTap) => GestureDetector(
          onTap: onTap,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: secondaryBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: separator, width: 1),
            ),
            child: Icon(icon, size: 18, color: labelColor),
          ),
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        btn(Icons.add, () => _zoom(1.2)),
        const SizedBox(height: 8),
        btn(Icons.remove, () => _zoom(0.8)),
        const SizedBox(height: 8),
        btn(Icons.filter_center_focus, onReset),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final secondaryLabel =
        isDark ? AppColors.darkSecondaryLabel : AppColors.secondaryLabel;
    final labelColor = isDark ? AppColors.darkLabel : AppColors.label;
    final accentColor = isDark ? AppColors.darkAccent : AppColors.accent;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.account_tree, size: 48, color: secondaryLabel),
          const SizedBox(height: 12),
          Text(
            'No notes yet',
            style: AppTypography.title.copyWith(color: labelColor),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 260,
            child: Text(
              'Add notes in Capture to see them appear here.',
              style: AppTypography.body.copyWith(color: secondaryLabel),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => context.go('/'),
            style: ElevatedButton.styleFrom(
              backgroundColor: accentColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Go to Capture'),
          ),
        ],
      ),
    );
  }
}
