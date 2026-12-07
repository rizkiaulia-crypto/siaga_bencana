import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:siaga_bencana/features/earthquake/providers/earthquake_provider.dart';
import 'package:siaga_bencana/features/early_warning/models/warning_model.dart';
import 'package:siaga_bencana/features/early_warning/providers/early_warning_provider.dart';
import 'package:siaga_bencana/features/early_warning/screens/warning_list_screen.dart';
import 'package:siaga_bencana/features/disaster_map/screens/disaster_map_screen.dart';
import 'package:siaga_bencana/features/sos/screens/sos_screen.dart';
import 'package:siaga_bencana/features/weather/screens/weather_screen.dart';
import 'package:siaga_bencana/features/preparedness/screens/emergency_bag_screen.dart';
import 'package:siaga_bencana/features/preparedness/screens/evacuation_screen.dart';
import 'package:siaga_bencana/features/preparedness/screens/first_aid_screen.dart';
import 'package:siaga_bencana/features/preparedness/screens/report_screen.dart';
import 'package:siaga_bencana/features/preparedness/screens/volcano_screen.dart';
import 'package:siaga_bencana/features/preparedness/screens/hospital_screen.dart';
import 'package:siaga_bencana/features/offline/screens/offline_screen.dart';
import 'package:siaga_bencana/features/disaster_history/screens/disaster_history_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const Color primaryColor = Color(0xFF123B50);
  static const Color backgroundColor = Color(0xFFF5F8FC);

  void _openPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  void _comingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature sedang dalam pengembangan.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openWarningList(BuildContext context, WidgetRef ref) {
    final warnings = ref.read(earlyWarningProvider);

    warnings.when(
      data: (warningList) {
        final activeWarnings = warningList
            .where(
              (w) => w.level != WarningLevel.aman,
            )
            .toList();

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => WarningListScreen(warnings: activeWarnings),
          ),
        );
      },
      loading: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Memuat peringatan...')),
        );
      },
      error: (error, stack) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat peringatan: $error')),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final latest = ref.watch(latestEarthquakeProvider);
    final recent = ref.watch(recentEarthquakesProvider);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(latestEarthquakeProvider);
            ref.invalidate(recentEarthquakesProvider);

            await ref.read(latestEarthquakeProvider.future);
          },
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              // =====================================
              // HEADER
              // =====================================

              Container(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 25),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF102D3B),
                      Color(0xFF20556A),
                    ],
                  ),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(28),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.shield_rounded,
                          color: Colors.cyanAccent,
                          size: 32,
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'SIAGA BENCANA',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => _comingSoon(context, 'Notifikasi'),
                          icon: const Icon(
                            Icons.notifications_none,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // LOKASI
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            color: Colors.blue,
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'LOKASI ANDA',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                                Text(
                                  'Aktifkan GPS untuk mendeteksi lokasi',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => _comingSoon(
                              context,
                              'Deteksi lokasi GPS',
                            ),
                            icon: const Icon(
                              Icons.my_location,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // PERINGATAN DINI
                    _buildWarningBanner(ref, context),

                    const SizedBox(height: 22),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // =====================================
              // GEMPA TERBARU
              // =====================================

              _sectionTitle(
                'Gempa Bumi Terbaru',
                'Informasi langsung dari BMKG',
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: latest.when(
                  data: (quake) => Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF29B6C8),
                          Color(0xFF477DE0),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Color.fromRGBO(0, 0, 255, 51),
                          blurRadius: 12,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'DATA GEMPA BMKG',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color.fromRGBO(255, 255, 255, 36),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${quake.magnitudo} SR',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          quake.wilayah,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time,
                              color: Colors.white70,
                              size: 14,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                '${quake.tanggal}, ${quake.jam}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Kedalaman: ${quake.kedalaman}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Potensi: ${quake.potensi}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  loading: () => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  error: (error, stack) => Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Gagal memuat data BMKG: $error',
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // =====================================
              // LAYANAN KESIAPSIAGAAN (11 FEATURES)
              // =====================================

              _sectionTitle(
                'Layanan Kesiapsiagaan',
                'Akses cepat seluruh layanan bencana',
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: GridView.count(
                  crossAxisCount: 4,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 18,
                  childAspectRatio: 0.82,
                  children: [
                    // 1. Peta Risiko
                    _feature(
                      context,
                      Icons.map_rounded,
                      'Peta Risiko',
                      Colors.green,
                      () => _openPage(
                        context,
                        const DisasterMapScreen(),
                      ),
                    ),

                    // 2. Info Cuaca
                    _feature(
                      context,
                      Icons.cloud_rounded,
                      'Info Cuaca',
                      Colors.orange,
                      () => _openPage(
                        context,
                        const WeatherScreen(),
                      ),
                    ),

                    // 3. Peringatan / Warning
                    _feature(
                      context,
                      Icons.notifications_active,
                      'Peringatan',
                      Colors.red,
                      () => _openWarningList(context, ref),
                    ),

                    // 4. SOS Darurat
                    _feature(
                      context,
                      Icons.sos,
                      'SOS Darurat',
                      Colors.redAccent,
                      () => _openPage(
                        context,
                        const SosScreen(),
                      ),
                    ),

                    // 5. Evakuasi
                    _feature(
                      context,
                      Icons.route_rounded,
                      'Evakuasi',
                      Colors.blue,
                      () => _openPage(
                        context,
                        const EvacuationScreen(),
                      ),
                    ),

                    // 6. Tas Siaga
                    _feature(
                      context,
                      Icons.backpack_rounded,
                      'Tas Siaga',
                      Colors.teal,
                      () => _openPage(
                        context,
                        const EmergencyBagScreen(),
                      ),
                    ),

                    // 7. P3K
                    _feature(
                      context,
                      Icons.medical_services_rounded,
                      'P3K',
                      Colors.pink,
                      () => _openPage(
                        context,
                        const FirstAidScreen(),
                      ),
                    ),

                    // 8. Berita
                    _feature(
                      context,
                      Icons.newspaper_rounded,
                      'Berita',
                      Colors.purple,
                      () => _openPage(
                        context,
                        const NewsScreen(),
                      ),
                    ),

                    // 9. Laporan
                    _feature(
                      context,
                      Icons.report_problem_rounded,
                      'Laporan',
                      Colors.deepOrange,
                      () => _openPage(
                        context,
                        const ReportScreen(),
                      ),
                    ),

                    // 10. Gunung Api
                    _feature(
                      context,
                      Icons.landscape_rounded,
                      'Gunung Api',
                      Colors.brown,
                      () => _openPage(
                        context,
                        const VolcanoScreen(),
                      ),
                    ),

                    // 11. Rumah Sakit
                    _feature(
                      context,
                      Icons.local_hospital_rounded,
                      'Rumah Sakit',
                      Colors.red,
                      () => _openPage(
                        context,
                        const HospitalScreen(),
                      ),
                    ),

                    // 12. Mode Offline
                    _feature(
                      context,
                      Icons.cloud_off_rounded,
                      'Mode Offline',
                      Colors.blueGrey,
                      () => _openPage(
                        context,
                        const OfflineScreen(),
                      ),
                    ),

                    // 13. Riwayat Bencana
                    _feature(
                      context,
                      Icons.history_rounded,
                      'Riwayat Bencana',
                      Colors.indigo,
                      () => _openPage(
                        context,
                        const DisasterHistoryScreen(),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // =====================================
              // TOMBOL DARURAT
              // =====================================

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: InkWell(
                  onTap: () => _openPage(
                    context,
                    const SosScreen(),
                  ),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD93636),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.sos,
                          color: Colors.white,
                          size: 42,
                        ),
                        SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'BUTUH BANTUAN DARURAT?',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Buka pusat bantuan darurat',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.white,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // =====================================
              // RIWAYAT GEMPA
              // =====================================

              _sectionTitle(
                'Aktivitas Seismik Terkini',
                'Riwayat gempa dari server BMKG',
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: recent.when(
                  data: (earthquakes) {
                    if (earthquakes.isEmpty) {
                      return const Text(
                        'Belum ada data gempa.',
                      );
                    }

                    return Column(
                      children: earthquakes.take(5).map((quake) {
                        return Card(
                          elevation: 0,
                          color: Colors.white,
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: Color(0xFFFFF0D9),
                              child: Icon(
                                Icons.waves,
                                color: Colors.orange,
                              ),
                            ),
                            title: Text(
                              quake.wilayah,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            subtitle: Text(
                              '${quake.tanggal} \u2022 ${quake.jam}\n'
                              'Kedalaman: ${quake.kedalaman}',
                              style: const TextStyle(fontSize: 11),
                            ),
                            trailing: Text(
                              '${quake.magnitudo} SR',
                              style: const TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            isThreeLine: true,
                          ),
                        );
                      }).toList(),
                    );
                  },
                  loading: () => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  error: (error, stack) => Text(
                    'Gagal memuat riwayat gempa: $error',
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================
  // JUDUL BAGIAN
  // =====================================

  Widget _sectionTitle(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF183447),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // ITEM LAYANAN
  // =====================================

  Widget _feature(
    BuildContext context,
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: Color.fromRGBO(
                (color.r * 255).round(),
                (color.g * 255).round(),
                (color.b * 255).round(),
                0.12,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: color,
              size: 27,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Color(0xFF334155),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // PERINGATAN DINI BANNER
  // =====================================

  Widget _buildWarningBanner(WidgetRef ref, BuildContext context) {
    final warnings = ref.watch(earlyWarningProvider);

    return warnings.when(
      data: (warningList) {
        final activeWarnings =
            warningList.where((w) => w.level != WarningLevel.aman).toList();

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _warningBannerColor(activeWarnings),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color:
                  _borderColorFromBanner(_warningBannerColor(activeWarnings)),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.orangeAccent,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'PERINGATAN DINI BENCANA',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          activeWarnings.isEmpty
                              ? 'Tidak ada peringatan aktif dari sumber yang terverifikasi.'
                              : '${activeWarnings.length} peringatan aktif di ${_warningRegions(activeWarnings)}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (activeWarnings.isNotEmpty)
                    IconButton(
                      onPressed: () => _openWarningList(context, ref),
                      icon: const Icon(
                        Icons.chevron_right,
                        color: Colors.white,
                      ),
                      tooltip: 'Lihat semua peringatan',
                    ),
                ],
              ),
            ],
          ),
        );
      },
      loading: () => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color.fromRGBO(255, 0, 0, 38),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color.fromRGBO(255, 102, 0, 127),
          ),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Colors.orangeAccent,
              size: 28,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PERINGATAN DINI BENCANA',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Memuat peringatan...',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      error: (error, stack) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color.fromRGBO(255, 0, 0, 38),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color.fromRGBO(255, 102, 0, 127),
          ),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Colors.orangeAccent,
              size: 28,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PERINGATAN DINI BENCANA',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Gagal memuat peringatan.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _warningBannerColor(List<DisasterWarning> warnings) {
    if (warnings.isEmpty) return const Color.fromRGBO(46, 173, 103, 38);
    final maxLevel = warnings.map((w) => w.level).reduce((a, b) {
      final aIndex = WarningLevel.values.indexOf(a);
      final bIndex = WarningLevel.values.indexOf(b);
      return aIndex > bIndex ? a : b;
    });
    switch (maxLevel) {
      case WarningLevel.bahaya:
        return const Color.fromRGBO(255, 0, 0, 38);
      case WarningLevel.siaga:
        return const Color.fromRGBO(255, 145, 0, 38);
      case WarningLevel.waspada:
        return const Color.fromRGBO(255, 179, 0, 38);
      case WarningLevel.aman:
        return const Color.fromRGBO(46, 173, 103, 38);
    }
  }

  Color _borderColorFromBanner(Color bannerColor) {
    // Extract opacity and create border color
    if (bannerColor == const Color.fromRGBO(46, 173, 103, 38)) {
      return const Color.fromRGBO(46, 173, 103, 127);
    } else if (bannerColor == const Color.fromRGBO(255, 0, 0, 38)) {
      return const Color.fromRGBO(255, 0, 0, 127);
    } else if (bannerColor == const Color.fromRGBO(255, 145, 0, 38)) {
      return const Color.fromRGBO(255, 145, 0, 127);
    } else if (bannerColor == const Color.fromRGBO(255, 179, 0, 38)) {
      return const Color.fromRGBO(255, 179, 0, 127);
    }
    return const Color.fromRGBO(255, 0, 0, 127);
  }

  String _warningRegions(List<DisasterWarning> warnings) {
    final regions = warnings.map((w) => w.region).toSet();
    return regions.take(3).join(', ');
  }
}

// =====================================================
// HALAMAN KABAR / EDUKASI BENCANA
// =====================================================

class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kabar & Edukasi Mitigasi'),
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          Card(
            child: ListTile(
              leading: Icon(
                Icons.security,
                color: Colors.green,
                size: 36,
              ),
              title: Text(
                'Langkah Tanggap Darurat Saat Terjadi Gempa',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '1. Lindungi kepala di bawah meja\n'
                '2. Jauhi kaca dan bangunan tinggi\n'
                '3. Cari titik kumpul terbuka yang aman.',
              ),
            ),
          ),
          SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.newspaper,
                color: Colors.purple,
                size: 36,
              ),
              title: Text(
                'Pusat Krisis BMKG Tingkatkan Pemantauan Seismik',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                'Pembaruan data seismograf nasional untuk '
                'mendeteksi potensi anomali cuaca dan gempa.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
