import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:siaga_bencana/core/network/dio_client.dart';
import 'package:siaga_bencana/features/earthquake/models/earthquake_model.dart';
import 'package:siaga_bencana/data/services/bmkg_api_service.dart';

// Provider DioClient
final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient();
});

// Provider BMKG API Service
final bmkgApiServiceProvider = Provider<BmkgApiService>((ref) {
  final dio = ref.watch(dioClientProvider).dio;

  return BmkgApiService(dio);
});

// Provider gempa terbaru
final latestEarthquakeProvider =
    FutureProvider.autoDispose<EarthquakeModel>((ref) async {
  final service = ref.watch(bmkgApiServiceProvider);

  return await service.fetchLatestEarthquake();
});

// Provider daftar gempa terbaru
final recentEarthquakesProvider =
    FutureProvider.autoDispose<List<EarthquakeModel>>((ref) async {
  final service = ref.watch(bmkgApiServiceProvider);

  return await service.fetchRecentEarthquakes();
});
