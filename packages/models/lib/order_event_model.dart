import 'package:core/core.dart';

class OrderEventModel {
  final String id;
  final String orderId;
  final String eventType; // e.g. ORDER_PLACED, ORDER_ACCEPTED, ORDER_PREPARING, ORDER_READY, RIDER_ASSIGNED, ORDER_PICKED_UP, OUT_FOR_DELIVERY, ORDER_DELIVERED, ORDER_CANCELLED
  final String actorId;
  final UserRole actorRole;
  final OrderStatus? statusBefore;
  final OrderStatus? statusAfter;
  final Map<String, dynamic> metadata;
  final DateTime timestamp;

  const OrderEventModel({
    required this.id,
    required this.orderId,
    required this.eventType,
    required this.actorId,
    required this.actorRole,
    this.statusBefore,
    this.statusAfter,
    this.metadata = const {},
    required this.timestamp,
  });

  OrderEventModel copyWith({
    String? id,
    String? orderId,
    String? eventType,
    String? actorId,
    UserRole? actorRole,
    OrderStatus? statusBefore,
    OrderStatus? statusAfter,
    Map<String, dynamic>? metadata,
    DateTime? timestamp,
  }) {
    return OrderEventModel(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      eventType: eventType ?? this.eventType,
      actorId: actorId ?? this.actorId,
      actorRole: actorRole ?? this.actorRole,
      statusBefore: statusBefore ?? this.statusBefore,
      statusAfter: statusAfter ?? this.statusAfter,
      metadata: metadata ?? this.metadata,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderId': orderId,
      'eventType': eventType,
      'actorId': actorId,
      'actorRole': actorRole.toValue(),
      'statusBefore': statusBefore?.name,
      'statusAfter': statusAfter?.name,
      'metadata': metadata,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory OrderEventModel.fromJson(Map<String, dynamic> json) {
    return OrderEventModel(
      id: json['id'] as String,
      orderId: json['orderId'] as String,
      eventType: json['eventType'] as String? ?? 'ORDER_UPDATE',
      actorId: json['actorId'] as String? ?? '',
      actorRole: json['actorRole'] != null ? UserRole.fromValue(json['actorRole'] as String) : UserRole.customer,
      statusBefore: json['statusBefore'] != null ? OrderStatus.fromValue(json['statusBefore'] as String) : null,
      statusAfter: json['statusAfter'] != null ? OrderStatus.fromValue(json['statusAfter'] as String) : null,
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
      timestamp: json['timestamp'] != null ? DateTime.parse(json['timestamp'] as String) : DateTime.now(),
    );
  }
}
