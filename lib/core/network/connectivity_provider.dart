import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final connectivityProvider = StreamProvider<dynamic>((ref) {
  return Connectivity().onConnectivityChanged;
});

bool _online(dynamic r) {
  if (r is List) {
    return r.isNotEmpty && !r.contains(ConnectivityResult.none);
  }
  return r != ConnectivityResult.none;
}

final isOnlineProvider = Provider<bool>((ref) {
  final async = ref.watch(connectivityProvider);
  return async.maybeWhen(data: _online, orElse: () => true);
});
