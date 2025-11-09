// lib/utils/progress_reset_service.dart
import 'package:shared_preferences/shared_preferences.dart';

/// Handles automatic daily progress reset.
class ProgressResetService {
  static const _lastOpenedKey = 'lastOpenedDate';

  /// Checks if today is a new day; if yes, clears all exercise progress.
  static Future<void> checkAndResetDailyProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final todayKey =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';

    final lastOpened = prefs.getString(_lastOpenedKey);

    // 👇 If new day → remove all progress_* keys and update date
    if (lastOpened != todayKey) {
      final allKeys = prefs.getKeys();
      for (final key in allKeys) {
        if (key.startsWith('progress_')) {
          await prefs.remove(key);
        }
      }
      await prefs.setString(_lastOpenedKey, todayKey);
    }
  }
}
