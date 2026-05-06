import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/database/app_database.dart';
import 'services/settings_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppDatabase.instance;
  await SettingsService.init();
  runApp(const ProviderScope(child: InklingsApp()));
}
