import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../config/app_config.dart';
import '../services/gemini_service.dart';
import '../services/hive_service.dart';

class SettingsProvider extends ChangeNotifier {
  late final Box _box;
  String _geminiKey = '';
  ThemeMode _themeMode = ThemeMode.system;

  SettingsProvider() {
    _box = HiveService.instance.settingsBox;
  }

  void load() {
    _geminiKey = (_box.get(AppConfig.geminiApiKeyKey) as String?) ?? '';
    final modeIdx = _box.get(AppConfig.themeModeKey) as int?;
    _themeMode = ThemeMode.values[modeIdx ?? ThemeMode.system.index];
    GeminiService.instance.setApiKey(_geminiKey);
    notifyListeners();
  }

  String get geminiKey => _geminiKey;
  String get geminiApiKey => _geminiKey;
  bool get hasGeminiKey => _geminiKey.isNotEmpty;
  ThemeMode get themeMode => _themeMode;

  Future<void> setGeminiKey(String? key) async {
    final cleaned = (key ?? '').trim();
    _geminiKey = cleaned;
    await _box.put(AppConfig.geminiApiKeyKey, cleaned);
    GeminiService.instance.setApiKey(cleaned);
    notifyListeners();
  }

  Future<void> setGeminiApiKey(String? key) => setGeminiKey(key);

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _box.put(AppConfig.themeModeKey, mode.index);
    notifyListeners();
  }
}
