import 'connectivity_service.dart';

/// Global network status — initialized from [ConnectivityService].
class NetworkService {
  NetworkService._();

  static ConnectivityService? _connectivity;
  static bool _isOnline = true;

  static bool get isOnline => _isOnline;

  static Future<void> init(ConnectivityService connectivity) async {
    _connectivity = connectivity;
    await connectivity.init();
    _isOnline = connectivity.isOnline;
    connectivity.onConnectivityChanged.listen((online) {
      _isOnline = online;
    });
  }
}
