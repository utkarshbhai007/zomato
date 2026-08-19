import 'package:core/core.dart';
import 'package:models/models.dart';

abstract class NotificationRepository {
  Future<Result<List<NotificationModel>, AppException>> getUserNotifications(String userId);
  Future<Result<bool, AppException>> markAsRead(String notificationId);
}

class MockNotificationRepository implements NotificationRepository {
  final List<NotificationModel> _notifications = [
    NotificationModel(
      id: 'notif_1',
      userId: 'user_demo',
      title: 'Order Delivered! 🍕',
      body: 'Your order #ORD_9001 from Spice Junction Biryani & Curry has been delivered.',
      type: 'order',
      isRead: false,
      timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
    ),
    NotificationModel(
      id: 'notif_2',
      userId: 'user_demo',
      title: 'Welcome Bonus Credited 💳',
      body: '₹1,000.00 has been credited to your FoodExpress Wallet.',
      type: 'wallet',
      isRead: true,
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  @override
  Future<Result<List<NotificationModel>, AppException>> getUserNotifications(String userId) async {
    return Success(_notifications.where((n) => n.userId == userId).toList());
  }

  @override
  Future<Result<bool, AppException>> markAsRead(String notificationId) async {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index >= 0) {
      final existing = _notifications[index];
      _notifications[index] = NotificationModel(
        id: existing.id,
        userId: existing.userId,
        title: existing.title,
        body: existing.body,
        type: existing.type,
        isRead: true,
        timestamp: existing.timestamp,
      );
    }
    return const Success(true);
  }
}
