import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../models/weather_model.dart';
import '../providers/weather_provider.dart';

class WeatherScreen extends ConsumerStatefulWidget {
  const WeatherScreen({super.key});

  @override
  ConsumerState<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends ConsumerState<WeatherScreen> {
  DateTime? _lastUpdated;
  ProviderSubscription? _weatherSubscription;

  static const Color primaryColor = Color(0xFF123B50);
  static const Color backgroundColor = Color(0xFFF3F6FA);
  static const Color textColor = Color(0xFF183447);
  static const Color secondaryTextColor = Color(0xFF64748B);

  @override
  void initState() {
    super.initState();
    _weatherSubscription = ref.listenManual(weatherProvider, (_, next) {
      if (next.hasValue && mounted) {
        setState(() {
          _lastUpdated = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    _weatherSubscription?.close();
    super.dispose();
  }

  // =====================================================
  // 1. INFORMASI CUACA BERDASARKAN KODE WMO
  // =====================================================

  Map<String, dynamic> _weatherInfo(int code) {
    if (code == 0) {
      return {
        'name': 'Cerah',
        'icon': Icons.wb_sunny_rounded,
        'color': Colors.orange,
      };
    }

    if (code <= 3) {
      return {
        'name': 'Berawan',
        'icon': Icons.cloud_rounded,
        'color': Colors.blueGrey,
      };
    }

    if (code == 45 || code == 48) {
      return {
        'name': 'Berkabut',
        'icon': Icons.foggy,
        'color': Colors.blueGrey,
      };
    }

    if (code >= 51 && code <= 57) {
      return {
        'name': 'Gerimis',
        'icon': Icons.grain,
        'color': Colors.lightBlue,
      };
    }

    if (code >= 61 && code <= 67) {
      return {
        'name': 'Hujan',
        'icon': Icons.water_drop,
        'color': Colors.blue,
      };
    }

    if (code >= 71 && code <= 77) {
      return {
        'name': 'Salju',
        'icon': Icons.ac_unit,
        'color': Colors.lightBlue,
      };
    }

    if (code >= 80 && code <= 82) {
      return {
        'name': 'Hujan Lebat',
        'icon': Icons.thunderstorm,
        'color': Colors.indigo,
      };
    }

    if (code >= 85 && code <= 86) {
      return {
        'name': 'Hujan Salju',
        'icon': Icons.ac_unit,
        'color': Colors.lightBlue,
      };
    }

    if (code >= 95) {
      return {
        'name': 'Badai Petir',
        'icon': Icons.thunderstorm_rounded,
        'color': Colors.deepPurple,
      };
    }

    return {
      'name': 'Tidak diketahui',
      'icon': Icons.cloud_outlined,
      'color': Colors.grey,
    };
  }

  // =====================================================
  // 2. ARAH ANGIN
  // =====================================================

  String _windDirection(double degree) {
    final value = degree;

    if (value >= 337.5 || value < 22.5) return 'Utara';
    if (value < 67.5) return 'Timur Laut';
    if (value < 112.5) return 'Timur';
    if (value < 157.5) return 'Tenggara';
    if (value < 202.5) return 'Selatan';
    if (value < 247.5) return 'Barat Daya';
    if (value < 292.5) return 'Barat';
    return 'Barat Laut';
  }

  // =====================================================
  // 3. NAMA HARI
  // =====================================================

  String _dayName(String date) {
    final day = DateTime.parse(date).weekday;

    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];

    return days[day - 1];
  }

  // =====================================================
  // 4. WAKTU PEMBARUAN DATA
  // =====================================================

  String get _updatedText {
    if (_lastUpdated == null) {
      return 'Belum diperbarui';
    }

    return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(_lastUpdated!);
  }

  // =====================================================
  // 5. PERINGATAN CUACA
  // =====================================================

  Map<String, dynamic> _getWeatherWarning(WeatherCurrent current) {
    final code = current.weatherCode;
    final wind = current.windSpeed;
    final gust = current.windGusts;
    final rain = current.precipitation;

    if (code >= 95) {
      return {
        'level': 'WASPADA BADAI PETIR',
        'description': 'Terdapat indikasi badai petir. Hindari area terbuka, '
            'pohon tinggi, dan peralatan listrik.',
        'color': Colors.red,
        'icon': Icons.thunderstorm,
      };
    }

    if (wind >= 50 || gust >= 70) {
      return {
        'level': 'WASPADA ANGIN KENCANG',
        'description': 'Kecepatan angin cukup tinggi. Hindari pohon besar '
            'dan benda yang mudah tertiup angin.',
        'color': Colors.deepOrange,
        'icon': Icons.air,
      };
    }

    if (rain >= 20 || (code >= 80 && code <= 82)) {
      return {
        'level': 'WASPADA HUJAN LEBAT',
        'description': 'Terdapat indikasi hujan lebat. Hindari daerah '
            'rawan banjir dan genangan air.',
        'color': Colors.orange,
        'icon': Icons.water_drop,
      };
    }

    return {
      'level': 'KONDISI CUACA NORMAL',
      'description': 'Tidak ditemukan indikator cuaca ekstrem berdasarkan '
          'kondisi saat ini. Tetap pantau informasi resmi BMKG.',
      'color': Colors.green,
      'icon': Icons.check_circle,
    };
  }

  // =====================================================
  // 6. REKOMENDASI KESELAMATAN
  // =====================================================

  List<String> _getSafetyRecommendations(WeatherCurrent current) {
    final code = current.weatherCode;
    final wind = current.windSpeed;
    final rain = current.precipitation;
    final temperature = current.temperature;

    final List<String> recommendations = [];

    if (code >= 95) {
      recommendations.add(
        'Berlindung di dalam bangunan yang aman ketika terjadi petir.',
      );
      recommendations.add(
        'Hindari penggunaan perangkat listrik berkabel saat badai petir.',
      );
    }

    if (wind >= 50) {
      recommendations.add(
        'Hindari pohon besar, papan reklame, dan bangunan tidak kokoh.',
      );
    }

    if (rain >= 10 || (code >= 80 && code <= 82)) {
      recommendations.add(
        'Siapkan payung atau jas hujan ketika bepergian.',
      );
      recommendations.add(
        'Hindari jalan yang tergenang dan daerah rawan banjir.',
      );
    }

    if (temperature >= 33) {
      recommendations.add(
        'Perbanyak minum air putih dan hindari paparan matahari terlalu lama.',
      );
    }

    if (code == 45 || code == 48) {
      recommendations.add(
        'Kurangi kecepatan berkendara karena jarak pandang dapat berkurang.',
      );
    }

    if (recommendations.isEmpty) {
      recommendations.add(
        'Kondisi cuaca relatif normal. Tetap pantau perubahan cuaca.',
      );
      recommendations.add(
        'Siapkan perlengkapan sesuai aktivitas di luar ruangan.',
      );
    }

    return recommendations;
  }

  // =====================================================
  // 7. JUDUL BAGIAN
  // =====================================================

  Widget _sectionTitle(String title, {String? subtitle}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: secondaryTextColor,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // =====================================================
  // 8. KARTU DETAIL
  // =====================================================

  Widget _detailCard(
    IconData icon,
    String title,
    String value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE8EDF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: textColor,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              color: secondaryTextColor,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // 9. CUACA SAAT INI
  // =====================================================

  Widget _buildCurrentWeather(WeatherData weatherData) {
    final current = weatherData.current;
    final info = _weatherInfo(current.weatherCode);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF20B6CC),
            Color(0xFF427CE0),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.18),
            blurRadius: 15,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.location_on,
                color: Colors.white,
                size: 17,
              ),
              SizedBox(width: 5),
              Text(
                'LOKASI ANDA',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            weatherData.locationName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Icon(
                info['icon'],
                size: 65,
                color: Colors.white,
              ),
              const SizedBox(width: 18),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${current.temperature.toStringAsFixed(0)}°C',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 45,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    info['name'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Divider(color: Colors.white30, height: 30),
          Text(
            'Terasa seperti ${current.apparentTemperature.toStringAsFixed(0)}°C',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Kelembapan ${current.humidity.toStringAsFixed(0)}%',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // 10. PRAKIRAAN 24 JAM
  // =====================================================

  Widget _buildHourlyForecast(List<HourlyWeather> hourly) {
    if (hourly.isEmpty) {
      return const Text(
        'Data prakiraan per jam tidak tersedia.',
        style: TextStyle(color: textColor),
      );
    }

    return SizedBox(
      height: 205,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: hourly.length,
        itemBuilder: (context, index) {
          final hour = hourly[index];
          final info = _weatherInfo(hour.weatherCode);

          final time = DateTime.parse(hour.time);
          final label = DateFormat('HH:mm').format(time);

          final probability = hour.precipitationProbability.toInt();
          final precipitation = hour.precipitation;

          final Color rainColor = probability >= 70
              ? Colors.red
              : probability >= 40
                  ? Colors.orange
                  : Colors.blue;

          return Container(
            width: 112,
            margin: const EdgeInsets.only(right: 10),
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 13,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFFE5EAF0),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: textColor,
                  ),
                ),
                Icon(
                  info['icon'],
                  color: info['color'],
                  size: 29,
                ),
                Text(
                  '${hour.temperature.toStringAsFixed(0)}°',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.water_drop,
                          size: 13,
                          color: rainColor,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '$probability%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: rainColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Peluang hujan',
                      style: TextStyle(
                        fontSize: 9,
                        color: secondaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${precipitation.toStringAsFixed(1)} mm',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // =====================================================
  // 11. PRAKIRAAN 7 HARI
  // =====================================================

  Widget _buildDailyForecast(List<DailyWeather> daily) {
    return Column(
      children: daily.map((day) {
        final info = _weatherInfo(day.weatherCode);

        final probability = day.precipitationProbability.toInt();
        final rain = day.precipitationSum;

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 15,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: const Color(0xFFE8EDF3),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  _dayName(day.date),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: textColor,
                  ),
                ),
              ),
              Icon(
                info['icon'],
                color: info['color'],
                size: 25,
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: Text(
                  info['name'],
                  style: const TextStyle(
                    fontSize: 11,
                    color: textColor,
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${day.temperatureMin.toStringAsFixed(0)}° / ${day.temperatureMax.toStringAsFixed(0)}°',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Hujan $probability%',
                    style: TextStyle(
                      fontSize: 10,
                      color: probability >= 70 ? Colors.red : Colors.blue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${rain.toStringAsFixed(1)} mm',
                    style: const TextStyle(
                      fontSize: 10,
                      color: secondaryTextColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // =====================================================
  // 12. PERINGATAN CUACA
  // =====================================================

  Widget _buildWarning(WeatherData weatherData) {
    final warning = _getWeatherWarning(weatherData.current);
    final Color color = warning['color'];

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            warning['icon'],
            color: color,
            size: 30,
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  warning['level'],
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  warning['description'],
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // 13. REKOMENDASI KESELAMATAN
  // =====================================================

  Widget _buildSafetyRecommendations(WeatherData weatherData) {
    final recommendations = _getSafetyRecommendations(weatherData.current);

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        children: recommendations.map((recommendation) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.verified_user,
                  color: Colors.green,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    recommendation,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: textColor,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // =====================================================
  // 14. INFORMASI PEMBARUAN
  // =====================================================

  Widget _buildUpdateInfo() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F1F8),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.update_rounded,
            color: primaryColor,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pembaruan data terakhir',
                  style: TextStyle(
                    fontSize: 11,
                    color: secondaryTextColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _updatedText,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => ref.refresh(weatherProvider),
            tooltip: 'Perbarui data',
            icon: const Icon(
              Icons.refresh,
              color: primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // 15. HALAMAN UTAMA (KONTEN)
  // =====================================================

  Widget _buildContent(BuildContext context, WeatherData weatherData) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Informasi Cuaca',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => ref.refresh(weatherProvider),
            icon: const Icon(Icons.refresh),
            tooltip: 'Perbarui cuaca',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.refresh(weatherProvider),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(18),
          children: [
            _buildCurrentWeather(weatherData),
            const SizedBox(height: 14),
            _buildUpdateInfo(),
            const SizedBox(height: 25),
            _sectionTitle(
              'Detail Kondisi Cuaca',
              subtitle: 'Informasi cuaca berdasarkan lokasi GPS',
            ),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                _detailCard(
                  Icons.water_drop,
                  'Kelembapan',
                  '${weatherData.current.humidity.toStringAsFixed(0)}%',
                  Colors.blue,
                ),
                _detailCard(
                  Icons.air,
                  'Kecepatan Angin',
                  '${weatherData.current.windSpeed.toStringAsFixed(0)} km/jam',
                  Colors.teal,
                ),
                _detailCard(
                  Icons.explore,
                  'Arah Angin',
                  _windDirection(weatherData.current.windDirection),
                  Colors.indigo,
                ),
                _detailCard(
                  Icons.thermostat,
                  'Suhu Terasa',
                  '${weatherData.current.apparentTemperature.toStringAsFixed(0)}°C',
                  Colors.orange,
                ),
                _detailCard(
                  Icons.water,
                  'Curah Hujan',
                  '${weatherData.current.precipitation.toStringAsFixed(0)} mm',
                  Colors.blue,
                ),
                _detailCard(
                  Icons.air_rounded,
                  'Hembusan Angin',
                  '${weatherData.current.windGusts.toStringAsFixed(0)} km/jam',
                  Colors.deepOrange,
                ),
              ],
            ),
            const SizedBox(height: 27),
            _sectionTitle(
              'Prakiraan Cuaca 24 Jam',
              subtitle:
                  'Suhu, kondisi cuaca, peluang hujan, dan curah hujan setiap jam',
            ),
            _buildHourlyForecast(weatherData.hourly),
            const SizedBox(height: 27),
            _sectionTitle(
              'Prakiraan Cuaca 7 Hari',
              subtitle: 'Prediksi kondisi cuaca dan kemungkinan hujan mingguan',
            ),
            _buildDailyForecast(weatherData.daily),
            const SizedBox(height: 27),
            _sectionTitle(
              'Peringatan Kondisi Cuaca',
              subtitle: 'Indikator otomatis berdasarkan data cuaca saat ini',
            ),
            _buildWarning(weatherData),
            const SizedBox(height: 27),
            _sectionTitle(
              'Rekomendasi Keselamatan',
              subtitle: 'Saran tindakan berdasarkan kondisi cuaca',
            ),
            _buildSafetyRecommendations(weatherData),
            const SizedBox(height: 25),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F1F8),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.cloud_done,
                    color: primaryColor,
                    size: 25,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'SUMBER INFORMASI CUACA',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                      color: primaryColor,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Data cuaca diperoleh dari Open-Meteo API '
                    'berdasarkan koordinat GPS. Peringatan pada '
                    'halaman ini merupakan indikator otomatis, '
                    'bukan peringatan resmi BMKG. Untuk informasi '
                    'peringatan resmi, pantau kanal BMKG.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      color: secondaryTextColor,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // 16. TAMPILAN ERROR
  // =====================================================

  Widget _buildError(BuildContext context, Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off,
              color: Colors.amber,
              size: 55,
            ),
            const SizedBox(height: 15),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: textColor,
              ),
            ),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: () => ref.refresh(weatherProvider),
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
            const SizedBox(height: 10),
            const Text(
              'Pastikan GPS aktif dan koneksi internet stabil.',
              style: TextStyle(
                fontSize: 11,
                color: secondaryTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final weatherAsync = ref.watch(weatherProvider);

    return weatherAsync.when(
      data: (weatherData) => _buildContent(context, weatherData),
      loading: () => const Scaffold(
        backgroundColor: backgroundColor,
        body: Center(
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stack) => _buildError(context, error),
    );
  }
}
