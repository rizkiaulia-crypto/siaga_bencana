import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyContactsScreen extends StatelessWidget {
  const EmergencyContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kontak Darurat & Posko Aktif'),
        backgroundColor: Colors.redAccent,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header
          Card(
            color: Colors.red.shade50,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.emergency, color: Colors.red),
                      SizedBox(width: 8),
                      Text(
                        'Nomor Darurat Nasional Terverifikasi',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Gunakan nomor ini hanya untuk situasi darurat nyata. Panggilan palsu dapat dikenai sanksi hukum.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // National Emergency Numbers
          const Text('NASIONAL',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: Colors.grey)),
          const SizedBox(height: 8),
          _buildContactCard(
            'SOS 112 (Darurat Terpadu)',
            'Layanan darurat terpadu nasional: Ambulans, Kebakaran, Polisi, SAR',
            '112',
            Colors.red,
            Icons.emergency,
          ),
          _buildContactCard(
            'BASARNAS 115 (SAR)',
            'Badan Nasional Pencarian dan Pertolongan - Evakuasi & Penyelamatan',
            '115',
            Colors.orange,
            Icons.support_agent,
          ),
          _buildContactCard(
            'Ambulans 118',
            'Layanan Medis Darurat & Remujuk RSUD/RSUP',
            '118',
            Colors.green,
            Icons.local_hospital,
          ),
          _buildContactCard(
            'Polisi 110',
            'Kepolisian Negara RI - Keamanan & Ketertiban',
            '110',
            Colors.blue,
            Icons.local_police,
          ),
          _buildContactCard(
            'Pemadam Kebakaran 113',
            'Dinas Pemadam Kebakaran & Penyelamatan',
            '113',
            Colors.deepOrange,
            Icons.local_fire_department,
          ),

          const SizedBox(height: 24),

          // BNPB & BPBD
          const Text('BENCANA NASIONAL & DAERAH',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: Colors.grey)),
          const SizedBox(height: 8),
          _buildContactCard(
            'BNPB (Pusat)',
            'Badan Nasional Penanggulangan Bencana - Koordinasi Nasional',
            '(021) 8082 3333',
            Colors.purple,
            Icons.public,
            extraSubtitle: 'SMS Gateway: 0811-111-2012',
          ),
          _buildContactCard(
            'BPBD Provinsi / Kabupaten',
            'Cari nomor BPBD setempat via aplikasi atau website bnpb.go.id',
            'Buka Daftar',
            Colors.indigo,
            Icons.map,
            onTap: () => _launchBNPB(context),
          ),

          const SizedBox(height: 24),

          // Utility Numbers
          const Text('LAINNYA (UTILITAS)',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: Colors.grey)),
          const SizedBox(height: 8),
          _buildContactCard(
            'PLN 123',
            'Gangguan Listrik & Bahaya Listrik',
            '123',
            Colors.yellow.shade800,
            Icons.flash_on,
          ),
          _buildContactCard(
            'PAM / PDAM 14000',
            'Gangguan Air Bersih & Kebocoran Pipas Utama',
            '14000',
            Colors.cyan,
            Icons.water_drop,
          ),
          _buildContactCard(
            'Telkom 147',
            'Gangguan Telepon & Internet',
            '147',
            Colors.teal,
            Icons.phone,
          ),

          const SizedBox(height: 24),

          // Quick Action
          Card(
            color: Colors.red.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.flash_on, color: Colors.red),
                      SizedBox(width: 8),
                      Text(
                        'Fitur Cepat: Bagikan Lokasi Darurat',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Kirim lokasi GPS Anda ke kontak darurat atau grup keluarga via WhatsApp/SMS.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text(
                                  'Fitur berbagi lokasi tersedia di halaman SOS Darurat')),
                        );
                      },
                      icon: const Icon(Icons.share_location),
                      label:
                          const Text('Buka SOS Darurat untuk Berbagi Lokasi'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard(
    String title,
    String subtitle,
    String number,
    Color color,
    IconData icon, {
    String? extraSubtitle,
    VoidCallback? onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: color.withAlpha(51),
          child: Icon(icon, color: color),
        ),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(subtitle,
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
            if (extraSubtitle != null)
              Text(extraSubtitle,
                  style: TextStyle(
                      fontSize: 11, color: color, fontWeight: FontWeight.w500)),
          ],
        ),
        trailing: onTap == null
            ? ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () => _launchPhone(number),
                child: const Text('PANGGIL',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12)),
              )
            : ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: onTap,
                child: const Text('BUKA',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12)),
              ),
      ),
    );
  }

  Future<void> _launchPhone(String phone) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  void _launchBNPB(BuildContext context) {
    // Could open webview or browser to bnpb.go.id
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Buka bnpb.go.id untuk daftar BPBD lengkap')),
    );
  }
}
