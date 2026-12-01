import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/datasources/local/app_database.dart';

class SettingsController extends GetxController {
  final AppDatabase _localDb;
  static const _themeKey = 'app_theme_mode';

  final themeMode = ThemeMode.system.obs;

  SettingsController(this._localDb);

  @override
  void onInit() {
    super.onInit();
    _loadSavedTheme();
  }

  Future<void> _loadSavedTheme() async {
    final saved = await _localDb.getMetadata(_themeKey);
    if (saved != null) {
      final parsed = ThemeMode.values.firstWhere(
        (e) => e.name == saved,
        orElse: () => ThemeMode.system,
      );
      themeMode.value = parsed;
      Get.changeThemeMode(parsed);
    }
  }

  Future<void> updateThemeMode(ThemeMode mode) async {
    themeMode.value = mode;
    Get.changeThemeMode(mode);
    await _localDb.setMetadata(_themeKey, mode.name);
  }
}
