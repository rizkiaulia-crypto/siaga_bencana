import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'package:siaga_bencana/app/theme/app_colors.dart';
import 'package:siaga_bencana/features/earthquake/models/earthquake_model.dart';
import 'package:siaga_bencana/features/earthquake/providers/earthquake_provider.dart';

class DisasterMapScreen extends ConsumerStatefulWidget {
  const DisasterMapScreen({super.key});

  @override
  ConsumerState<DisasterMapScreen> createState() => _DisasterMapScreenState();
}

class _DisasterMapScreenState extends ConsumerState<DisasterMapScreen> {
  final MapController _mapController = MapController();

  EarthquakeModel? _selectedEarthquake;

  // Pusat wilayah Indonesia
  static const LatLng _defaultCenter = LatLng(-2.5489, 118.0149);

  // Lokasi pengguna (GPS)
  LatLng? _userLocation;
  bool _isLocating = false;

  // Menentukan warna marker berdasarkan magnitudo
  Color _getMarkerColor(String magString) {
    final mag = double.tryParse(magString) ?? 0.0;

    if (mag >= 6.0) {
      return const Color(0xFFE53935);
    } else if (mag >= 4.5) {
      return const Color(0xFFFB8C00);
    } else {
      return const Color(0xFF2EAD67);
    }
  }

