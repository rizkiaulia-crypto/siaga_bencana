import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:siaga_bencana/features/notification/screens/notification_settings_screen.dart';
import 'package:siaga_bencana/app/theme/app_colors.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isDarkMode = false;
  String _userName = 'Pengguna Siaga Bencana';

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = prefs.getBool('is_dark_mode') ?? false;
      _userName = prefs.getString('user_name') ?? 'Pengguna Siaga Bencana';
    });
  }

  Future<void> _saveUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
    setState(() => _userName = name);
  }

  Future<void> _toggleTheme(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_dark_mode', value);
    setState(() => _isDarkMode = value);
  }

  Future<void> _editUserName() async {
    final controller = TextEditingController(text: _userName);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Nama Pengguna'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Nama',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (confirmed == true && controller.text.isNotEmpty) {
      await _saveUserName(controller.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil & Pengaturan'),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          // Header profil
          Container(
            padding: const EdgeInsets.all(24),
            color: AppColors.primaryBlue,
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person,
                      size: 40, color: AppColors.primaryBlue),
                ),
                const SizedBox(height: 12),
                Text(
                  _userName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Siaga Bencana Nusantara',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                    ),
                    onPressed: _editUserName,
                    icon: const Icon(Icons.edit, size: 18),
                    label: const Text('Ubah Nama'),
                  ),
                ),
              ],
            ),
          ),

          const Divider(),

          // Pengaturan tampilan
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'TAMPILAN',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 1,
              ),
            ),
          ),
          SwitchListTile(
            title: const Text('Mode Gelap'),
            subtitle: const Text('Gunakan tema gelap untuk aplikasi.'),
            value: _isDarkMode,
            onChanged: _toggleTheme,
            activeThumbColor: AppColors.primaryBlue,
            secondary: const Icon(Icons.dark_mode),
          ),

          const Divider(),

          // Pengaturan notifikasi
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'NOTIFIKASI',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 1,
              ),
            ),
          ),
          ListTile(
            leading:
                const Icon(Icons.notifications, color: AppColors.primaryBlue),
            title: const Text('Pengaturan Notifikasi'),
            subtitle: const Text('Kontrol notifikasi peringatan bencana.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const NotificationSettingsScreen(),
              ),
            ),
          ),

          const Divider(),

          // Pengaturan lokasi
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'LOKASI',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 1,
              ),
            ),
          ),
          ListTile(
            leading:
                const Icon(Icons.location_on, color: AppColors.primaryBlue),
            title: const Text('Pengaturan Lokasi'),
            subtitle: const Text('Kelola izin dan preferensi lokasi GPS.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content:
                      Text('Pengaturan lokasi diatur melalui izin sistem.'),
                ),
              );
            },
          ),

          const Divider(),

          // Informasi aplikasi
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'TENTANG APLIKASI',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 1,
              ),
            ),
          ),
          ListTile(
            leading:
                const Icon(Icons.info_outline, color: AppColors.primaryBlue),
            title: const Text('Versi Aplikasi'),
            subtitle: const Text('SIAGA BENCANA v1.0.0'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'Siaga Bencana Nusantara',
                applicationVersion: '1.0.0',
                children: [
                  const Text(
                    'Aplikasi Mitigasi dan Informasi Bencana Berbasis Flutter & BMKG API.',
                  ),
                ],
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.storage, color: AppColors.primaryBlue),
            title: const Text('Sumber Data'),
            subtitle: const Text('BMKG, Open-Meteo, OpenStreetMap.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const DataSourcesScreen(),
              ),
            ),
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class DataSourcesScreen extends StatelessWidget {
  const DataSourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sumber Data'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(
            leading: Icon(Icons.radar, color: Colors.blue),
            title: Text('BMKG (Badan Meteorologi, Klimatologi, dan Geofisika)'),
            subtitle: Text(
              'Data gempa bumi resmi dari API publik BMKG TEWS. '
              'Sumber: https://data.bmkg.go.id',
            ),
          ),
          ListTile(
            leading: Icon(Icons.wb_sunny, color: Colors.orange),
            title: Text('Open-Meteo'),
            subtitle: Text(
              'Data cuaca dan prakiraan dari Open-Meteo API. '
              'Sumber: https://open-meteo.com',
            ),
          ),
          ListTile(
            leading: Icon(Icons.map, color: Colors.green),
            title: Text('OpenStreetMap'),
            subtitle: Text(
              'Layer peta menggunakan kontributor OpenStreetMap. '
              'Sumber: https://openstreetmap.org',
            ),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.info_outline, color: Colors.grey),
            title: Text('Peringatan'),
            subtitle: Text(
              'Informasi cuaca dari Open-Meteo merupakan indikasi otomatis, '
              'bukan peringatan resmi BMKG. Untuk peringatan resmi, '
              'pantau kanal resmi BMKG dan BNPB.',
            ),
          ),
        ],
      ),
    );
  }
}
