import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class StorageService {
  static const String keyName = 'user_name';
  static const String keyCustomQuotes = 'custom_quotes';
  static const String keyHistory = 'focus_history';
  static const String keyVibe = 'selected_vibe';

  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyName);
  }

  static Future<void> setUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyName, name);
  }

  static Future<List<String>> getCustomQuotes() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(keyCustomQuotes) ?? [];
  }

  static Future<void> addCustomQuote(String quote) async {
    final prefs = await SharedPreferences.getInstance();
    final quotes = prefs.getStringList(keyCustomQuotes) ?? [];
    quotes.add(quote);
    await prefs.setStringList(keyCustomQuotes, quotes);
  }

  static Future<List<Map<String, dynamic>>> getFocusHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyStr = prefs.getString(keyHistory);
    if (historyStr == null) return [];
    List<dynamic> list = jsonDecode(historyStr);
    return list.cast<Map<String, dynamic>>();
  }

  static Future<void> addFocusSession(int durationMinutes) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getFocusHistory();
    history.add({
      'date': DateTime.now().toIso8601String(),
      'duration': durationMinutes,
    });
    await prefs.setString(keyHistory, jsonEncode(history));
  }

  static Future<String> getSelectedVibe() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyVibe) ?? 'Forest';
  }

  static Future<void> setSelectedVibe(String vibe) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyVibe, vibe);
  }
}
