import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';

/// Provides the NoteDao singleton.
final noteDaoProvider = Provider<NoteDao>(
  (ref) => AppDatabase.instance.noteDao,
);

/// Streams all notes ordered by createdAt desc.
final allNotesProvider = StreamProvider<List<Note>>(
  (ref) => ref.watch(noteDaoProvider).getAllNotes(),
);

/// Filters allNotesProvider to today only. Uses Provider<AsyncValue> to avoid
/// double-subscription that ref.watch(stream).map() causes in StreamProvider.
final todayNotesProvider = Provider<AsyncValue<List<Note>>>((ref) {
  final today = DateTime.now();
  return ref.watch(allNotesProvider).whenData((notes) => notes.where((n) {
        final local = n.createdAt.toLocal();
        return local.year == today.year &&
            local.month == today.month &&
            local.day == today.day;
      }).toList());
});
