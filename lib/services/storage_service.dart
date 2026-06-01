import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';

/// Persists auth tokens, user prefs, and offline API cache.
class StorageService {
  StorageService({
    FlutterSecureStorage? secureStorage,
  }) : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _secureStorage;
  static const _tokenKey = 'auth_token';
  static const _userKey = 'user_data';
  static const _offlineModeKey = 'offline_mode';
  static const _notificationsKey = 'notifications_enabled';
  static const _darkModeKey = 'dark_mode';

  Box? _cacheBox;

  Future<void> init() async {
    await Hive.initFlutter();
    _cacheBox = await Hive.openBox(AppConfig.hiveBoxCache);
  }

  // --- Secure token ---
  Future<void> saveToken(String token) =>
      _secureStorage.write(key: _tokenKey, value: token);

  Future<String?> getToken() => _secureStorage.read(key: _tokenKey);

  Future<void> deleteToken() => _secureStorage.delete(key: _tokenKey);

  // --- User in SharedPreferences ---
  Future<void> saveUserJson(String json) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, json);
  }

  Future<String?> getUserJson() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userKey);
  }

  Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }

  // --- Settings ---
  Future<bool> getOfflineMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_offlineModeKey) ?? false;
  }

  Future<void> setOfflineMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_offlineModeKey, value);
  }

  Future<bool> getNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_notificationsKey) ?? true;
  }

  Future<void> setNotificationsEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsKey, value);
  }

  Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkModeKey) ?? false;
  }

  Future<void> setDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, value);
  }

  // --- Hive cache for offline API responses ---
  Future<void> cacheResponse(String key, dynamic data) async {
    await _cacheBox?.put(key, jsonEncode(data));
  }

  dynamic getCachedResponse(String key) {
    final raw = _cacheBox?.get(key) as String?;
    if (raw == null) return null;
    return jsonDecode(raw);
  }

  Future<void> clearCache() async {
    await _cacheBox?.clear();
  }

  Future<void> clearSession() async {
    await deleteToken();
    await clearUser();
  }
}
