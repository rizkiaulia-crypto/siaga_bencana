import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:siaga_bencana/features/earthquake/providers/earthquake_provider.dart';
import 'package:siaga_bencana/features/earthquake/screens/earthquake_detail_sheet.dart';
import 'package:siaga_bencana/features/earthquake/models/earthquake_model.dart';

class EarthquakeScreen extends ConsumerStatefulWidget {
  const EarthquakeScreen({super.key});

  @override
  ConsumerState<EarthquakeScreen> createState() => _EarthquakeScreenState();
}

class _EarthquakeScreenState extends ConsumerState<EarthquakeScreen> {
  String _searchQuery = '';
  bool _onlyStrongEq = false; // Filter magnitudo >= 5.0

  Color _getMagnitudeColor(String magString) {
    final mag = double.tryParse(magString) ?? 0.0;
    if (mag >= 6.0) return const Color(0xFFE53935);
    if (mag >= 5.0) return const Color(0xFFFB8C00);
    return const Color(0xFF2EAD67);
  }

  @override
  Widget build(BuildContext context) {
    final recentEqAsync = ref.watch(recentEarthquakesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitoring Gempa Terkini'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Search & Filter Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Column(
              children: [
                TextField(
                  onChanged: (val) =>
                      setState(() => _searchQuery = val.toLowerCase()),
                  decoration: InputDecoration(
                    hintText: 'Cari wilayah (misal: Aceh, Maluku, Jawa)...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: const Color(0xFF1E1E2C),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    FilterChip(
                      label: const Text('Hanya Gempa Kuat (≥ 5.0 SR)'),
                      selected: _onlyStrongEq,
                      selectedColor: Colors.orange.withValues(alpha: 0.3),
                      checkmarkColor: Colors.orangeAccent,
                      onSelected: (val) => setState(() => _onlyStrongEq = val),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // List Data Gempa
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => ref.invalidate(recentEarthquakesProvider),
              child: recentEqAsync.when(
                data: (dynamic earthquakesData) {
                  // Memastikan data diperlakukan sebagai List<EarthquakeModel> secara aman
                  final List<EarthquakeModel> earthquakes =
                      earthquakesData is List
                          ? earthquakesData
                              .map((e) => e as EarthquakeModel)
                              .toList()
                          : [];

                  final filteredList = earthquakes.where((eq) {
                    final matchWilayah =
                        eq.wilayah.toLowerCase().contains(_searchQuery);
                    final mag = double.tryParse(eq.magnitudo) ?? 0.0;
                    final matchMag = !_onlyStrongEq || mag >= 5.0;
                    return matchWilayah && matchMag;
                  }).toList();

                  if (filteredList.isEmpty) {
                    return const Center(
                        child:
                            Text('Tidak ada data gempa yang sesuai filter.'));
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final eq = filteredList[index];
                      final badgeColor = _getMagnitudeColor(eq.magnitudo);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        color: const Color(0xFF1E1E2C),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => showEarthquakeDetail(context, eq),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Container(
                                  width: 54,
                                  height: 54,
                                  decoration: BoxDecoration(
                                    color: badgeColor.withValues(alpha: 0.15),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: badgeColor, width: 1.5),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        eq.magnitudo,
                                        style: TextStyle(
                                            color: badgeColor,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15),
                                      ),
                                      Text('SR',
                                          style: TextStyle(
                                              color: badgeColor,
                                              fontSize: 9,
                                              fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(eq.wilayah,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14)),
                                      const SizedBox(height: 6),
                                      Text('${eq.tanggal}, ${eq.jam}',
                                          style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey)),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Kedalaman: ${eq.kedalaman} • ${eq.potensi}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.white70),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right,
                                    color: Colors.grey),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) =>
                    Center(child: Text('Gagal memuat data: $err')),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
