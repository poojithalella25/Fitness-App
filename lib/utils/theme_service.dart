// lib/utils/theme_service.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeService {
  static late SharedPreferences _prefs;
  static final ValueNotifier<ThemeMode> themeNotifier =
  ValueNotifier(ThemeMode.system);

  /// Initialize theme preferences
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final index = _prefs.getInt('themeMode') ?? 2; // 0: light, 1: dark, 2: system
    themeNotifier.value = ThemeMode.values[index];
  }

  /// ✅ This fixes your missing method error
  static Future<void> updateThemeMode(ThemeMode mode) async {
    themeNotifier.value = mode;
    final index = ThemeMode.values.indexOf(mode);
    await _prefs.setInt('themeMode', index);
  }
}
