import 'dart:async';
import 'package:core/core.dart';
import 'package:models/models.dart';

abstract class NotificationRepository {
  Future<Result<List<NotificationModel>, AppException>> getUserNotifications(String userId);
  Future<Result<bool, AppException>> markAsRead(String notificationId);
  Future<Result<bool, AppException>> markAllAsRead(String userId);
  Future<Result<bool, AppException>> clearNotifications(String userId);
  Stream<List<NotificationModel>> streamUserNotifications(String userId);
  Stream<int> streamUnreadCount(String userId);

  // Topic subscription management
  Future<Result<bool, AppException>> subscribeToTopic(String userId, String topic);
  Future<Result<bool, AppException>> unsubscribeFromTopic(String userId, String topic);
  Future<Result<List<String>, AppException>> getUserTopics(String userId);

  // PRD 14: 11 Multi-Event Dispatchers
  Future<Result<NotificationModel, AppException>> dispatchNewOrderNotification({
    required OrderModel order,
  });

  Future<Result<NotificationModel, AppException>> dispatchOrderStatusNotification({
    required OrderModel order,
    required OrderStatus status,
    String? reason,
  });

  Future<Result<NotificationModel, AppException>> dispatchRiderAssignedNotification({
    required OrderModel order,
    required String riderName,
    required String riderPhone,
    required String vehicleNumber,
  });

  Future<Result<NotificationModel, AppException>> dispatchNewDeliveryJobNotification({
    required String riderId,
    required OrderModel order,
    required int estimatedEarningsMinor,
  });

  Future<Result<NotificationModel, AppException>> dispatchPaymentNotification({
    required String customerId,
    required String orderId,
    required bool isSuccess,
    required int amountMinor,
    required String paymentMethod,
  });

  Future<Result<List<NotificationModel>, AppException>> dispatchCancellationRefundNotification({
    required OrderModel order,
    required String reason,
    required int refundAmountMinor,
    required String cancelledByRole,
  });

  Future<Result<NotificationModel, AppException>> dispatchPayoutProcessedNotification({
    required String recipientId,
    required UserRole role,
    required int amountMinor,
    required String utrReference,
    required String bankAccountMasked,
  });

  Future<Result<List<NotificationModel>, AppException>> dispatchPromotionalCampaignNotification({
    required String title,
    required String message,
    required String couponCode,
    required int discountPercentage,
    String? deepLinkTarget,
  });

  Future<Result<NotificationModel, AppException>> dispatchSupportReplyNotification({
    required String ticketId,
    required String recipientUserId,
    required String replyMessage,
    required String agentName,
  });
}

class MockNotificationRepository implements NotificationRepository {
  static final MockNotificationRepository _instance = MockNotificationRepository._internal();
  factory MockNotificationRepository() => _instance;

  final List<NotificationModel> _notifications = [];
  final Map<String, Set<String>> _userTopicSubscriptions = {};
  final StreamController<List<NotificationModel>> _streamController = StreamController<List<NotificationModel>>.broadcast();

  MockNotificationRepository._internal() {
    _seedDefaultNotifications();
  }

