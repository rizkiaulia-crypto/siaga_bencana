import 'package:dio/dio.dart';

import 'package:siaga_bencana/data/services/bmkg_api_service.dart';
import 'package:siaga_bencana/features/earthquake/models/earthquake_model.dart';
import 'package:siaga_bencana/features/notification/services/notification_service.dart';
import 'package:siaga_bencana/features/weather/models/weather_model.dart';
import 'package:siaga_bencana/features/weather/services/weather_api_service.dart';
import '../models/warning_model.dart';

class EarlyWarningService {
  final BmkgApiService _bmkgService;
  final WeatherApiService _weatherService;

  EarlyWarningService(Dio dio)
      : _bmkgService = BmkgApiService(dio),
        _weatherService = WeatherApiService(dio);

  Future<List<DisasterWarning>> fetchWarnings({
    double? latitude,
    double? longitude,
  }) async {
    final warnings = <DisasterWarning>[];
    int notificationId = 1;

    try {
      final latestEq = await _bmkgService.fetchLatestEarthquake();
      final warning = _earthquakeToWarning(latestEq);
      warnings.add(warning);

      if (warning.level != WarningLevel.aman) {
        await NotificationService.showDisasterWarning(
          id: notificationId++,
          title: warning.title,
          body: warning.description,
          payload: 'warning_${warning.id}',
        );
      }
    } catch (e) {
      warnings.add(DisasterWarning(
        id: 'eq_error',
        type: WarningType.gempa,
        level: WarningLevel.aman,
        source: WarningSource.bmkg,
        title: 'Data Gempa Tidak Tersedia',
        description: 'Gagal mengambil data gempa dari BMKG: $e',
        region: '-',
        publishedAt: DateTime.now(),
        safetySteps: [
          'Periksa koneksi internet Anda.',
          'Coba lagi nanti melalui tombol perbarui.',
        ],
      ));
    }

    try {
      final recentEqs = await _bmkgService.fetchRecentEarthquakes();
      for (final eq in recentEqs.take(3)) {
        final warning = _earthquakeToWarning(eq);
        warnings.add(warning);

        if (warning.level != WarningLevel.aman) {
          await NotificationService.showDisasterWarning(
            id: notificationId++,
            title: warning.title,
            body: warning.description,
            payload: 'warning_${warning.id}',
          );
        }
      }
    } catch (_) {
      // Already handled by latest earthquake error
    }

    if (latitude != null && longitude != null) {
      try {
        final weather = await _weatherService.fetchWeather(
          latitude: latitude,
          longitude: longitude,
          locationName: 'Lokasi Anda',
        );
        final warning = _weatherToWarning(weather);
        warnings.add(warning);

        if (warning.level != WarningLevel.aman) {
          await NotificationService.showDisasterWarning(
            id: notificationId++,
            title: warning.title,
            body: warning.description,
            payload: 'warning_${warning.id}',
          );
        }
      } catch (e) {
        warnings.add(DisasterWarning(
          id: 'wx_error',
          type: WarningType.cuaca,
          level: WarningLevel.aman,
          source: WarningSource.openMeteo,
          title: 'Data Cuaca Tidak Tersedia',
          description: 'Gagal mengambil data cuaca: $e',
          region: '-',
          publishedAt: DateTime.now(),
          safetySteps: [
            'Periksa koneksi internet Anda.',
            'Coba lagi nanti melalui tombol perbarui.',
          ],
        ));
      }
    }

    warnings.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    return warnings;
  }

  DisasterWarning _earthquakeToWarning(EarthquakeModel eq) {
    return DisasterWarning.fromEarthquake({
      'magnitudo': eq.magnitudo,
      'wilayah': eq.wilayah,
      'tanggal': eq.tanggal,
      'jam': eq.jam,
      'datetime': eq.datetime,
      'kedalaman': eq.kedalaman,
      'potensi': eq.potensi,
    });
  }

  DisasterWarning _weatherToWarning(WeatherData weather) {
    final Map<String, dynamic> weatherMap = {
      'weather_code': weather.current.weatherCode,
      'wind_speed_10m': weather.current.windSpeed,
      'precipitation': weather.current.precipitation,
      'wind_gusts_10m': weather.current.windGusts,
      'location': weather.locationName,
      'time': weather.current.isDay.toString(),
    };
    return DisasterWarning.fromWeather(weatherMap);
  }
}
