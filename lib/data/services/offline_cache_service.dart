import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class OfflineCacheService {
  static const _prefix = 'cache_';
  static const _timeSuffix = '_time';

  static Future<void> save(String key, dynamic data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_prefix$key', jsonEncode(data));
    await prefs.setString(
        '$_prefix$key$_timeSuffix', DateTime.now().toIso8601String());
  }

  static Future<dynamic> read(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_prefix$key');
    if (raw == null) return null;
    return jsonDecode(raw);
  }

  static Future<DateTime?> lastUpdated(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_prefix$key$_timeSuffix');
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  static Future<List<String>> keys() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs
        .getKeys()
        .where((k) => k.startsWith(_prefix) && !k.endsWith(_timeSuffix))
        .map((k) => k.substring(_prefix.length))
        .toList();
  }

  static Future<int> count() async => (await keys()).length;
}
