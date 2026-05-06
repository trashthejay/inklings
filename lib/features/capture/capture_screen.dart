import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'capture_modal.dart';
import 'capture_providers.dart';
import 'note_card.dart';

class CaptureScreen extends ConsumerStatefulWidget {
  const CaptureScreen({super.key});

  @override
  ConsumerState<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends ConsumerState<CaptureScreen> {
  int _navIndex = 0;

  void _onNavTap(int index) {
    if (index == _navIndex) return;
    setState(() => _navIndex = index);
    switch (index) {
      case 1:
        context.go('/projects');
      case 2:
        context.go('/mindmap');
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.darkAccent : AppColors.accent;
    final navBg =
        isDark ? AppColors.darkSecondaryBackground : AppColors.secondaryBackground;
    final todayNotes = ref.watch(todayNotesProvider); // AsyncValue<List<Note>>

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            backgroundColor:
                isDark ? AppColors.darkBackground : AppColors.background,
            surfaceTintColor: Colors.transparent,
            title: Text(
              'Inklings',
              style: TextStyle(
                color: isDark ? AppColors.darkLabel : AppColors.label,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_rounded),
                tooltip: 'Settings',
                color: isDark ? AppColors.darkLabel : AppColors.label,
                onPressed: () => context.push('/settings'),
              ),
            ],
            pinned: true,
          ),
          todayNotes.when(
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => SliverFillRemaining(
              child: Center(child: Text('Error: $e')),
            ),
            data: (notes) {
              if (notes.isEmpty) {
                return const SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyState(),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => showCaptureModal(context),
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
        elevation: 4,
        child: const Icon(Icons.add_rounded, size: 28),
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
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryLabel =
        isDark ? AppColors.darkSecondaryLabel : AppColors.secondaryLabel;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.lightbulb_outline, size: 52, color: secondaryLabel),
        const SizedBox(height: 12),
        Text(
          'Your ideas live here',
          style: AppTypography.title.copyWith(
            color: isDark ? AppColors.darkLabel : AppColors.label,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Tap + to capture your first inkling',
          style: AppTypography.body.copyWith(color: secondaryLabel),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
