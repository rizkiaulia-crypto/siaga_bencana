import 'package:dio/dio.dart';

import 'package:siaga_bencana/core/constants/api_endpoints.dart';
import 'package:siaga_bencana/features/earthquake/models/earthquake_model.dart';

class BmkgApiService {
  final Dio _dio;

  BmkgApiService(this._dio);

  // Mengambil data gempa terbaru
  Future<EarthquakeModel> fetchLatestEarthquake() async {
    try {
      final response = await _dio.get(
        ApiEndpoints.latestEarthquake,
      );

      final rawData = response.data['Infogempa']['gempa'];

      final Map<String, dynamic> data =
          Map<String, dynamic>.from(rawData as Map);

      return EarthquakeModel.fromJson(data);
    } catch (e) {
      throw Exception(
        'Gagal mengambil data gempa terbaru: $e',
      );
    }
  }

  // Mengambil daftar gempa terbaru
  Future<List<EarthquakeModel>> fetchRecentEarthquakes() async {
    try {
      final response = await _dio.get(
        ApiEndpoints.recentEarthquakes,
      );

      final List<dynamic> listData =
          response.data['Infogempa']['gempa'] as List<dynamic>;

      return listData.map<EarthquakeModel>((item) {
        final Map<String, dynamic> jsonMap =
            Map<String, dynamic>.from(item as Map);

        return EarthquakeModel.fromJson(jsonMap);
      }).toList();
    } catch (e) {
      throw Exception(
        'Gagal mengambil daftar gempa terkini: $e',
      );
    }
  }
}
