import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'create_project_sheet.dart';
import 'project_card.dart';
import 'projects_providers.dart';

class ProjectsScreen extends ConsumerStatefulWidget {
  const ProjectsScreen({super.key});

  @override
  ConsumerState<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends ConsumerState<ProjectsScreen> {
  final int _navIndex = 1;

  void _onNavTap(int index) {
    if (index == _navIndex) return;
    switch (index) {
      case 0:
        context.go('/');
      case 2:
        context.go('/mindmap');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.darkAccent : AppColors.accent;
    final navBg = isDark ? AppColors.darkSecondaryBackground : AppColors.secondaryBackground;
    final projects = ref.watch(projectsWithCountProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
            surfaceTintColor: Colors.transparent,
            title: Text(
              'Projects',
              style: TextStyle(
                color: isDark ? AppColors.darkLabel : AppColors.label,
              ),
            ),
            pinned: true,
          ),
          projects.when(
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => SliverFillRemaining(
              child: Center(child: Text('Error: $e')),
            ),
            data: (items) {
              if (items.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyState(
                    onCreateTap: () => showCreateProjectSheet(context),
                  ),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.45,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => ProjectCard(data: items[i]),
                    childCount: items.length,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showCreateProjectSheet(context),
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
        elevation: 4,
        child: const Icon(Icons.create_new_folder_rounded, size: 28),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: navBg,
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkSeparator : AppColors.separator,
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
          unselectedItemColor:
              isDark ? AppColors.darkSecondaryLabel : AppColors.secondaryLabel,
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
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreateTap});

  final VoidCallback onCreateTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryLabel =
        isDark ? AppColors.darkSecondaryLabel : AppColors.secondaryLabel;
    final accentColor = isDark ? AppColors.darkAccent : AppColors.accent;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.folder_open_rounded, size: 52, color: secondaryLabel),
        const SizedBox(height: 12),
        Text(
          'No projects yet',
          style: AppTypography.title.copyWith(
            color: isDark ? AppColors.darkLabel : AppColors.label,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Create a project to start organizing\nyour inklings',
          style: AppTypography.body.copyWith(color: secondaryLabel),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        TextButton(
          onPressed: onCreateTap,
          child: Text(
            'Create your first project',
            style: AppTypography.body.copyWith(color: accentColor),
          ),
        ),
      ],
    );
  }
}
