import 'package:flutter/material.dart';

class FirstAidScreen extends StatelessWidget {
  const FirstAidScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firstAidGuides = [
      FirstAidGuide(
        title: 'Pendaratan',
        icon: Icons.bloodtype,
        color: Colors.red,
        steps: [
          'Tekan langsung pada luka menggunakan kain bersih atau steril.',
          'Jika kain basah darah, tambahkan kain baru di atasnya (jangan lepaskan yang lama).',
          'Angkat bagian tubuh yang berdarah di atas tinggi jantung jika memungkinkan.',
          'Jika pendaratan tidak berhenti dalam 10 menit, segera bawa ke fasilitas kesehatan.',
        ],
      ),
      FirstAidGuide(
        title: 'Patah Tulang',
        icon: Icons.accessibility,
        color: Colors.orange,
        steps: [
          'Jangan memindahkan orang yang terluka kecuali dalam bahaya langsung.',
          'Diamkan anggota tubuh yang diduga patah dengan penopang (splint) dari kayu/kardus.',
          'Ikati penopang dengan kain/ikat pinggang, jangan terlalu kencang.',
          'Segera hubungi ambulans (118) atau bawa ke rumah sakit terdekat.',
        ],
      ),
      FirstAidGuide(
        title: 'Luka Bakar',
        icon: Icons.local_fire_department,
        color: Colors.deepOrange,
        steps: [
          'Siram luka bakar dengan air mengalir suhu ruang selama 10-20 menit.',
          'Jangan mengoleskan pasta gigi, minyak, atau bahan tradisional lainnya.',
          'Tutup luka dengan kain bersih basah atau sterile non-adhesive.',
          'Bawa ke fasilitas kesehatan jika luas > telapak tangan, di wajah, atau derajat 3.',
        ],
      ),
      FirstAidGuide(
        title: 'Tersedak (Heimlich)',
        icon: Icons.healing,
        color: Colors.blue,
        steps: [
          'Jika masih bisa batuk/berbicara: dorong untuk batuk keras.',
          'Jika tidak bisa bernapas: berdiri di belakang, peluk pinggang.',
          'Buat tangan kepalan, letakkan di atas perut (di atas pusar, di bawah tulang dada).',
          'Dorong ke dalam dan ke atas dengan gerakan cepat (5x). Ulangi hingga benda keluar.',
        ],
      ),
      FirstAidGuide(
        title: 'Kejang Demam (Anak)',
        icon: Icons.child_care,
        color: Colors.purple,
        steps: [
          'Tenangkan diri, letakkan anak di samping (posisi recovery) di tempat datar & aman.',
          'Jangan memasukkan jari/objek ke mulut anak saat kejangan.',
          'Longgalkan pakaian ketat, timbang suhu badan jika memungkinkan.',
          'Jika kejangan > 5 menit atau berulang, segera bawa ke IGD terdekat.',
        ],
      ),
      FirstAidGuide(
        title: 'Gigitan Ular Berbisa',
        icon: Icons.pets,
        color: Colors.green,
        steps: [
          'Tenangkan korban, jangan biarkan berlari (mempercepat penyebaran racun).',
          'Ikati anggota tubuh di atas gigitan dengan kain (tidak terlalu kencang).',
          'Jangan menyuntik racun, mengeruk luka, atau mengompres es.',
          'Segera bawa ke rumah sakit yang memiliki antivenin (serum antiraksa).',
        ],
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panduan Pertolongan Pertama (P3K)'),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: firstAidGuides.length,
        itemBuilder: (context, index) {
          final guide = firstAidGuides[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: ExpansionTile(
              leading: CircleAvatar(
                backgroundColor: guide.color,
                child: Icon(guide.icon, color: Colors.white),
              ),
              title: Text(
                guide.title,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: guide.steps.asMap().entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${entry.key + 1}. ',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Expanded(child: Text(entry.value)),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class FirstAidGuide {
  final String title;
  final IconData icon;
  final Color color;
  final List<String> steps;

  FirstAidGuide({
    required this.title,
    required this.icon,
    required this.color,
    required this.steps,
  });
}
