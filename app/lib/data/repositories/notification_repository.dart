import '../mock/mock_data.dart';
import '../models/models.dart';

abstract class NotificationRepository {
  Future<List<NotificationItem>> getNotifications();
  Future<void> markAsRead(String notificationId);
  Future<void> markAllAsRead();
}

class MockNotificationRepository implements NotificationRepository {
  final List<NotificationItem> _items =
      List<NotificationItem>.from(MockSocialData.notifications);

  @override
  Future<List<NotificationItem>> getNotifications() async {
    await simulateMockNetwork();
    if (MockSimulationConfig.forceEmpty) return const <NotificationItem>[];
    return List<NotificationItem>.unmodifiable(_items);
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    final int idx = _items.indexWhere(
      (NotificationItem n) => n.id == notificationId,
    );
    if (idx >= 0) {
      _items[idx] = _items[idx].copyWith(isRead: true);
    }
  }

  @override
  Future<void> markAllAsRead() async {
    for (int i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(isRead: true);
    }
  }
}
