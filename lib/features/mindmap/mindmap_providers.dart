import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';

export '../capture/capture_providers.dart' show allNotesProvider;

final connectionDaoProvider = Provider<ConnectionDao>(
  (ref) => AppDatabase.instance.connectionDao,
);

final allConnectionsProvider = FutureProvider<List<Connection>>(
  (ref) => ref.watch(connectionDaoProvider).getConnectionsByStrength(),
);
