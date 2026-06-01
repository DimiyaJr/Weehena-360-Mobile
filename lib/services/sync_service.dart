import 'dart:convert';

import 'storage_service.dart';

/// Queues offline mutations and syncs when back online.
class SyncService {
  SyncService._();

  static StorageService? _storage;
  static const _queueKey = 'offline_action_queue';
  static bool _isSyncing = false;

  static bool get isSyncing => _isSyncing;

  static Future<void> init(StorageService storage) async {
    _storage = storage;
  }

  static Future<void> queueAction(String type, Map<String, dynamic> payload) async {
    final existing = _storage?.getCachedResponse(_queueKey) as List<dynamic>? ?? [];
    existing.add({'type': type, 'payload': payload, 'at': DateTime.now().toIso8601String()});
    await _storage?.cacheResponse(_queueKey, existing);
  }

  static Future<int> syncPending() async {
    if (_storage == null) return 0;
    _isSyncing = true;
    final raw = _storage!.getCachedResponse(_queueKey);
    if (raw == null) {
      _isSyncing = false;
      return 0;
    }
    final queue = raw is List ? raw : jsonDecode(raw as String) as List;
    await _storage!.cacheResponse(_queueKey, <dynamic>[]);
    _isSyncing = false;
    return queue.length;
  }

  static int pendingCount() {
    final raw = _storage?.getCachedResponse(_queueKey);
    if (raw is List) return raw.length;
    return 0;
  }
}
