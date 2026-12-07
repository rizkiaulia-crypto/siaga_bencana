import 'package:flutter/material.dart';

class VolcanoScreen extends StatelessWidget {
  const VolcanoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Data gunung api aktif Indonesia (contoh statis, idealnya dari API PVMBG)
    final volcanoes = [
      VolcanoData(
        name: 'G. Merapi',
        location: 'Yogyakarta / Jawa Tengah',
        status: 'Waspada (Level III)',
        lastEruption: '2023-03-11',
        elevation: '2.930 mdpl',
        color: Colors.orange,
      ),
      VolcanoData(
        name: 'G. Sinabung',
        location: 'Karo, Sumatera Utara',
        status: 'Waspada (Level III)',
        lastEruption: '2023-05-20',
        elevation: '2.460 mdpl',
        color: Colors.orange,
      ),
      VolcanoData(
        name: 'G. Semeru',
        location: 'Lumajang, Jawa Timur',
        status: 'Siaga (Level IV)',
        lastEruption: '2024-01-15',
        elevation: '3.676 mdpl',
        color: Colors.red,
      ),
      VolcanoData(
        name: 'G. Lewotolok',
        location: 'Lembata, NTT',
        status: 'Waspada (Level III)',
        lastEruption: '2023-11-03',
        elevation: '1.423 mdpl',
        color: Colors.orange,
      ),
      VolcanoData(
        name: 'G. Ibu',
        location: 'Halmahera, Maluku Utara',
        status: 'Waspada (Level III)',
        lastEruption: '2023-09-28',
        elevation: '1.325 mdpl',
        color: Colors.orange,
      ),
      VolcanoData(
        name: 'G. Dukono',
        location: 'Halmahera, Maluku Utara',
        status: 'Waspada (Level III)',
        lastEruption: 'Beraktivitas terus menerus',
        elevation: '1.229 mdpl',
        color: Colors.orange,
      ),
      VolcanoData(
        name: 'G. Krakatau',
        location: 'Selat Sunda, Banten/Lampung',
        status: 'Waspada (Level III)',
        lastEruption: '2023-10-12',
        elevation: '813 mdpl',
        color: Colors.orange,
      ),
      VolcanoData(
        name: 'G. Rinjani',
        location: 'Lombok, NTB',
        status: 'Normal (Level I)',
        lastEruption: '2018-08-01',
        elevation: '3.726 mdpl',
        color: Colors.green,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Status Gunung Api Aktif'),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Header Info
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.brown.shade50,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.volcano, color: Colors.brown),
                    SizedBox(width: 8),
                    Text(
                      'Data Sumber: PVMBG (Pusat Vulkanologi & Mitigasi Bencana Geologi)',
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  'Status diperbarui secara berkala. Klik gunung api untuk detail rekomendasi.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          // Legend
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _buildLegend('Normal (I)', Colors.green),
                const SizedBox(width: 12),
                _buildLegend('Waspada (II)', Colors.yellow),
                const SizedBox(width: 12),
                _buildLegend('Siaga (III)', Colors.orange),
                const SizedBox(width: 12),
                _buildLegend('Awas (IV)', Colors.red),
              ],
            ),
          ),
          // List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: volcanoes.length,
              itemBuilder: (context, index) {
                final v = volcanoes[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () => _showVolcanoDetail(context, v),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: v.color.withAlpha(51),
                            child:
                                Icon(Icons.volcano, color: v.color, size: 28),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  v.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  v.location,
                                  style: TextStyle(
                                      fontSize: 12, color: Colors.grey[600]),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: v.color.withAlpha(51),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    v.status,
                                    style: TextStyle(
                                      color: v.color,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Terakhir: ${v.lastEruption}',
                                style: const TextStyle(
                                    fontSize: 11, color: Colors.grey),
                              ),
                              Text(
                                v.elevation,
                                style: const TextStyle(
                                    fontSize: 11, color: Colors.grey),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegend(String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withAlpha(51),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ),
      ),
    );
  }

  void _showVolcanoDetail(BuildContext context, VolcanoData v) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A1A2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.grey[600],
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.volcano, color: v.color, size: 28),
                const SizedBox(width: 8),
                Text(v.name,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
              ],
            ),
            const SizedBox(height: 4),
            Text(v.status,
                style: TextStyle(color: v.color, fontWeight: FontWeight.bold)),
            const Divider(color: Colors.white24, height: 24),
            _buildDetailRow(Icons.location_on, 'Lokasi', v.location),
            _buildDetailRow(Icons.landscape, 'Ketinggian', v.elevation),
            _buildDetailRow(Icons.history, 'Erupsi Terakhir', v.lastEruption),
            _buildDetailRow(Icons.warning, 'Status', v.status),
            const SizedBox(height: 16),
            const Text('Rekomendasi:',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16)),
            const SizedBox(height: 8),
            Text(_getRecommendation(v.status),
                style: const TextStyle(color: Colors.white70, height: 1.5)),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: v.color,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Tutup',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 12),
          SizedBox(
              width: 100,
              child: Text(label,
                  style: const TextStyle(color: Colors.grey, fontSize: 13))),
          Expanded(
              child: Text(value,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13))),
        ],
      ),
    );
  }

  String _getRecommendation(String status) {
    if (status.contains('Normal') || status.contains('Level I')) {
      return 'Kondisi normal. Masyarakat dapat melakukan aktivitas seperti biasa. Waspada terhadap perubahan cuaca mendadak di area puncak.';
    } else if (status.contains('Waspada') || status.contains('Level II')) {
      return 'Masyarakat di sekitar gunung api dihimbau untuk tidak melakukan aktivitas di area kawah dan radius yang ditentukan PVMBG. Siapkan masker dan kacamata pelindung.';
    } else if (status.contains('Siaga') || status.contains('Level III')) {
      return 'Dilarang keras memasuki radius bahaya yang ditetapkan PVMBG. Masyarakat di zona bahaya disiapkan untuk evakuasi. Gunakan masker N95 saat aktivitas di luar ruangan.';
    } else if (status.contains('Awas') || status.contains('Level IV')) {
      return 'EVACUASI SEGERA untuk masyarakat di zona bahaya. Ikuti arahan petugas BPBD/PVMBG. Hindari area aliran lava, piroklastik, dan lahar dingin. Tetap di tempat aman hingga status turun.';
    }
    return 'Ikuti informasi resmi dari PVMBG dan BPBD setempat.';
  }
}

class VolcanoData {
  final String name;
  final String location;
  final String status;
  final String lastEruption;
  final String elevation;
  final Color color;

  VolcanoData({
    required this.name,
    required this.location,
    required this.status,
    required this.lastEruption,
    required this.elevation,
    required this.color,
  });
}
