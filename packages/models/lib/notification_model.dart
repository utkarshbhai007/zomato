import 'package:core/core.dart';

/// 11 Notification events supported across PRD Section 14
enum NotificationEventType {
  newOrder,
  orderAccepted,
  orderRejected,
  preparingReady,
  riderAssigned,
  newDeliveryJob,
  pickupDeliveryStatus,
  paymentSuccessFailure,
  cancellationRefund,
  payoutProcessed,
  promotionalCampaign,
  supportReply;

  String toValue() => name;

  static NotificationEventType fromValue(String value) {
    return NotificationEventType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => NotificationEventType.promotionalCampaign,
    );
  }
}

/// Delivery channels for notifications
enum NotificationChannel {
  fcmPush,
  inApp,
  both,
  sms,
  whatsapp;

  String toValue() => name;

  static NotificationChannel fromValue(String value) {
    return NotificationChannel.values.firstWhere(
      (e) => e.name == value,
      orElse: () => NotificationChannel.both,
    );
  }
}

class NotificationModel {
  final String id;
  final String userId;
  final UserRole recipientRole;
  final String title;
  final String body;
  final NotificationEventType eventType;
  final NotificationChannel channel;
  final String type; // 'order', 'promo', 'wallet', 'support', 'system', 'payout'
  final Map<String, dynamic>? payload;
  final String? actionUrl;
  final bool isRead;
  final DateTime timestamp;

  const NotificationModel({
    required this.id,
    required this.userId,
    this.recipientRole = UserRole.customer,
    required this.title,
    required this.body,
    this.eventType = NotificationEventType.promotionalCampaign,
    this.channel = NotificationChannel.both,
    required this.type,
    this.payload,
    this.actionUrl,
    this.isRead = false,
    required this.timestamp,
  });

  NotificationModel copyWith({
    String? id,
    String? userId,
    UserRole? recipientRole,
    String? title,
    String? body,
    NotificationEventType? eventType,
    NotificationChannel? channel,
    String? type,
    Map<String, dynamic>? payload,
    String? actionUrl,
    bool? isRead,
    DateTime? timestamp,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      recipientRole: recipientRole ?? this.recipientRole,
      title: title ?? this.title,
      body: body ?? this.body,
      eventType: eventType ?? this.eventType,
      channel: channel ?? this.channel,
      type: type ?? this.type,
      payload: payload ?? this.payload,
      actionUrl: actionUrl ?? this.actionUrl,
      isRead: isRead ?? this.isRead,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'recipientRole': recipientRole.toValue(),
      'title': title,
      'body': body,
      'eventType': eventType.toValue(),
      'channel': channel.toValue(),
      'type': type,
      'payload': payload,
      'actionUrl': actionUrl,
      'isRead': isRead,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      recipientRole: json['recipientRole'] != null
          ? UserRole.fromValue(json['recipientRole'] as String)
          : UserRole.customer,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      eventType: json['eventType'] != null
          ? NotificationEventType.fromValue(json['eventType'] as String)
          : NotificationEventType.promotionalCampaign,
      channel: json['channel'] != null
          ? NotificationChannel.fromValue(json['channel'] as String)
          : NotificationChannel.both,
      type: json['type'] as String? ?? 'system',
      payload: json['payload'] as Map<String, dynamic>?,
      actionUrl: json['actionUrl'] as String?,
      isRead: json['isRead'] as bool? ?? false,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
    );
  }
}
