import 'dart:convert';

import '../config/app_config.dart';
import '../models/user_model.dart';
import 'api_service.dart';
import 'mock_data_service.dart';
import 'storage_service.dart';

class AuthService {
  AuthService({
    required ApiService api,
    required StorageService storage,
  })  : _api = api,
        _storage = storage;

  final ApiService _api;
  final StorageService _storage;

  Future<UserModel> login(String username, String password) async {
    if (AppConfig.useMockData) {
      MockDataService.instance.init();
      final data = await MockDataService.instance.login(username, password);
      await _storage.saveToken(data['token'] as String);
      final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      await _storage.saveUserJson(jsonEncode(user.toJson()));
      return user;
    }

    final data = await _api.post('/api/auth/login', body: {
      'username': username,
      'password': password,
    }) as Map<String, dynamic>;

    await _storage.saveToken(data['token'] as String);
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    await _storage.saveUserJson(jsonEncode(user.toJson()));
    return user;
  }

  Future<void> logout() async {
    if (!AppConfig.useMockData) {
      try {
        await _api.post('/api/auth/logout');
      } catch (_) {}
    }
    await _storage.clearSession();
  }

  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    if (AppConfig.useMockData) {
      await MockDataService.instance.simulateDelay();
      if (currentPassword.length < 4) {
        throw Exception('Current password is incorrect');
      }
      return;
    }

    await _api.post('/api/auth/change-password', body: {
      'current_password': currentPassword,
      'new_password': newPassword,
    });
  }

  Future<void> forgotPassword(String email) async {
    if (AppConfig.useMockData) {
      await MockDataService.instance.simulateDelay();
      return;
    }

    await _api.post('/api/auth/forgot-password', body: {'email': email});
  }

  Future<UserModel?> getStoredUser() async {
    final json = await _storage.getUserJson();
    if (json == null) return null;
    return UserModel.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  Future<bool> hasValidSession() async {
    final token = await _storage.getToken();
    return token != null && token.isNotEmpty;
  }
}
