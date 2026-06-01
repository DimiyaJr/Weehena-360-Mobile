import 'package:flutter/foundation.dart';

import '../models/notification_model.dart';

class NotificationProvider extends ChangeNotifier {
  final List<AppNotificationModel> _items = [
    AppNotificationModel(
      id: 'n1',
      title: 'Low Stock Alert',
      body: 'Layer Feed is below critical threshold.',
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      type: 'warning',
    ),
    AppNotificationModel(
      id: 'n2',
      title: 'New Order Assigned',
      body: 'Order WF-1001 requires your attention.',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      type: 'order',
    ),
  ];

  List<AppNotificationModel> get items => List.unmodifiable(_items);
  int get unreadCount => _items.where((n) => !n.read).length;

  void markRead(String id) {
    final i = _items.indexWhere((n) => n.id == id);
    if (i >= 0) {
      final n = _items[i];
      _items[i] = AppNotificationModel(
        id: n.id,
        title: n.title,
        body: n.body,
        createdAt: n.createdAt,
        type: n.type,
        read: true,
      );
      notifyListeners();
    }
  }

  void markAllRead() {
    for (var i = 0; i < _items.length; i++) {
      final n = _items[i];
      _items[i] = AppNotificationModel(
        id: n.id,
        title: n.title,
        body: n.body,
        createdAt: n.createdAt,
        type: n.type,
        read: true,
      );
    }
    notifyListeners();
  }
}
