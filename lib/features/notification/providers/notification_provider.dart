import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:siaga_bencana/features/notification/services/notification_service.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

final notificationEnabledProvider =
    StateNotifierProvider<NotificationNotifier, bool>((ref) {
  return NotificationNotifier();
});

class NotificationNotifier extends StateNotifier<bool> {
  NotificationNotifier() : super(false) {
    _loadPreference();
  }

  Future<void> _loadPreference() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool('notifications_enabled') ?? true;
  }

  Future<void> setEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', value);
    state = value;
  }

  Future<bool> getEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('notifications_enabled') ?? true;
  }
}

final disasterWarningNotificationsProvider =
    StateNotifierProvider<DisasterWarningNotifier, List<Map<String, dynamic>>>(
  (ref) {
    return DisasterWarningNotifier();
  },
);

class DisasterWarningNotifier
    extends StateNotifier<List<Map<String, dynamic>>> {
  DisasterWarningNotifier() : super([]);

  void addWarning(Map<String, dynamic> warning) {
    state = [...state, warning];
  }

  void removeWarning(String id) {
    state = state.where((w) => w['id'] != id).toList();
  }

  void clearAll() {
    state = [];
  }
}
