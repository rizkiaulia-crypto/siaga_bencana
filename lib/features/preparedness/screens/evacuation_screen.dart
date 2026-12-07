import 'package:flutter/material.dart';

class EvacuationScreen extends StatelessWidget {
  const EvacuationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jalur & Titik Kumpul Evakuasi'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.blue.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue),
                      SizedBox(width: 8),
                      Text(
                        'Fitur ini menggunakan data GPS untuk menampilkan jalur evakuasi terdekat ke titik kumpul resmi.',
                        style: TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Mengaktifkan GPS...')),
                      );
                    },
                    icon: const Icon(Icons.my_location),
                    label: const Text('Deteksi Lokasi & Tampilkan Jalur'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Panduan Umum Evakuasi',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _buildEvacuationStep(
            '1',
            'Kenali Titik Kumpul',
            'Temukan lokasi titik kumpul evakuasi resmi di wilayah Anda (biasanya di halaman sekolah, lapangan, atau gedung pemerintah).',
            Icons.location_on,
          ),
          _buildEvacuationStep(
            '2',
            'Siapkan Tas Siaga',
            'Pastikan tas siaga (Go-Bag) sudah siap di dekat pintu keluar dengan dokumen penting, air, makanan, P3K, dan senter.',
            Icons.backpack,
          ),
          _buildEvacuationStep(
            '3',
            'Tetap Tenang & Tertib',
            'Ikuti petunjuk petugas BPBD/SATKORLAK. Jangan berlari atau panik. Bantu lansia, anak-anak, dan disabilitas.',
            Icons.people,
          ),
          _buildEvacuationStep(
            '4',
            'Gunakan Jalur Aman',
            'Hindari jalan dekat tebing, sungai, atau gedung berisiko roboh. Gunakan jalur evakuasi resmi yang sudah disosialisasikan.',
            Icons.route,
          ),
          _buildEvacuationStep(
            '5',
            'Lapor Kedatangan',
            'Setelah tiba di titik kumpul, laporkan kehadiran Anda dan keluarga ke petugas posko untuk pencatatan data pengungsi.',
            Icons.check_circle,
          ),
          const SizedBox(height: 24),
          Card(
            color: Colors.red.shade50,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.warning, color: Colors.red),
                      SizedBox(width: 8),
                      Text(
                        'PERINGATAN',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.red),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Data jalur evakuasi resmi berasal dari BPBD setempat. Selalu periksa informasi terbaru melalui media resmi BPBD Kabupaten/Kota Anda.',
                    style: TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEvacuationStep(
      String number, String title, String desc, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: Colors.blue,
              child: Text(number, style: const TextStyle(color: Colors.white)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, size: 20, color: Colors.blue),
                      const SizedBox(width: 8),
                      Text(title,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(desc, style: const TextStyle(fontSize: 13, height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
