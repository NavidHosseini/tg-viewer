import 'package:connectivity_plus/connectivity_plus.dart';

abstract class ConnectivityProbe {
  Future<bool> get isOnline;
}

class PluginConnectivityProbe implements ConnectivityProbe {
  PluginConnectivityProbe([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<bool> get isOnline async {
    try {
      final results = await _connectivity.checkConnectivity();
      if (results.isEmpty) return true;
      return results.any((result) => result != ConnectivityResult.none);
    } catch (_) {
      return true;
    }
  }
}
