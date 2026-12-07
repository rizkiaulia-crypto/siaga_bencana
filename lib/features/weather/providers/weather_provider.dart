import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import '../models/weather_model.dart';
import '../services/weather_api_service.dart';

final weatherDioProvider = Provider<Dio>((ref) {
  return Dio();
});

final weatherApiServiceProvider = Provider<WeatherApiService>((ref) {
  final dio = ref.watch(weatherDioProvider);
  return WeatherApiService(dio);
});

Future<Position> _getUserPosition() async {
  final serviceEnabled = await Geolocator.isLocationServiceEnabled();

  if (!serviceEnabled) {
    throw Exception(
      'GPS belum aktif. Aktifkan lokasi perangkat terlebih dahulu.',
    );
  }

  LocationPermission permission = await Geolocator.checkPermission();

  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }

  if (permission == LocationPermission.denied) {
    throw Exception('Izin lokasi ditolak.');
  }

  if (permission == LocationPermission.deniedForever) {
    throw Exception(
      'Izin lokasi ditolak permanen. Aktifkan melalui pengaturan aplikasi.',
    );
  }

  return Geolocator.getCurrentPosition(
    desiredAccuracy: LocationAccuracy.high,
    timeLimit: const Duration(seconds: 20),
  );
}

Future<String> _getLocationName(
  double latitude,
  double longitude,
) async {
  try {
    final placemarks = await placemarkFromCoordinates(
      latitude,
      longitude,
    );

    if (placemarks.isNotEmpty) {
      final place = placemarks.first;

      return place.subAdministrativeArea ??
          place.locality ??
          place.administrativeArea ??
          'Lokasi GPS';
    }
  } catch (_) {
    // Jika reverse geocoding gagal, gunakan koordinat GPS.
  }

  return 'Lokasi GPS terdeteksi';
}

final weatherProvider = FutureProvider.autoDispose<WeatherData>((ref) async {
  final position = await _getUserPosition();

  final locationName = await _getLocationName(
    position.latitude,
    position.longitude,
  );

  final service = ref.watch(weatherApiServiceProvider);

  return service.fetchWeather(
    latitude: position.latitude,
    longitude: position.longitude,
    locationName: locationName,
  );
});
