import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';

class HospitalScreen extends StatefulWidget {
  const HospitalScreen({super.key});

  @override
  State<HospitalScreen> createState() => _HospitalScreenState();
}

class _HospitalScreenState extends State<HospitalScreen> {
  Position? _userPosition;
  bool _isLoadingLocation = false;
  String _searchQuery = '';

  // Data rumah sakit contoh (idealnya dari API Kemkes / Google Places)
  final List<HospitalData> _hospitals = [
    HospitalData(
      name: 'RSUP Dr. Sardjito',
      address: 'Jl. Kesehatan No.1, Yogyakarta',
      phone: '0274-584911',
      type: 'RSUP Rujukan Nasional',
      hasEmergency: true,
      latitude: -7.7655,
      longitude: 110.3845,
    ),
    HospitalData(
      name: 'RSUP Dr. Cipto Mangunkusumo (RSCM)',
      address: 'Jl. Diponegoro No.71, Jakarta Pusat',
      phone: '021-3141808',
      type: 'RSUP Rujukan Nasional',
      hasEmergency: true,
      latitude: -6.1915,
      longitude: 106.8460,
    ),
    HospitalData(
      name: 'RSUP Dr. Hasan Sadikin',
      address: 'Jl. Pasteur No.38, Bandung',
      phone: '022-2034788',
      type: 'RSUP Rujukan Nasional',
      hasEmergency: true,
      latitude: -6.9012,
      longitude: 107.6100,
    ),
    HospitalData(
      name: 'RSUP Dr. Soetomo',
      address: 'Jl. Prof. Dr. Moestopo No.6-8, Surabaya',
      phone: '031-5502444',
      type: 'RSUP Rujukan Nasional',
      hasEmergency: true,
      latitude: -7.2678,
      longitude: 112.7378,
    ),
    HospitalData(
      name: 'RSUP H. Adam Malik',
      address: 'Jl. Bunga Lau No.17, Medan',
      phone: '061-8362828',
      type: 'RSUP Rujukan Nasional',
      hasEmergency: true,
      latitude: 3.5789,
      longitude: 98.6745,
    ),
    HospitalData(
      name: 'RSUD Dr. Wahidin Sudirohusodo',
      address: 'Jl. Perintis Kemerdekaan Km.13, Makassar',
      phone: '0411-584333',
      type: 'RSUD Tipe A',
      hasEmergency: true,
      latitude: -5.0987,
      longitude: 119.4567,
    ),
    HospitalData(
      name: 'RSUD Prof. Dr. Margono Soekarjo',
      address: 'Jl. Jend. Sudirman No.1, Purwokerto',
      phone: '0281-632626',
      type: 'RSUD Tipe A',
      hasEmergency: true,
      latitude: -7.4212,
      longitude: 109.2345,
    ),
    HospitalData(
      name: 'RSUD Dr. Moewardi',
      address: 'Jl. Kolonel Sutarto No.132, Surakarta',
      phone: '0271-712211',
      type: 'RSUD Tipe A',
      hasEmergency: true,
      latitude: -7.5644,
      longitude: 110.8234,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _getUserLocation();
  }

  Future<void> _getUserLocation() async {
    setState(() => _isLoadingLocation = true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _isLoadingLocation = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() => _isLoadingLocation = false);
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );

      setState(() {
        _userPosition = position;
        _isLoadingLocation = false;
      });
    } catch (e) {
      setState(() => _isLoadingLocation = false);
    }
  }

  double _calculateDistance(HospitalData hospital) {
    if (_userPosition == null) return double.infinity;
    return Geolocator.distanceBetween(
      _userPosition!.latitude,
      _userPosition!.longitude,
      hospital.latitude,
      hospital.longitude,
    );
  }

  Future<void> _callHospital(String phone) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  Future<void> _openMaps(HospitalData hospital) async {
    final url =
        'https://www.google.com/maps/search/?api=1&query=${hospital.latitude},${hospital.longitude}';
    final Uri launchUri = Uri.parse(url);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Sort by distance if location available
    final sortedHospitals = List<HospitalData>.from(_hospitals);
    if (_userPosition != null) {
      sortedHospitals.sort(
          (a, b) => _calculateDistance(a).compareTo(_calculateDistance(b)));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Direktori Rumah Sakit & Posko Medis'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _getUserLocation,
            icon: _isLoadingLocation
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.my_location),
            tooltip: 'Deteksi lokasi & urutkan jarak',
          ),
        ],
      ),
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.red.shade50,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.local_hospital, color: Colors.red),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Data RS Rujukan Nasional & RSUD Tipe A dengan UGD 24 Jam',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  'Urutkan berdasarkan jarak dari lokasi Anda. Untuk darurat, hubungi 118 (Ambulans).',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          // Search
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Cari nama rumah sakit...',
                prefixIcon: const Icon(Icons.search),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
              onChanged: (val) =>
                  setState(() => _searchQuery = val.toLowerCase()),
            ),
          ),
          // List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: sortedHospitals.length,
              itemBuilder: (context, index) {
                final h = sortedHospitals[index];
                if (!h.name.toLowerCase().contains(_searchQuery)) {
                  return const SizedBox.shrink();
                }
                final distance =
                    _userPosition != null ? _calculateDistance(h) : null;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: Colors.red.withAlpha(51),
                            child: const Icon(Icons.local_hospital,
                                color: Colors.red, size: 28),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  h.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16),
                                ),
                                const SizedBox(height: 4),
                                Text(h.type,
                                    style: TextStyle(
                                        fontSize: 12, color: Colors.grey[600])),
                                const SizedBox(height: 4),
                                Text(h.address,
                                    style: const TextStyle(
                                        fontSize: 12, color: Colors.grey)),
                                if (distance != null &&
                                    distance != double.infinity) ...[
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(Icons.directions_walk,
                                          size: 14, color: Colors.blue),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${(distance / 1000).toStringAsFixed(1)} km dari Anda',
                                        style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.blue),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Column(
                            children: [
                              if (h.hasEmergency)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withAlpha(51),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'UGD 24 Jam',
                                    style: TextStyle(
                                        color: Colors.red,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10),
                                  ),
                                ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.phone,
                                        color: Colors.green),
                                    onPressed: () => _callHospital(h.phone),
                                    tooltip: 'Hubungi ${h.phone}',
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.map,
                                        color: Colors.blue),
                                    onPressed: () => _openMaps(h),
                                    tooltip: 'Buka di Maps',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class HospitalData {
  final String name;
  final String address;
  final String phone;
  final String type;
  final bool hasEmergency;
  final double latitude;
  final double longitude;

  HospitalData({
    required this.name,
    required this.address,
    required this.phone,
    required this.type,
    required this.hasEmergency,
    required this.latitude,
    required this.longitude,
  });
}
