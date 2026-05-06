import 'package:flutter_secure_storage/flutter_secure_storage.dart'
    show FlutterSecureStorage;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';

class SettingsService {
  SettingsService._();
  static final SettingsService instance = SettingsService._();

  static const _keyApiKey = 'anthropic_api_key';
  static const _keyAiEnabled = 'ai_enabled';
  static const _keyConfidenceThreshold = 'ai_confidence_threshold';

  static const _secureStorage = FlutterSecureStorage();

  late SharedPreferences _prefs;
  bool _aiEnabled = true;
  double _confidenceThreshold = AppConstants.aiConfidenceAutoMatch;

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    instance._prefs = prefs;
    instance._aiEnabled = prefs.getBool(_keyAiEnabled) ?? true;
    instance._confidenceThreshold =
        prefs.getDouble(_keyConfidenceThreshold) ?? AppConstants.aiConfidenceAutoMatch;
  }

  static Future<String?> getApiKey() => _secureStorage.read(key: _keyApiKey);

  static Future<void> setApiKey(String key) =>
      _secureStorage.write(key: _keyApiKey, value: key);

  static Future<void> clearApiKey() =>
      _secureStorage.delete(key: _keyApiKey);

  static bool get aiEnabled => instance._aiEnabled;

  static Future<void> setAiEnabled(bool value) async {
    instance._aiEnabled = value;
    await instance._prefs.setBool(_keyAiEnabled, value);
  }

  static double get confidenceThreshold => instance._confidenceThreshold;

  static Future<void> setConfidenceThreshold(double value) async {
    instance._confidenceThreshold = value;
    await instance._prefs.setDouble(_keyConfidenceThreshold, value);
  }
}