  void _seedDefaultNotifications() {
    _notifications.addAll([
      NotificationModel(
        id: 'notif_demo_1',
        userId: 'user_demo',
        recipientRole: UserRole.customer,
        title: 'Order Delivered! 🍕',
        body: 'Your order #ORD_9001 from Spice Junction Biryani has been delivered at doorstep.',
        eventType: NotificationEventType.pickupDeliveryStatus,
        channel: NotificationChannel.both,
        type: 'order',
        payload: {'orderId': 'ORD_9001', 'stage': 'delivered'},
        isRead: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
      ),
      NotificationModel(
        id: 'notif_demo_2',
        userId: 'user_demo',
        recipientRole: UserRole.customer,
        title: 'Weekend Feast 50% OFF! 🎉',
        body: 'Use code WELCOME50 to get flat 50% off on all dum biryanis this weekend.',
        eventType: NotificationEventType.promotionalCampaign,
        channel: NotificationChannel.both,
        type: 'promo',
        payload: {'couponCode': 'WELCOME50', 'deepLink': 'Biryani'},
        isRead: true,
        timestamp: DateTime.now().subtract(const Duration(hours: 4)),
      ),
      NotificationModel(
        id: 'notif_demo_3',
        userId: 'user_demo',
        recipientRole: UserRole.customer,
        title: 'Payment Successful 💳',
        body: 'Payment of ₹712.00 received via Razorpay for Order #ORD_9001.',
        eventType: NotificationEventType.paymentSuccessFailure,
        channel: NotificationChannel.both,
        type: 'wallet',
        payload: {'orderId': 'ORD_9001', 'amountMinor': 71200},
        isRead: true,
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
      ),
      NotificationModel(
        id: 'notif_rest_1',
        userId: 'rest_01',
        recipientRole: UserRole.restaurantOwner,
        title: '🚨 New Order Received!',
        body: 'New order #ORD_9001 with 2 items worth ₹712.00. Accept within 120s.',
        eventType: NotificationEventType.newOrder,
        channel: NotificationChannel.both,
        type: 'order',
        payload: {'orderId': 'ORD_9001'},
        isRead: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 35)),
      ),
      NotificationModel(
        id: 'notif_rider_1',
        userId: 'rider_01',
        recipientRole: UserRole.rider,
        title: '🛵 New Delivery Job Available!',
        body: 'Pickup from Spice Junction Biryani (2.4 km) • Payout ₹65.00.',
        eventType: NotificationEventType.newDeliveryJob,
        channel: NotificationChannel.both,
        type: 'order',
        payload: {'orderId': 'ORD_9001', 'payoutMinor': 6500},
        isRead: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 25)),
      ),
    ]);
  }

  void _notifyChange() {
    _streamController.add(List.unmodifiable(_notifications));
  }

  @override
  Future<Result<List<NotificationModel>, AppException>> getUserNotifications(String userId) async {
    final list = _notifications.where((n) => n.userId == userId).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return Success(list);
  }

  @override
  Stream<List<NotificationModel>> streamUserNotifications(String userId) {
    return _streamController.stream.map((list) => list.where((n) => n.userId == userId).toList()..sort((a, b) => b.timestamp.compareTo(a.timestamp)));
  }

  @override
  Stream<int> streamUnreadCount(String userId) {
    return _streamController.stream.map((list) => list.where((n) => n.userId == userId && !n.isRead).length);
  }

  @override
  Future<Result<bool, AppException>> markAsRead(String notificationId) async {
    final idx = _notifications.indexWhere((n) => n.id == notificationId);
    if (idx != -1) {
      _notifications[idx] = _notifications[idx].copyWith(isRead: true);
      _notifyChange();
    }
    return const Success(true);
  }

  @override
  Future<Result<bool, AppException>> markAllAsRead(String userId) async {
    for (int i = 0; i < _notifications.length; i++) {
      if (_notifications[i].userId == userId && !_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    }
    _notifyChange();
    return const Success(true);
  }

  @override
  Future<Result<bool, AppException>> clearNotifications(String userId) async {
    _notifications.removeWhere((n) => n.userId == userId);
    _notifyChange();
    return const Success(true);
  }

  @override
  Future<Result<bool, AppException>> subscribeToTopic(String userId, String topic) async {
    _userTopicSubscriptions.putIfAbsent(userId, () => <String>{}).add(topic);
    return const Success(true);
  }

  @override
  Future<Result<bool, AppException>> unsubscribeFromTopic(String userId, String topic) async {
    _userTopicSubscriptions[userId]?.remove(topic);
    return const Success(true);
  }

  @override
  Future<Result<List<String>, AppException>> getUserTopics(String userId) async {
    return Success(_userTopicSubscriptions[userId]?.toList() ?? ['promotions', 'order_updates']);
  }

  // PRD 14.1: New Order -> Restaurant
  @override
  Future<Result<NotificationModel, AppException>> dispatchNewOrderNotification({required OrderModel order}) async {
    final notif = NotificationModel(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      userId: order.restaurantId,
      recipientRole: UserRole.restaurantOwner,
      title: '🚨 New Order #${order.id}!',
      body: 'Customer placed order with ${order.items.length} items (${CurrencyFormatter.formatMinor(order.grandTotalMinor)}). Please accept and cook.',
      eventType: NotificationEventType.newOrder,
      channel: NotificationChannel.both,
      type: 'order',
      payload: {'orderId': order.id, 'itemCount': order.items.length, 'totalAmountMinor': order.grandTotalMinor},
      actionUrl: '/orders/${order.id}',
      timestamp: DateTime.now(),
    );
    _notifications.insert(0, notif);
    _notifyChange();
    return Success(notif);
  }

  // PRD 14.2 & 14.3 & 14.6: Order Status Updates (Accepted, Rejected, Preparing, Ready, Pickup, Delivered) -> Customer
  @override
  Future<Result<NotificationModel, AppException>> dispatchOrderStatusNotification({
    required OrderModel order,
    required OrderStatus status,
    String? reason,
  }) async {
    String title;
    String body;
    NotificationEventType eventType;

    switch (status) {
      case OrderStatus.accepted:
        title = 'Order Accepted! 🍳';
        body = '${order.restaurantName} accepted your order #${order.id} and sent it to the kitchen.';
        eventType = NotificationEventType.orderAccepted;
        break;
      case OrderStatus.preparing:
        title = 'Chef is Cooking 👨‍🍳';
        body = 'Your delicious meal for Order #${order.id} is being freshly prepared.';
        eventType = NotificationEventType.preparingReady;
        break;
      case OrderStatus.readyForPickup:
        title = 'Order Ready for Pickup 📦';
        body = 'Order #${order.id} is packed and waiting for delivery partner pickup.';
        eventType = NotificationEventType.preparingReady;
        break;
      case OrderStatus.pickedUp:
        title = 'Order Picked Up 🛵';
        body = 'Courier partner picked up your order #${order.id} and is heading your way.';
        eventType = NotificationEventType.pickupDeliveryStatus;
        break;
      case OrderStatus.onTheWay:
        title = 'Order On The Way 🚀';
        body = 'Your delivery is minutes away from your location!';
        eventType = NotificationEventType.pickupDeliveryStatus;
        break;
      case OrderStatus.delivered:
        title = 'Order Delivered! 🎉';
        body = 'Order #${order.id} has been delivered at your doorstep. Enjoy your meal!';
        eventType = NotificationEventType.pickupDeliveryStatus;
        break;
      case OrderStatus.cancelled:
        title = 'Order Cancelled ❌';
        body = 'Order #${order.id} was cancelled. ${reason ?? "Refund has been initiated to your account."}';
        eventType = NotificationEventType.orderRejected;
        break;
      default:
        title = 'Order Update #${order.id}';
        body = 'Status updated to ${status.name}.';
        eventType = NotificationEventType.pickupDeliveryStatus;
    }

    final notif = NotificationModel(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      userId: order.customerId,
      recipientRole: UserRole.customer,
      title: title,
      body: body,
      eventType: eventType,
      channel: NotificationChannel.both,
      type: 'order',
      payload: {'orderId': order.id, 'status': status.name, 'reason': reason},
      actionUrl: '/track/${order.id}',
      timestamp: DateTime.now(),
    );
    _notifications.insert(0, notif);
    _notifyChange();
    return Success(notif);
  }

  // PRD 14.4: Rider Assigned -> Customer
  @override
  Future<Result<NotificationModel, AppException>> dispatchRiderAssignedNotification({
    required OrderModel order,
    required String riderName,
    required String riderPhone,
    required String vehicleNumber,
  }) async {
    final notif = NotificationModel(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      userId: order.customerId,
      recipientRole: UserRole.customer,
      title: 'Delivery Partner Assigned 🛵',
      body: '$riderName ($vehicleNumber) has been assigned to deliver order #${order.id}. Contact: $riderPhone.',
      eventType: NotificationEventType.riderAssigned,
      channel: NotificationChannel.both,
      type: 'order',
      payload: {'orderId': order.id, 'riderName': riderName, 'riderPhone': riderPhone, 'vehicleNumber': vehicleNumber},
      actionUrl: '/track/${order.id}',
      timestamp: DateTime.now(),
    );
    _notifications.insert(0, notif);
    _notifyChange();
    return Success(notif);
  }

  // PRD 14.5: New Delivery Job -> Rider
  @override
  Future<Result<NotificationModel, AppException>> dispatchNewDeliveryJobNotification({
    required String riderId,
    required OrderModel order,
    required int estimatedEarningsMinor,
  }) async {
    final notif = NotificationModel(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      userId: riderId,
      recipientRole: UserRole.rider,
      title: '🛵 New Delivery Request • ${CurrencyFormatter.formatMinor(estimatedEarningsMinor)}',
      body: 'Pickup at ${order.restaurantName} ➔ Drop at ${order.deliveryAddress.formattedAddress}. Accept within 45s.',
      eventType: NotificationEventType.newDeliveryJob,
      channel: NotificationChannel.both,
      type: 'order',
      payload: {'orderId': order.id, 'earningsMinor': estimatedEarningsMinor, 'restaurantName': order.restaurantName},
      actionUrl: '/duty/jobs/${order.id}',
      timestamp: DateTime.now(),
    );
    _notifications.insert(0, notif);
    _notifyChange();
    return Success(notif);
  }

  // PRD 14.7: Payment Success / Failure -> Customer
  @override
  Future<Result<NotificationModel, AppException>> dispatchPaymentNotification({
    required String customerId,
    required String orderId,
    required bool isSuccess,
    required int amountMinor,
    required String paymentMethod,
  }) async {
    final notif = NotificationModel(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      userId: customerId,
      recipientRole: UserRole.customer,
      title: isSuccess ? 'Payment Successful ✅' : 'Payment Failed ⚠️',
      body: isSuccess
          ? 'Payment of ${CurrencyFormatter.formatMinor(amountMinor)} for Order #$orderId was successful via $paymentMethod.'
          : 'Payment of ${CurrencyFormatter.formatMinor(amountMinor)} for Order #$orderId failed. Please retry payment to proceed.',
      eventType: NotificationEventType.paymentSuccessFailure,
      channel: NotificationChannel.both,
      type: isSuccess ? 'wallet' : 'system',
      payload: {'orderId': orderId, 'amountMinor': amountMinor, 'isSuccess': isSuccess, 'paymentMethod': paymentMethod},
      actionUrl: '/orders/$orderId',
      timestamp: DateTime.now(),
    );
    _notifications.insert(0, notif);
    _notifyChange();
    return Success(notif);
  }

  // PRD 14.8: Cancellation / Refund -> Affected parties (Customer, Restaurant, Rider)
  @override
  Future<Result<List<NotificationModel>, AppException>> dispatchCancellationRefundNotification({
    required OrderModel order,
    required String reason,
    required int refundAmountMinor,
    required String cancelledByRole,
  }) async {
    final List<NotificationModel> created = [];

    // 1. Customer Notification
    final custNotif = NotificationModel(
      id: 'notif_c_${DateTime.now().millisecondsSinceEpoch}',
      userId: order.customerId,
      recipientRole: UserRole.customer,
      title: 'Order Cancelled & Refund Initiated 💰',
      body: 'Order #${order.id} was cancelled ($reason). Refund of ${CurrencyFormatter.formatMinor(refundAmountMinor)} has been credited.',
      eventType: NotificationEventType.cancellationRefund,
      channel: NotificationChannel.both,
      type: 'order',
      payload: {'orderId': order.id, 'refundAmountMinor': refundAmountMinor, 'reason': reason},
      timestamp: DateTime.now(),
    );
    created.add(custNotif);

    // 2. Restaurant Notification
    final restNotif = NotificationModel(
      id: 'notif_r_${DateTime.now().millisecondsSinceEpoch}',
      userId: order.restaurantId,
      recipientRole: UserRole.restaurantOwner,
      title: 'Order #${order.id} Cancelled',
      body: 'Order #${order.id} was cancelled by $cancelledByRole ($reason).',
      eventType: NotificationEventType.cancellationRefund,
      channel: NotificationChannel.both,
      type: 'order',
      payload: {'orderId': order.id, 'reason': reason},
      timestamp: DateTime.now(),
    );
    created.add(restNotif);

    // 3. Rider Notification (if assigned)
    if (order.riderId != null) {
      final riderNotif = NotificationModel(
        id: 'notif_d_${DateTime.now().millisecondsSinceEpoch}',
        userId: order.riderId!,
        recipientRole: UserRole.rider,
        title: 'Delivery Task Cancelled',
        body: 'Order #${order.id} was cancelled. Return to duty pool for next assignment.',
        eventType: NotificationEventType.cancellationRefund,
        channel: NotificationChannel.both,
        type: 'order',
        payload: {'orderId': order.id},
        timestamp: DateTime.now(),
      );
      created.add(riderNotif);
    }

    _notifications.insertAll(0, created);
    _notifyChange();
    return Success(created);
  }

  // PRD 14.9: Payout Processed -> Restaurant / Rider
  @override
  Future<Result<NotificationModel, AppException>> dispatchPayoutProcessedNotification({
    required String recipientId,
    required UserRole role,
    required int amountMinor,
    required String utrReference,
    required String bankAccountMasked,
  }) async {
    final notif = NotificationModel(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      userId: recipientId,
      recipientRole: role,
      title: 'Bank Payout Processed 🏦',
      body: '${CurrencyFormatter.formatMinor(amountMinor)} transferred to bank $bankAccountMasked (UTR: $utrReference).',
      eventType: NotificationEventType.payoutProcessed,
      channel: NotificationChannel.both,
      type: 'payout',
      payload: {'amountMinor': amountMinor, 'utrReference': utrReference, 'bank': bankAccountMasked},
      actionUrl: '/finance/payouts',
      timestamp: DateTime.now(),
    );
    _notifications.insert(0, notif);
    _notifyChange();
    return Success(notif);
  }

  // PRD 14.10: Promotional Campaign -> Customers
  @override
  Future<Result<List<NotificationModel>, AppException>> dispatchPromotionalCampaignNotification({
    required String title,
    required String message,
    required String couponCode,
    required int discountPercentage,
    String? deepLinkTarget,
  }) async {
    final notif = NotificationModel(
      id: 'notif_promo_${DateTime.now().millisecondsSinceEpoch}',
      userId: 'user_demo',
      recipientRole: UserRole.customer,
      title: title,
      body: '$message • Use code $couponCode for $discountPercentage% OFF!',
      eventType: NotificationEventType.promotionalCampaign,
      channel: NotificationChannel.fcmPush,
      type: 'promo',
      payload: {'couponCode': couponCode, 'discountPercentage': discountPercentage, 'deepLink': deepLinkTarget},
      actionUrl: '/offers/$couponCode',
      timestamp: DateTime.now(),
    );
    _notifications.insert(0, notif);
    _notifyChange();
    return Success([notif]);
  }

  // PRD 14.11: Support Reply -> Ticket Owner
  @override
  Future<Result<NotificationModel, AppException>> dispatchSupportReplyNotification({
    required String ticketId,
    required String recipientUserId,
    required String replyMessage,
    required String agentName,
  }) async {
    final notif = NotificationModel(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      userId: recipientUserId,
      recipientRole: UserRole.customer,
      title: 'Support Update on Ticket #$ticketId 💬',
      body: '$agentName: "$replyMessage"',
      eventType: NotificationEventType.supportReply,
      channel: NotificationChannel.both,
      type: 'support',
      payload: {'ticketId': ticketId, 'agentName': agentName},
      actionUrl: '/support/$ticketId',
      timestamp: DateTime.now(),
    );
    _notifications.insert(0, notif);
    _notifyChange();
    return Success(notif);
  }
}
