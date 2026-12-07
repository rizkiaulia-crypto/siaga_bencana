import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:siaga_bencana/features/notification/providers/notification_provider.dart';
import 'package:siaga_bencana/features/notification/services/notification_service.dart';
import 'package:siaga_bencana/app/theme/app_colors.dart';

class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends ConsumerState<NotificationSettingsScreen> {
  bool _notificationsEnabled = true;
  bool _gempaEnabled = true;
  bool _cuacaEnabled = true;
  bool _banjirEnabled = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefsEnabled =
        await ref.read(notificationEnabledProvider.notifier).getEnabled();
    setState(() {
      _notificationsEnabled = prefsEnabled;
      _isLoading = false;
    });
  }

  Future<void> _toggleNotifications(bool value) async {
    setState(() => _notificationsEnabled = value);
    await ref.read(notificationEnabledProvider.notifier).setEnabled(value);

    if (value) {
      await NotificationService.requestPermissions();
    } else {
      await NotificationService.cancelAllNotifications();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan Notifikasi'),
        centerTitle: true,
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                const SizedBox(height: 20),

                // Header
                Container(
                  padding: const EdgeInsets.all(20),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Notifikasi Bencana',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Kontrol notifikasi peringatan bencana yang diterima.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),

                const Divider(),

                // Aktifkan nonaktifkan notifikasi
                SwitchListTile(
                  title: const Text(
                    'Aktifkan Notifikasi',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'Menerima notifikasi peringatan bencana terbaru.',
                  ),
                  value: _notificationsEnabled,
                  onChanged: _toggleNotifications,
                  activeThumbColor: AppColors.primaryBlue,
                ),

                const Divider(),

                // Kategori notifikasi
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Text(
                    'Kategori Peringatan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),

                SwitchListTile(
                  title: const Text('Gempa Bumi'),
                  subtitle: const Text(
                    'Notifikasi gempa bumi dari BMKG.',
                    style: TextStyle(fontSize: 13),
                  ),
                  value: _gempaEnabled,
                  onChanged: _notificationsEnabled
                      ? (v) => setState(() => _gempaEnabled = v)
                      : null,
                  activeThumbColor: AppColors.primaryBlue,
                ),

                SwitchListTile(
                  title: const Text('Peringatan Cuaca'),
                  subtitle: const Text(
                    'Notifikasi cuaca ekstrem berdasarkan data Open-Meteo.',
                    style: TextStyle(fontSize: 13),
                  ),
                  value: _cuacaEnabled,
                  onChanged: _notificationsEnabled
                      ? (v) => setState(() => _cuacaEnabled = v)
                      : null,
                  activeThumbColor: AppColors.primaryBlue,
                ),

                SwitchListTile(
                  title: const Text('Potensi Banjir'),
                  subtitle: const Text(
                    'Notifikasi potensi banjir jika tersedia data resmi.',
                    style: TextStyle(fontSize: 13),
                  ),
                  value: _banjirEnabled,
                  onChanged: _notificationsEnabled
                      ? (v) => setState(() => _banjirEnabled = v)
                      : null,
                  activeThumbColor: AppColors.primaryBlue,
                ),

                const Divider(),

                // Informasi
                Container(
                  padding: const EdgeInsets.all(20),
                  color: Colors.grey.shade50,
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Penting',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Notifikasi memerlukan izin sistem perangkat. '
                        'Pastikan izin notifikasi diaktifkan di pengaturan Android. '
                        'Notifikasi tidak akan dikirim berulang kali untuk '
                        'peringatan yang sama.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
    );
  }
}
