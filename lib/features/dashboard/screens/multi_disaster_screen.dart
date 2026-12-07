import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:siaga_bencana/features/earthquake/models/earthquake_model.dart';
import 'package:siaga_bencana/features/earthquake/providers/earthquake_provider.dart';
import 'package:siaga_bencana/features/earthquake/screens/earthquake_screen.dart';
import 'package:siaga_bencana/features/early_warning/models/warning_model.dart';
import 'package:siaga_bencana/features/early_warning/providers/early_warning_provider.dart';
import 'package:siaga_bencana/features/early_warning/screens/warning_detail_screen.dart';
import 'package:siaga_bencana/features/weather/models/weather_model.dart';
import 'package:siaga_bencana/features/weather/providers/weather_provider.dart';
import 'package:siaga_bencana/features/weather/screens/weather_screen.dart';

class MultiDisasterScreen extends ConsumerStatefulWidget {
  const MultiDisasterScreen({super.key});

  @override
  ConsumerState<MultiDisasterScreen> createState() =>
      _MultiDisasterScreenState();
}

class _MultiDisasterScreenState extends ConsumerState<MultiDisasterScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final latestEq = ref.watch(latestEarthquakeProvider);
    final warnings = ref.watch(earlyWarningProvider);
    final weather = ref.watch(weatherProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitoring Multi-Bencana'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: const Color(0xFF2EAD67),
          labelColor: const Color(0xFF2EAD67),
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: 'Ringkasan'),
            Tab(text: 'Gempa Bumi'),
            Tab(text: 'Cuaca'),
            Tab(text: 'Peringatan'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildSummaryTab(latestEq, warnings, weather),
          _buildEarthquakeTab(latestEq),
          _buildWeatherTab(weather),
          _buildWarningTab(warnings),
        ],
      ),
    );
  }

  Widget _buildSummaryTab(
    AsyncValue<EarthquakeModel> latestEq,
    AsyncValue<List<DisasterWarning>> warnings,
    AsyncValue<WeatherData> weather,
  ) {
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(latestEarthquakeProvider);
        ref.invalidate(earlyWarningProvider);
        ref.invalidate(weatherProvider);
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader(
              'Status Terkini', 'Data diperbarui secara otomatis'),
          latestEq.when(
            data: (eq) => _buildEarthquakeSummaryCard(eq),
            loading: () => _buildLoadingCard('Memuat data gempa...'),
            error: (e, _) => _buildErrorCard('Gagal memuat gempa: $e'),
          ),
          const SizedBox(height: 16),
          warnings.when(
            data: (warningList) {
              final activeWarnings = warningList
                  .where((w) => w.level != WarningLevel.aman)
                  .toList();
              return _buildWarningSummaryCard(activeWarnings);
            },
            loading: () => _buildLoadingCard('Memuat peringatan...'),
            error: (e, _) => _buildErrorCard('Gagal memuat peringatan: $e'),
          ),
          const SizedBox(height: 16),
          weather.when(
            data: (w) => _buildWeatherSummaryCard(w),
            loading: () => _buildLoadingCard('Memuat cuaca...'),
            error: (e, _) => _buildErrorCard('Gagal memuat cuaca: $e'),
          ),
          const SizedBox(height: 16),
          _buildQuickActions(),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF183447),
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildEarthquakeSummaryCard(EarthquakeModel eq) {
    final mag = double.tryParse(eq.magnitudo) ?? 0.0;
    Color magColor;
    if (mag >= 6.0) {
      magColor = const Color(0xFFE53935);
    } else if (mag >= 4.5) {
      magColor = const Color(0xFFFB8C00);
    } else {
      magColor = const Color(0xFF2EAD67);
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _tabController.animateTo(1),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: magColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: magColor, width: 2),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        eq.magnitudo,
                        style: TextStyle(
                          color: magColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text('SR',
                          style: TextStyle(
                              color: magColor,
                              fontSize: 9,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.waves, color: Color(0xFF2EAD67), size: 18),
                        SizedBox(width: 6),
                        Text('Gempa Bumi Terbaru',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      eq.wilayah,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${eq.tanggal}, ${eq.jam} • Kedalaman: ${eq.kedalaman}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    Text(
                      'Potensi: ${eq.potensi}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWarningSummaryCard(List<DisasterWarning> activeWarnings) {
    if (activeWarnings.isEmpty) {
      return Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: const Color(0xFF2EAD67).withValues(alpha: 0.1),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.check_circle,
                  color: Color(0xFF2EAD67), size: 28),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tidak Ada Peringatan Aktif',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Color(0xFF2EAD67))),
                    Text('Semua sumber menunjukkan kondisi normal',
                        style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => _tabController.animateTo(3),
                child: const Text('Lihat Semua'),
              ),
            ],
          ),
        ),
      );
    }

    final maxWarning = activeWarnings.reduce((a, b) =>
        WarningLevel.values.indexOf(a.level) >
                WarningLevel.values.indexOf(b.level)
            ? a
            : b);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: maxWarning.levelColor.withValues(alpha: 0.1),
      borderOnForeground: true,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(maxWarning.typeIcon,
                    color: maxWarning.levelColor, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${activeWarnings.length} Peringatan Aktif',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: maxWarning.levelColor),
                      ),
                      Text(
                        'Tingkat tertinggi: ${maxWarning.levelLabel}',
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => _tabController.animateTo(3),
                  child: const Text('Lihat Semua'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: activeWarnings.length,
                itemBuilder: (context, index) {
                  final w = activeWarnings[index];
                  return Container(
                    width: 200,
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: w.levelColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: w.levelColor.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Icon(w.typeIcon, color: w.levelColor, size: 18),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                w.typeLabel,
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: w.levelColor),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          w.title,
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          w.region,
                          style:
                              const TextStyle(fontSize: 11, color: Colors.grey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherSummaryCard(WeatherData weather) {
    final current = weather.current;
    final info = _weatherInfo(current.weatherCode);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _tabController.animateTo(2),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(info['icon'], size: 48, color: info['color']),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.cloud_rounded,
                            color: Color(0xFF427CE0), size: 18),
                        SizedBox(width: 6),
                        Text('Cuaca Saat Ini',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      weather.locationName,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          '${current.temperature.toStringAsFixed(0)}°C',
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 8),
                        Text(info['name'],
                            style:
                                TextStyle(fontSize: 14, color: info['color'])),
                      ],
                    ),
                    Text(
                      'Terasa ${current.apparentTemperature.toStringAsFixed(0)}°C • '
                      'Hujan ${current.precipitation.toStringAsFixed(1)}mm',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Aksi Cepat', 'Akses fitur darurat dan panduan'),
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.85,
          children: [
            _quickAction(
              Icons.map_rounded,
              'Peta Risiko',
              Colors.green,
              () => _navigateToMap(),
            ),
            _quickAction(
              Icons.sos,
              'SOS Darurat',
              Colors.redAccent,
              () => _navigateToSOS(),
            ),
            _quickAction(
              Icons.route_rounded,
              'Evakuasi',
              Colors.blue,
              () => _navigateToEvacuation(),
            ),
            _quickAction(
              Icons.backpack_rounded,
              'Tas Siaga',
              Colors.teal,
              () => _navigateToEmergencyBag(),
            ),
            _quickAction(
              Icons.medical_services_rounded,
              'P3K',
              Colors.pink,
              () => _navigateToFirstAid(),
            ),
            _quickAction(
              Icons.report_problem_rounded,
              'Laporan',
              Colors.deepOrange,
              () => _navigateToReport(),
            ),
            _quickAction(
              Icons.landscape_rounded,
              'Gunung Api',
              Colors.brown,
              () => _navigateToVolcano(),
            ),
            _quickAction(
              Icons.local_hospital_rounded,
              'Rumah Sakit',
              Colors.red,
              () => _navigateToHospital(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _quickAction(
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
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 27),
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

  Widget _buildEarthquakeTab(AsyncValue<EarthquakeModel> latestEq) {
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(latestEarthquakeProvider),
      child: latestEq.when(
        data: (eq) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildEarthquakeSummaryCard(eq),
              const SizedBox(height: 16),
              _buildSectionHeader(
                  'Lihat Semua Gempa', 'Buka halaman monitoring gempa lengkap'),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const EarthquakeScreen()),
                  ),
                  icon: const Icon(Icons.show_chart),
                  label: const Text('Buka Monitoring Gempa Lengkap'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF427CE0),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Gagal memuat: $e')),
      ),
    );
  }

  Widget _buildWeatherTab(AsyncValue<WeatherData> weather) {
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(weatherProvider),
      child: weather.when(
        data: (w) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildWeatherSummaryCard(w),
              const SizedBox(height: 16),
              _buildSectionHeader('Lihat Detail Cuaca',
                  'Prakiraan 24 jam, 7 hari, dan peringatan'),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const WeatherScreen()),
                  ),
                  icon: const Icon(Icons.cloud_rounded),
                  label: const Text('Buka Info Cuaca Lengkap'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF427CE0),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Gagal memuat: $e')),
      ),
    );
  }

  Widget _buildWarningTab(AsyncValue<List<DisasterWarning>> warnings) {
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(earlyWarningProvider),
      child: warnings.when(
        data: (warningList) {
          final activeWarnings =
              warningList.where((w) => w.level != WarningLevel.aman).toList();

          if (activeWarnings.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, color: Color(0xFF2EAD67), size: 64),
                  SizedBox(height: 16),
                  Text('Tidak Ada Peringatan Aktif',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87)),
                  Text('Semua sumber menunjukkan kondisi normal',
                      style: TextStyle(fontSize: 14, color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: activeWarnings.length,
            itemBuilder: (context, index) {
              final warning = activeWarnings[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                color: Colors.white,
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: warning.levelColor.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      warning.typeIcon,
                      color: warning.levelColor,
                      size: 28,
                    ),
                  ),
                  title: Text(
                    warning.title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Colors.black87),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.location_on,
                              size: 14, color: Colors.grey),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              warning.region,
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.access_time,
                              size: 14, color: Colors.grey),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              warning.publishedText,
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: warning.levelColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              warning.levelLabel,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: warning.levelColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              warning.isOfficial ? 'BMKG' : 'Open-Meteo',
                              style: const TextStyle(
                                  fontSize: 10, color: Colors.grey),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => WarningDetailScreen(warning: warning),
                    ),
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Gagal memuat: $e')),
      ),
    );
  }

  Widget _buildLoadingCard(String message) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 16),
            Text(message, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorCard(String message) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(width: 12),
            Expanded(
              child: Text(message, style: const TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, dynamic> _weatherInfo(int code) {
    if (code == 0) {
      return {
        'name': 'Cerah',
        'icon': Icons.wb_sunny_rounded,
        'color': Colors.orange
      };
    }
    if (code <= 3) {
      return {
        'name': 'Berawan',
        'icon': Icons.cloud_rounded,
        'color': Colors.blueGrey
      };
    }
    if (code == 45 || code == 48) {
      return {
        'name': 'Berkabut',
        'icon': Icons.foggy,
        'color': Colors.blueGrey
      };
    }
    if (code >= 51 && code <= 57) {
      return {
        'name': 'Gerimis',
        'icon': Icons.grain,
        'color': Colors.lightBlue
      };
    }
    if (code >= 61 && code <= 67) {
      return {'name': 'Hujan', 'icon': Icons.water_drop, 'color': Colors.blue};
    }
    if (code >= 71 && code <= 77) {
      return {
        'name': 'Salju',
        'icon': Icons.ac_unit,
        'color': Colors.lightBlue
      };
    }
    if (code >= 80 && code <= 82) {
      return {
        'name': 'Hujan Lebat',
        'icon': Icons.thunderstorm,
        'color': Colors.indigo
      };
    }
    if (code >= 85 && code <= 86) {
      return {
        'name': 'Hujan Salju',
        'icon': Icons.ac_unit,
        'color': Colors.lightBlue
      };
    }
    if (code >= 95) {
      return {
        'name': 'Badai Petir',
        'icon': Icons.thunderstorm_rounded,
        'color': Colors.deepPurple
      };
    }
    return {
      'name': 'Tidak diketahui',
      'icon': Icons.cloud_outlined,
      'color': Colors.grey
    };
  }

  void _navigateToMap() {
    Navigator.pushNamed(context, '/map');
  }

  void _navigateToSOS() {
    Navigator.pushNamed(context, '/sos');
  }

  void _navigateToEvacuation() {
    Navigator.pushNamed(context, '/evacuation');
  }

  void _navigateToEmergencyBag() {
    Navigator.pushNamed(context, '/emergency-bag');
  }

  void _navigateToFirstAid() {
    Navigator.pushNamed(context, '/first-aid');
  }

  void _navigateToReport() {
    Navigator.pushNamed(context, '/report');
  }

  void _navigateToVolcano() {
    Navigator.pushNamed(context, '/volcano');
  }

  void _navigateToHospital() {
    Navigator.pushNamed(context, '/hospital');
  }
}
