import 'package:shared_preferences/shared_preferences.dart';

/// Simple persistence para sa ESP32 IP / base URL.
class SettingsStore {
  static const String defaultBaseUrl = 'http://192.168.4.1';
  static const String _keyBaseUrl = 'esp32_base_url';

  Future<String> loadBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_keyBaseUrl);
    if (stored == null || stored.trim().isEmpty) {
      return defaultBaseUrl;
    }
    return stored;
  }

  Future<void> saveBaseUrl(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBaseUrl, value.trim());
  }
}
