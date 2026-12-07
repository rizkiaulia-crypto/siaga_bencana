import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/connectivity_provider.dart';
import '../../../data/services/offline_cache_service.dart';

class OfflineScreen extends ConsumerWidget {
  const OfflineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnline = ref.watch(isOnlineProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Mode Offline')),
      body: FutureBuilder<int>(
        future: OfflineCacheService.count(),
        builder: (context, snap) {
          final count = snap.data ?? 0;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: Icon(
                    isOnline ? Icons.wifi : Icons.wifi_off,
                    color: isOnline ? Colors.green : Colors.red,
                  ),
                  title: Text(isOnline ? 'Online' : 'Offline'),
                  subtitle: const Text('Status koneksi internet'),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.storage),
                  title: Text('$count data tersimpan'),
                  subtitle: const Text('Jumlah cache lokal'),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Data yang tersimpan adalah cache, bukan informasi terbaru. '
                'Sinkronkan saat internet tersedia.',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          );
        },
      ),
    );
  }
}
