import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database/app_database.dart';
import '../features/capture/capture_providers.dart';
import '../features/projects/projects_providers.dart';
import 'ai_classification_service.dart';
import 'settings_service.dart';

final aiEnabledProvider = StateProvider<bool>(
  (ref) => SettingsService.aiEnabled,
);

final confidenceThresholdProvider = StateProvider<double>(
  (ref) => SettingsService.confidenceThreshold,
);

/// Fire-and-forget: classify [note] and update the DB row in-place.
Future<void> triggerClassification(WidgetRef ref, Note note) async {
  if (!SettingsService.aiEnabled) return;

  final apiKey = await SettingsService.getApiKey();
  if (apiKey == null || apiKey.isEmpty) {
    // No key — clear the pending flag so the badge doesn't stay stuck.
    final noteDao = ref.read(noteDaoProvider);
    if (note.aiSuggestionPending) {
      await noteDao.updateNote(note.copyWith(aiSuggestionPending: false));
    }
    return;
  }

  final projects = await ref.read(projectDaoProvider).getAllProjects().first;
  if (projects.isEmpty) return;

  final noteDao = ref.read(noteDaoProvider);
  final threshold = SettingsService.confidenceThreshold;
  const askThreshold = 0.50;

  try {
    final results = await AiClassificationService.classify(
      noteContent: note.content,
      projects: projects,
      apiKey: apiKey,
    );

    if (results.isEmpty) {
      await noteDao.updateNote(
        note.copyWith(aiSuggestionPending: false),
      );
      return;
    }

    final best = results.first;

    if (best.confidence >= threshold) {
      // Auto-assign
      await noteDao.updateNote(
        note.copyWith(
          projectId: Value(best.project.id),
          aiConfidence: Value(best.confidence),
          aiSuggestionPending: false,
        ),
      );
    } else if (best.confidence >= askThreshold) {
      // needsHelp — store confidence but leave projectId null
      await noteDao.updateNote(
        note.copyWith(
          aiConfidence: Value(best.confidence),
          aiSuggestionPending: false,
        ),
      );
    } else {
      // Unclassified
      await noteDao.updateNote(
        note.copyWith(aiSuggestionPending: false),
      );
    }
  } catch (_) {
    await noteDao.updateNote(
      note.copyWith(aiSuggestionPending: false),
    );
  }
}
