import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import 'package:siaga_bencana/features/earthquake/providers/earthquake_provider.dart';
import 'package:siaga_bencana/features/early_warning/models/warning_model.dart';
import 'package:siaga_bencana/features/early_warning/services/early_warning_service.dart';

final earlyWarningServiceProvider = Provider<EarlyWarningService>((ref) {
  final dio = ref.watch(dioClientProvider).dio;
  return EarlyWarningService(dio);
});

Future<Position> _getUserPosition() async {
  final serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    throw Exception('GPS belum aktif.');
  }

  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.denied) {
    throw Exception('Izin lokasi ditolak.');
  }
  if (permission == LocationPermission.deniedForever) {
    throw Exception('Izin lokasi ditolak permanen.');
  }

  return Geolocator.getCurrentPosition(
    desiredAccuracy: LocationAccuracy.high,
    timeLimit: const Duration(seconds: 20),
  );
}

final earlyWarningProvider =
    FutureProvider.autoDispose<List<DisasterWarning>>((ref) async {
  final service = ref.watch(earlyWarningServiceProvider);

  double? latitude;
  double? longitude;

  try {
    final position = await _getUserPosition();
    latitude = position.latitude;
    longitude = position.longitude;
  } catch (_) {
    // Location unavailable — fetch warnings without weather data.
  }

  return service.fetchWarnings(
    latitude: latitude,
    longitude: longitude,
  );
});
