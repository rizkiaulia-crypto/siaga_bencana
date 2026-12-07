import 'package:flutter/material.dart';

class EmergencyBagScreen extends StatefulWidget {
  const EmergencyBagScreen({super.key});

  @override
  State<EmergencyBagScreen> createState() => _EmergencyBagScreenState();
}

class _EmergencyBagScreenState extends State<EmergencyBagScreen> {
  final Map<String, bool> _items = {
    'Kotak P3K & Obat-obatan Pribadi': false,
    'Senter & Baterai Cadangan': false,
    'Air Minum (Minimal untuk 3 Hari)': false,
    'Makanan Tahan Lama / Biskuit Energi': false,
    'Peluit Darurat (Untuk Meminta Pertolongan)': false,
    'Dokumen Penting (KTP, KK, Ijazah dalam Plastik Kedap Air)': false,
    'Powerbank & Kabel Charger': false,
    'Uang Tunai Secukupnya': false,
    'Masker & Hand Sanitizer': false,
    'Pakaian Ganti & Selimut Darurat': false,
  };

  @override
  Widget build(BuildContext context) {
    final checkedCount = _items.values.where((v) => v).length;
    final progress = checkedCount / _items.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Checklist Tas Siaga Bencana')),
      body: Column(
        children: [
          // Progress Card
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E2C),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Kesiapan Tas Darurat Anda',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(
                      '${(progress * 100).toInt()}%',
                      style: const TextStyle(
                          color: Color(0xFF2EAD67),
                          fontWeight: FontWeight.bold,
                          fontSize: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    backgroundColor: Colors.white12,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Color(0xFF2EAD67)),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$checkedCount dari ${_items.length} perlengkapan penting sudah siap.',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),

          // List Checklist
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: _items.keys.map((key) {
                return Card(
                  color: const Color(0xFF1E1E2C),
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: CheckboxListTile(
                    activeColor: const Color(0xFF2EAD67),
                    title: Text(
                      key,
                      style: TextStyle(
                        fontSize: 14,
                        decoration:
                            _items[key]! ? TextDecoration.lineThrough : null,
                        color: _items[key]! ? Colors.grey : Colors.white,
                      ),
                    ),
                    value: _items[key],
                    onChanged: (val) =>
                        setState(() => _items[key] = val ?? false),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
