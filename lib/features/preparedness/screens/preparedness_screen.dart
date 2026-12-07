import 'package:flutter/material.dart';

class PreparednessScreen extends StatelessWidget {
  const PreparednessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 7,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Panduan Siaga Bencana'),
          centerTitle: true,
          bottom: const TabBar(
            isScrollable: true,
            indicatorColor: Color(0xFF2EAD67),
            labelColor: Color(0xFF2EAD67),
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(text: 'Sebelum Gempa'),
              Tab(text: 'Saat Gempa'),
              Tab(text: 'Setelah Gempa'),
              Tab(text: 'Sebelum Banjir'),
              Tab(text: 'Saat Banjir'),
              Tab(text: 'Cuaca Ekstrem'),
              Tab(text: 'Tas Siaga'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _GuideListContent(
              title: 'Sebelum Gempa Bumi',
              source: 'Sumber: BMKG & BNPB',
              steps: [
                'Kenali lingkungan sekitar tempat tinggal, kantor, atau kampus.',
                'Pastikan struktur bangunan memiliki ketahanan terhadap gempa.',
                'Simpan nomor-nomor darurat penting (SAR 115, Polisi 110, Rumah Sakit 118).',
                'Siapkan tas siaga bencana berisi P3K, senter, air minum, dan dokumen penting.',
                'Lakukan simulasi evakuasi mandiri secara berkala dengan keluarga.',
                'Identifikasi tempat aman di dalam rumah dan titik kumpul di luar.',
              ],
            ),
            _GuideListContent(
              title: 'Saat Gempa Berlangsung',
              source: 'Sumber: BMKG & BNPB',
              steps: [
                'Jika berada di dalam ruangan: Lindungi kepala dan tubuh di bawah meja kokoh (Drop, Cover, Hold On).',
                'Jauhi kaca, jendela, lemari tinggi, dan benda gantung yang mudah roboh.',
                'Jika berada di luar bangunan: Jauhlah dari tiang listrik, gedung bertingkat, dan pohon besar.',
                'Jika sedang mengendarai kendaraan: Tephikan mobil, hentikan kendaraan, dan tetap di dalam hingga guncangan mereda.',
                'Jangan menggunakan lift saat evakuasi; gunakan tangga darurat.',
                'Tetap tenang dan jangan panik.',
              ],
            ),
            _GuideListContent(
              title: 'Setelah Gempa Bumi',
              source: 'Sumber: BMKG & BNPB',
              steps: [
                'Waspada terhadap potensi gempa susulan (aftershock).',
                'Periksa kondisi fisik diri sendiri dan keluarga dari cedera atau luka.',
                'Matikan aliran listrik dan kompor gas jika mencium kebocoran gas.',
                'Ikuti arahan informasi resmi dari BMKG, BNPB, atau petugas evakuasi.',
                'Hindari memasuki bangunan yang mengalami kerusakan parah.',
                'Gunakan telepon hanya untuk keperluan darurat.',
              ],
            ),
            _GuideListContent(
              title: 'Sebelum Banjir',
              source: 'Sumber: BNPB',
              steps: [
                'Ketahui apakah area tempat tinggal Anda rawan banjir.',
                'Simpan dokumen penting dalam wadah kedap air.',
                'Siapkan tas siaga dan perlengkapan darurat keluarga.',
                'Buat rute evakuasi ke tempat yang lebih tinggi.',
                'Periksa saluran air dan drainase di sekitar rumah.',
                'Ikuti peringatan banjir dari BMKG dan BNPB.',
              ],
            ),
            _GuideListContent(
              title: 'Saat Banjir',
              source: 'Sumber: BNPB',
              steps: [
                'Segera evakuasi ke tempat yang lebih tinggi sebelum air semakin tinggi.',
                'Jangan berjalan atau berkendara melalui air banjir yang deras.',
                'Matikan aliran listrik dan gas sebelum meng evacuasi.',
                'Bawa tas siaga dan dokumen penting saat evakuasi.',
                'Iburtuti instruksi petugas pengesanan dan evakuasi.',
                'Hindari menyentuh kabel listrik yang tergelincir.',
              ],
            ),
            _GuideListContent(
              title: 'Cuaca Ekstrem',
              source: 'Sumber: BMKG',
              steps: [
                'Hindari beraktivitas di luar ruangan selama badai petir.',
                'Berlindung di dalam bangunan yang kokoh ketika petir memancar.',
                'Jauhi pohon tinggi, tiang listrik, dan struktur logam.',
                'Siapkan payung atau jas hujan untuk hujan lebat.',
                'Hindari daerah rawan longsor dan genangan air.',
                'Pantau informasi cuaca terkini dari BMKG secara berkala.',
              ],
            ),
            _GuideListContent(
              title: 'Tas Siaga Bencana',
              source: 'Sumber: BNPB',
              steps: [
                'Dokumen penting (KTP, KK, sertifikat) dalam wadah kedap air.',
                'Kotak P3K dan obat-obatan pribadi.',
                'Air minum kemasan (minimal 2 liter per orang).',
                'Makanan siap saji / kering tahan lama.',
                'Senter atau headlamp dengan baterai cadangan.',
                'Powerbank dan kabel pengisi daya ponsel.',
                'Peluit darurat untuk memberi sinyal.',
                'Masker N95 atau masker pelindung debu dan asap.',
                'Pakaian cadangan dan sepatu kokoh.',
                'Uang tunai dalam jumlah kecil.',
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GuideListContent extends StatelessWidget {
  final String title;
  final String source;
  final List<String> steps;

  const _GuideListContent({
    required this.title,
    required this.source,
    required this.steps,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          source,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.grey,
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 16),
        ...steps.asMap().entries.map((entry) {
          int index = entry.key;
          String step = entry.value;
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            color: const Color(0xFF1E1E2C),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: const Color(0xFF2EAD67),
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      step,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Penting',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Selalu ikuti instruksi petugas evacuasi dan informasi resmi '
                'dari BMKG (Badam Meteorologi, Klimatologi, dan Geofisika) '
                'serta BNPB (Badan Nasional Penanggulangan Bencana).',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.white70,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
