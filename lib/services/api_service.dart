import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import 'api_exception.dart';
import 'connectivity_service.dart';
import 'storage_service.dart';

/// HTTP client with auth headers, retry logic, and offline cache fallback.
class ApiService {
  ApiService({
    required StorageService storage,
    required ConnectivityService connectivity,
    http.Client? client,
  })  : _storage = storage,
        _connectivity = connectivity,
        _client = client ?? http.Client();

  final StorageService _storage;
  final ConnectivityService _connectivity;
  final http.Client _client;

  Future<Map<String, String>> _headers() async {
    final token = await _storage.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Uri _uri(String path, [Map<String, String>? query]) {
    final base = AppConfig.apiBaseUrl.endsWith('/')
        ? AppConfig.apiBaseUrl.substring(0, AppConfig.apiBaseUrl.length - 1)
        : AppConfig.apiBaseUrl;
    final normalized = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$base$normalized').replace(queryParameters: query);
  }

  Future<dynamic> get(
    String path, {
    Map<String, String>? query,
    String? cacheKey,
  }) async {
    return _request('GET', path, query: query, cacheKey: cacheKey);
  }

  Future<dynamic> post(String path, {Map<String, dynamic>? body}) async {
    return _request('POST', path, body: body);
  }

  Future<dynamic> put(String path, {Map<String, dynamic>? body}) async {
    return _request('PUT', path, body: body);
  }

  Future<dynamic> delete(String path) async {
    return _request('DELETE', path);
  }

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
    String? cacheKey,
  }) async {
    if (!_connectivity.isOnline) {
      if (cacheKey != null) {
        final cached = _storage.getCachedResponse(cacheKey);
        if (cached != null) return cached;
      }
      throw ApiException(
        'No internet connection. Enable offline mode or try again later.',
      );
    }

    ApiException? lastError;
    for (var attempt = 0; attempt < AppConfig.maxRetryAttempts; attempt++) {
      try {
        final headers = await _headers();
        final uri = _uri(path, query);
        http.Response response;

        switch (method) {
          case 'GET':
            response = await _client
                .get(uri, headers: headers)
                .timeout(const Duration(seconds: AppConfig.apiTimeoutSeconds));
            break;
          case 'POST':
            response = await _client
                .post(uri, headers: headers, body: jsonEncode(body))
                .timeout(const Duration(seconds: AppConfig.apiTimeoutSeconds));
            break;
          case 'PUT':
            response = await _client
                .put(uri, headers: headers, body: jsonEncode(body))
                .timeout(const Duration(seconds: AppConfig.apiTimeoutSeconds));
            break;
          case 'DELETE':
            response = await _client
                .delete(uri, headers: headers)
                .timeout(const Duration(seconds: AppConfig.apiTimeoutSeconds));
            break;
          default:
            throw ApiException('Unsupported method: $method');
        }

        if (response.statusCode >= 200 && response.statusCode < 300) {
          if (response.body.isEmpty) return {};
          final decoded = jsonDecode(response.body);
          if (cacheKey != null) {
            await _storage.cacheResponse(cacheKey, decoded);
          }
          return decoded;
        }

        String message = 'Request failed (${response.statusCode})';
        try {
          final err = jsonDecode(response.body) as Map<String, dynamic>;
          message = err['message'] as String? ?? message;
        } catch (_) {}

        throw ApiException(message, statusCode: response.statusCode);
      } on ApiException catch (e) {
        lastError = e;
        if (e.statusCode != null && e.statusCode! < 500) rethrow;
      } catch (e) {
        lastError = ApiException('Network error. Please try again.', original: e);
      }
      if (attempt < AppConfig.maxRetryAttempts - 1) {
        await Future<void>.delayed(AppConfig.retryDelay);
      }
    }

    if (cacheKey != null) {
      final cached = _storage.getCachedResponse(cacheKey);
      if (cached != null) return cached;
    }
    throw lastError ?? ApiException('Unknown error');
  }
}
