import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/disaster_history_model.dart';

class DisasterHistoryService {
  static const _key = 'disaster_history';

  static Future<List<DisasterHistoryItem>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => DisasterHistoryItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<void> save(List<DisasterHistoryItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  static Future<void> add(DisasterHistoryItem item) async {
    final items = await load();
    if (items.any((e) => e.id == item.id)) return;
    items.insert(0, item);
    await save(items);
  }
}
