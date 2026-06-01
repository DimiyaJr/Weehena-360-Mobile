import 'package:flutter/foundation.dart';

import '../services/connectivity_service.dart';
import '../services/storage_service.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider({
    required StorageService storage,
    required ConnectivityService connectivity,
  })  : _storage = storage,
        _connectivity = connectivity;

  final StorageService _storage;
  final ConnectivityService _connectivity;

  bool _darkMode = false;
  bool _offlineMode = false;
  bool _notificationsEnabled = true;
  bool _isOnline = true;

  bool get darkMode => _darkMode;
  bool get offlineMode => _offlineMode;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get isOnline => _isOnline;

  Future<void> init() async {
    _darkMode = await _storage.getDarkMode();
    _offlineMode = await _storage.getOfflineMode();
    _notificationsEnabled = await _storage.getNotificationsEnabled();
    _isOnline = _connectivity.isOnline;
    _connectivity.onConnectivityChanged.listen((online) {
      _isOnline = online;
      notifyListeners();
    });
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    await _storage.setDarkMode(value);
    notifyListeners();
  }

  Future<void> setOfflineMode(bool value) async {
    _offlineMode = value;
    await _storage.setOfflineMode(value);
    notifyListeners();
  }

  Future<void> setNotifications(bool value) async {
    _notificationsEnabled = value;
    await _storage.setNotificationsEnabled(value);
    notifyListeners();
  }
}
