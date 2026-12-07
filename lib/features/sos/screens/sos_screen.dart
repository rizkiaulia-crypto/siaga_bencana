import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:geolocator/geolocator.dart';

class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> {
  Position? _userPosition;
  bool _isLoadingLocation = false;

  @override
  void initState() {
    super.initState();
    _getUserLocation();
  }

  Future<void> _getUserLocation() async {
    setState(() => _isLoadingLocation = true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _isLoadingLocation = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() => _isLoadingLocation = false);
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );

      setState(() {
        _userPosition = position;
        _isLoadingLocation = false;
      });
    } catch (e) {
      setState(() => _isLoadingLocation = false);
    }
  }

  Future<void> _confirmCall(String title, String number) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Konfirmasi Panggilan $title'),
        content: Text(
          'Anda akan melakukan panggilan darurat ke $title ($number). '
          'Pastikan ini merupakan situasi darurat yang sebenarnya.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Panggil', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _makePhoneCall(number);
    }
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat melakukan panggilan telepon.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _shareLocation() async {
    if (_userPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lokasi tidak tersedia. Aktifkan GPS.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final googleMapsUrl =
        'https://www.google.com/maps/search/?api=1&query=${_userPosition!.latitude},${_userPosition!.longitude}';

    final message = '🚨 SITUASI DARURAT - Siaga Bencana Nusantara\n\n'
        'Saya membutuhkan bantuan darurat.\n'
        'Lokasi saya: $googleMapsUrl\n'
        'Koordinat: ${_userPosition!.latitude}, ${_userPosition!.longitude}\n'
        'Waktu: ${DateTime.now().toString()}';

    try {
      await SharePlus.instance.share(
        ShareParams(text: message, subject: 'Darurat - Lokasi Saya'),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal berbagi lokasi.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Darurat SOS & Bantuan'),
        centerTitle: true,
        backgroundColor: Colors.redAccent,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Lokasi pengguna
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.blue.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.my_location,
                        color: Colors.blue,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'LOKASI ANDA',
                          style: TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      if (_isLoadingLocation)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _userPosition != null
                      ? Text(
                          '${_userPosition!.latitude.toStringAsFixed(6)}, '
                          '${_userPosition!.longitude.toStringAsFixed(6)}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        )
                      : const Text(
                          'Lokasi tidak tersedia',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _isLoadingLocation ? null : _getUserLocation,
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text('Perbarui Lokasi'),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Peringatan darurat
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.redAccent, width: 1.5),
              ),
              child: const Column(
                children: [
                  Icon(Icons.warning, color: Colors.redAccent, size: 40),
                  SizedBox(height: 8),
                  Text(
                    'PUSAT BANTUAN DARURAT',
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Gunakan tombol di bawah ini hanya dalam situasi darurat untuk menghubungi instansi penanggulangan bencana terkait.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Tombol berbagi lokasi darurat
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _shareLocation,
                icon: const Icon(Icons.share),
                label: const Text(
                  'Bagikan Lokasi Darurat',
                  style: TextStyle(fontSize: 15),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Daftar kontak darurat
            const Text(
              'KONTAK DARURAT',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 12),

            _buildSosButton(
              title: 'Darurat Nasional (SOS 112)',
              subtitle: 'Layanan Darurat Terpadu Pemerintah',
              number: '112',
              color: Colors.red,
              icon: Icons.emergency,
            ),
            const SizedBox(height: 12),
            _buildSosButton(
              title: 'BASARNAS (SAR)',
              subtitle: 'Badan Nasional Pencarian dan Pertolongan',
              number: '115',
              color: Colors.orange,
              icon: Icons.support_agent,
            ),
            const SizedBox(height: 12),
            _buildSosButton(
              title: 'Ambulans / RSUD',
              subtitle: 'Layanan Medis Darurat Cepat',
              number: '118',
              color: Colors.green,
              icon: Icons.local_hospital,
            ),
            const SizedBox(height: 12),
            _buildSosButton(
              title: 'Kepolisian (POLRI)',
              subtitle: 'Keamanan dan Ketertiban Umum',
              number: '110',
              color: Colors.blue,
              icon: Icons.local_police,
            ),
            const SizedBox(height: 12),
            _buildSosButton(
              title: 'Pemadam Kebakaran',
              subtitle: 'Pemadam Kebakaran & Penyelamatan',
              number: '113',
              color: Colors.deepOrange,
              icon: Icons.local_fire_department,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSosButton({
    required String title,
    required String subtitle,
    required String number,
    required Color color,
    required IconData icon,
  }) {
    return Card(
      color: const Color(0xFF1E1E2C),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.2),
          child: Icon(icon, color: color),
        ),
        title: Text(title,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle,
            style: const TextStyle(color: Colors.white60, fontSize: 12)),
        trailing: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: color),
          onPressed: () => _confirmCall(title, number),
          child: const Text('PANGGIL',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}
