import 'package:go_router/go_router.dart';

import '../../features/capture/capture_screen.dart';
import '../../features/mindmap/mind_map_screen.dart';
import '../../features/projects/project_detail_screen.dart';
import '../../features/projects/projects_screen.dart';
import '../../features/settings/api_key_screen.dart';
import '../../features/settings/confidence_threshold_screen.dart';
import '../../features/settings/settings_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'capture',
      builder: (context, state) => const CaptureScreen(),
    ),
    GoRoute(
      path: '/projects',
      name: 'projects',
      builder: (context, state) => const ProjectsScreen(),
      routes: [
        GoRoute(
          path: ':id',
          name: 'project-detail',
          builder: (context, state) {
            final id = int.tryParse(state.pathParameters['id'] ?? '');
            if (id == null) return const ProjectsScreen();
            return ProjectDetailScreen(projectId: id);
          },
        ),
      ],
    ),
    GoRoute(
      path: '/mindmap',
      name: 'mindmap',
      builder: (context, state) => const MindMapScreen(),
    ),
    GoRoute(
      path: '/settings',
      name: 'settings',
      builder: (context, state) => const SettingsScreen(),
      routes: [
        GoRoute(
          path: 'api-key',
          name: 'api-key',
          builder: (context, state) => const ApiKeyScreen(),
        ),
        GoRoute(
          path: 'threshold',
          name: 'threshold',
          builder: (context, state) => const ConfidenceThresholdScreen(),
        ),
      ],
    ),
  ],
);