  // Mendapatkan lokasi pengguna melalui GPS
  Future<void> _getUserLocation() async {
    setState(() => _isLocating = true);

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _isLocating = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() => _isLocating = false);
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );

      setState(() {
        _userLocation = LatLng(position.latitude, position.longitude);
        _isLocating = false;
      });

      // Pindahkan peta ke lokasi pengguna
      _mapController.move(_userLocation!, 10.0);
    } catch (e) {
      setState(() => _isLocating = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _getUserLocation();
  }

  // Parsing koordinat dari data BMKG
  // Contoh: 5.23 LS, 95.32 BT
  LatLng _parseCoordinates(String koordinatStr) {
    try {
      if (koordinatStr.isEmpty) {
        return _defaultCenter;
      }

      final parts = koordinatStr.split(',');

      if (parts.length < 2) {
        return _defaultCenter;
      }

      // Mengambil angka dari koordinat
      final latMatch = RegExp(r'-?\d+\.?\d*').firstMatch(parts[0]);
      final lonMatch = RegExp(r'-?\d+\.?\d*').firstMatch(parts[1]);

      if (latMatch == null || lonMatch == null) {
        return _defaultCenter;
      }

      double lat = double.parse(latMatch.group(0)!);
      double lon = double.parse(lonMatch.group(0)!);

      // Menentukan arah lintang
      if (parts[0].contains('LS')) {
        lat = -lat.abs();
      } else if (parts[0].contains('LU')) {
        lat = lat.abs();
      }

      // Menentukan arah bujur
      if (parts[1].contains('BB')) {
        lon = -lon.abs();
      } else if (parts[1].contains('BT')) {
        lon = lon.abs();
      }

      // Validasi koordinat
      if (lat < -90 || lat > 90 || lon < -180 || lon > 180) {
        return _defaultCenter;
      }

      return LatLng(lat, lon);
    } catch (e) {
      debugPrint('Error parsing koordinat: $e');
      return _defaultCenter;
    }
  }

  // Membuat marker gempa
  List<Marker> _buildMarkers(List<EarthquakeModel> earthquakes) {
    return earthquakes.map<Marker>((earthquake) {
      final latLng = _parseCoordinates(earthquake.koordinat);
      final color = _getMarkerColor(earthquake.magnitudo);

      return Marker(
        point: latLng,
        width: 48,
        height: 48,
        child: GestureDetector(
          onTap: () {
            setState(() {
              _selectedEarthquake = earthquake;
            });

            _mapController.move(latLng, 6.5);
          },
          child: Container(
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.9),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white,
                width: 2,
              ),
              boxShadow: const [
                BoxShadow(
                  blurRadius: 5,
                  color: Colors.black38,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Text(
                earthquake.magnitudo,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ),
          ),
        ),
      );
    }).toList();
  }

  // Widget informasi gempa
  Widget _buildEarthquakeInfo() {
    final earthquake = _selectedEarthquake!;

    return Positioned(
      bottom: 20,
      left: 16,
      right: 16,
      child: Card(
        elevation: 10,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        color: const Color(0xFF1E1E2C),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header informasi
              Row(
                children: [
                  Expanded(
                    child: Chip(
                      avatar: const Icon(
                        Icons.waves,
                        color: Colors.white,
                        size: 18,
                      ),
                      label: Text(
                        '${earthquake.magnitudo} SR',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      backgroundColor: _getMarkerColor(earthquake.magnitudo),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white70,
                    ),
                    onPressed: () {
                      setState(() {
                        _selectedEarthquake = null;
                      });
                    },
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Wilayah
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_on,
                    color: Colors.redAccent,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      earthquake.wilayah,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Waktu gempa
              _buildInfoRow(
                Icons.access_time,
                'Waktu',
                '${earthquake.tanggal}, ${earthquake.jam}',
              ),

              const SizedBox(height: 8),

              // Kedalaman
              _buildInfoRow(
                Icons.arrow_downward,
                'Kedalaman',
                earthquake.kedalaman,
              ),

              const SizedBox(height: 8),

              // Koordinat
              _buildInfoRow(
                Icons.my_location,
                'Koordinat',
                earthquake.koordinat,
              ),

              const SizedBox(height: 8),

              // Potensi
              _buildInfoRow(
                Icons.warning_amber_rounded,
                'Potensi',
                earthquake.potensi,
              ),

              const SizedBox(height: 8),

              // Dirasakan
              _buildInfoRow(
                Icons.people_alt_outlined,
                'Dirasakan',
                earthquake.dirasakan,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget baris informasi
  Widget _buildInfoRow(
    IconData icon,
    String title,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: Colors.white70,
          size: 18,
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 85,
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ),
        const Text(
          ': ',
          style: TextStyle(color: Colors.white70),
        ),
        Expanded(
          child: Text(
            value.isEmpty ? '-' : value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final earthquakesAsync = ref.watch(recentEarthquakesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Peta Sebaran Gempa BMKG'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Muat ulang data',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _selectedEarthquake = null;
              });

              ref.invalidate(recentEarthquakesProvider);
            },
          ),
        ],
      ),
      body: earthquakesAsync.when(
        data: (List<EarthquakeModel> earthquakes) {
          final markers = _buildMarkers(earthquakes);

          // Tambahkan marker lokasi pengguna jika tersedia
          final allMarkers = <Marker>[
            ...markers,
            if (_userLocation != null)
              Marker(
                point: _userLocation!,
                width: 40,
                height: 40,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
                      width: 3,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        blurRadius: 6,
                        color: Colors.black38,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.my_location,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
          ];

          return Stack(
            children: [
              // Peta OpenStreetMap
              FlutterMap(
                mapController: _mapController,
                options: const MapOptions(
                  initialCenter: _defaultCenter,
                  initialZoom: 5.0,
                  minZoom: 3.0,
                  maxZoom: 18.0,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.siaga.bencana',
                  ),
                  MarkerLayer(
                    markers: allMarkers,
                  ),
                ],
              ),

              // Tombol kembali ke lokasi pengguna
              if (_userLocation != null)
                Positioned(
                  bottom: 90,
                  right: 12,
                  child: FloatingActionButton(
                    mini: true,
                    onPressed: _userLocation != null
                        ? () => _mapController.move(_userLocation!, 10.0)
                        : null,
                    backgroundColor: AppColors.primaryBlue,
                    child: const Icon(Icons.my_location, color: Colors.white),
                  ),
                ),

              // Indikator lokasi sedang dimuat
              if (_isLocating && _userLocation == null)
                Positioned(
                  bottom: 90,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    ),
                  ),
                ),

              // Legenda magnitudo
              Positioned(
                top: 12,
                left: 12,
                child: Card(
                  elevation: 4,
                  color: Colors.white.withValues(alpha: 0.95),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Keterangan Magnitudo',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildLegend(
                          const Color(0xFF2EAD67),
                          '< 4.5 SR',
                        ),
                        _buildLegend(
                          const Color(0xFFFB8C00),
                          '4.5 - 5.9 SR',
                        ),
                        _buildLegend(
                          const Color(0xFFE53935),
                          '≥ 6.0 SR',
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Jumlah gempa
              Positioned(
                top: 12,
                right: 12,
                child: Card(
                  elevation: 4,
                  color: Colors.white.withValues(alpha: 0.95),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.public,
                          color: Color(0xFF1565C0),
                        ),
                        Text(
                          '${earthquakes.length}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const Text(
                          'Data Gempa',
                          style: TextStyle(fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Informasi gempa yang dipilih
              if (_selectedEarthquake != null) _buildEarthquakeInfo(),

              // Jika data kosong
              if (earthquakes.isEmpty)
                const Center(
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Belum ada data gempa tersedia.',
                      ),
                    ),
                  ),
                ),
            ],
          );
        },

        // Loading
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),

        // Error
        error: (err, stack) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_off,
                    size: 55,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Gagal Memuat Data Gempa',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    err.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      ref.invalidate(recentEarthquakesProvider);
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // Widget legenda
  Widget _buildLegend(Color color, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 11),
          ),
        ],
      ),
    );
  }
}
