import 'package:shared_preferences/shared_preferences.dart';
import 'bunker_manager.dart';

/// Offline local persistence for Bunker progression via SharedPreferences.
class BunkerStorage {
  static const String saveKey = 'overlord2_bunker_save_v1';

  static Future<bool> loadInto(BunkerManager manager) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(saveKey);
      if (raw == null || raw.isEmpty) return false;
      return manager.loadFromJsonString(raw);
    } catch (_) {
      return false;
    }
  }

  static Future<void> save(String json) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(saveKey, json);
    } catch (_) {
      // Ignore storage write errors in restricted test/headless environments.
    }
  }
}
