import 'package:flutter/material.dart';

import '../models/disaster_history_model.dart';
import '../services/disaster_history_service.dart';

class DisasterHistoryScreen extends StatefulWidget {
  const DisasterHistoryScreen({super.key});

  @override
  State<DisasterHistoryScreen> createState() => _DisasterHistoryScreenState();
}

class _DisasterHistoryScreenState extends State<DisasterHistoryScreen> {
  List<DisasterHistoryItem> _items = [];
  String _query = '';
  String? _typeFilter;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await DisasterHistoryService.load();
    setState(() => _items = items);
  }

  List<DisasterHistoryItem> get _filtered {
    return _items.where((e) {
      if (_typeFilter != null && e.type != _typeFilter) return false;
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        if (!e.title.toLowerCase().contains(q) &&
            !e.location.toLowerCase().contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Bencana')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Cari nama atau wilayah',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: _filtered.isEmpty
                ? const Center(child: Text('Belum ada riwayat tersimpan.'))
                : ListView.builder(
                    itemCount: _filtered.length,
                    itemBuilder: (context, i) {
                      final e = _filtered[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          title: Text(e.title),
                          subtitle: Text(
                            '${e.location} • ${e.occurredAt}',
                          ),
                          trailing: e.magnitude != null
                              ? Text('M${e.magnitude}')
                              : null,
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
