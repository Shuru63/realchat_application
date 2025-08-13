// lib/core/network/network_info.dart

import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';

abstract class NetworkInfo {
  Future<bool> get isConnected;
  Stream<bool> get connectionStream;
  Future<NetworkConnectionType> get connectionType;
}

enum NetworkConnectionType {
  wifi,
  mobile,
  none,
  other,
}

class NetworkInfoImpl implements NetworkInfo {
  final Connectivity _connectivity;

  NetworkInfoImpl(this._connectivity);

  @override
  Future<bool> get isConnected async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return _isConnected(connectivityResult);
  }

  @override
  Stream<bool> get connectionStream {
    return _connectivity.onConnectivityChanged
        .map((connectivityResult) => _isConnected(connectivityResult));
  }

  @override
  Future<NetworkConnectionType> get connectionType async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return _mapConnectionType(connectivityResult);
  }

  bool _isConnected(ConnectivityResult result) {
    switch (result) {
      case ConnectivityResult.wifi:
      case ConnectivityResult.mobile:
      case ConnectivityResult.ethernet:
        return true;
      case ConnectivityResult.none:
        return false;
      case ConnectivityResult.bluetooth:
      case ConnectivityResult.vpn:
      case ConnectivityResult.other:
        return true; // These might have internet access
    }
  }

  NetworkConnectionType _mapConnectionType(ConnectivityResult result) {
    switch (result) {
      case ConnectivityResult.wifi:
        return NetworkConnectionType.wifi;
      case ConnectivityResult.mobile:
        return NetworkConnectionType.mobile;
      case ConnectivityResult.none:
        return NetworkConnectionType.none;
      default:
        return NetworkConnectionType.other;
    }
  }

  // Additional utility method for checking actual internet access
  static Future<bool> hasInternetAccess() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 5));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      return false;
    } on TimeoutException catch (_) {
      return false;
    }
  }
}

// Network connectivity mixin for easy integration
mixin NetworkAware {
  final NetworkInfo _networkInfo = NetworkInfoImpl(Connectivity());
  
  Future<bool> get isConnected => _networkInfo.isConnected;
  Stream<bool> get connectionStream => _networkInfo.connectionStream;
  
  Future<T?> executeWithNetworkCheck<T>(
    Future<T> Function() operation, {
    T? fallback,
    String? errorMessage,
  }) async {
    if (await isConnected) {
      try {
        return await operation();
      } catch (e) {
        throw Exception(errorMessage ?? 'Network operation failed: $e');
      }
    } else {
      if (fallback != null) {
        return fallback;
      }
      throw Exception('No internet connection available');
    }
  }
}

// Network monitoring service
class NetworkMonitorService {
  static final NetworkMonitorService _instance = NetworkMonitorService._internal();
  factory NetworkMonitorService() => _instance;
  NetworkMonitorService._internal();

  final NetworkInfo _networkInfo = NetworkInfoImpl(Connectivity());
  final StreamController<bool> _networkStatusController = StreamController<bool>.broadcast();

  bool _isConnected = true;
  Timer? _connectionTimer;

  Stream<bool> get networkStatusStream => _networkStatusController.stream;
  bool get isConnected => _isConnected;

  void startMonitoring() {
    // Initial check
    _checkConnection();

    // Listen to connectivity changes
    _networkInfo.connectionStream.listen(
      (connected) {
        if (_isConnected != connected) {
          _isConnected = connected;
          _networkStatusController.add(connected);
        }
      },
      onError: (error) {
        _networkStatusController.addError(error);
      },
    );

    // Periodic internet access check (every 30 seconds when connected)
    _connectionTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _checkInternetAccess(),
    );
  }

  Future<void> _checkConnection() async {
    final connected = await _networkInfo.isConnected;
    if (_isConnected != connected) {
      _isConnected = connected;
      _networkStatusController.add(connected);
    }
  }

  Future<void> _checkInternetAccess() async {
    if (_isConnected) {
      final hasInternet = await NetworkInfoImpl.hasInternetAccess();
      if (!hasInternet && _isConnected) {
        _isConnected = false;
        _networkStatusController.add(false);
      }
    }
  }

  void stopMonitoring() {
    _connectionTimer?.cancel();
    _connectionTimer = null;
  }

  void dispose() {
    stopMonitoring();
    _networkStatusController.close();
  }
}