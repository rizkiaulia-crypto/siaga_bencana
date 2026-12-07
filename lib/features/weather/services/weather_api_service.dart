import 'package:dio/dio.dart';
import '../models/weather_model.dart';

class WeatherApiService {
  final Dio _dio;

  WeatherApiService(this._dio);

  Future<WeatherData> fetchWeather({
    required double latitude,
    required double longitude,
    required String locationName,
  }) async {
    try {
      final response = await _dio.get(
        'https://api.open-meteo.com/v1/forecast',
        queryParameters: {
          'latitude': latitude,
          'longitude': longitude,
          'current': [
            'temperature_2m',
            'relative_humidity_2m',
            'apparent_temperature',
            'precipitation',
            'weather_code',
            'wind_speed_10m',
            'wind_direction_10m',
            'wind_gusts_10m',
            'is_day',
          ].join(','),
          'hourly': [
            'temperature_2m',
            'weather_code',
            'precipitation',
            'precipitation_probability',
            'wind_speed_10m',
            'wind_direction_10m',
          ].join(','),
          'daily': [
            'weather_code',
            'temperature_2m_max',
            'temperature_2m_min',
            'precipitation_probability_max',
            'precipitation_sum',
            'wind_speed_10m_max',
            'wind_direction_10m_dominant',
          ].join(','),
          'forecast_days': 7,
          'timezone': 'auto',
          'wind_speed_unit': 'kmh',
        },
        options: Options(
          sendTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 20),
          connectTimeout: const Duration(seconds: 15),
        ),
      );

      if (response.data is! Map) {
        throw Exception('Format data cuaca tidak valid.');
      }

      final data = Map<String, dynamic>.from(response.data);

      if (data['current'] == null ||
          data['hourly'] == null ||
          data['daily'] == null) {
        throw Exception('Data cuaca dari server tidak lengkap.');
      }

      return WeatherData.fromJson(
        data,
        locationName: locationName,
      );
    } on DioException catch (e) {
      throw Exception(
        e.response?.data is Map
            ? e.response?.data['reason']?.toString() ??
                'Gagal mengambil data cuaca.'
            : 'Tidak dapat terhubung ke server cuaca. Periksa koneksi internet.',
      );
    }
  }
}
