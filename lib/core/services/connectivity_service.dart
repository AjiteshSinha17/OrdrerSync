import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Service to monitor active internet connectivity.
class ConnectivityService {
  ConnectivityService({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();
  final Connectivity _connectivity;

  /// Stream emitting true when connected to the internet, false otherwise.
  Stream<bool> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged.map((result) {
      return result != ConnectivityResult.none;
    });
  }

  /// Checks if the device has an active internet connection.
  Future<bool> isConnected() async {
    final result = await _connectivity.checkConnectivity();
    return result != ConnectivityResult.none;
  }

  /// Retrieves the current raw connectivity status.
  Future<ConnectivityResult> currentStatus() async {
    return _connectivity.checkConnectivity();
  }
}
