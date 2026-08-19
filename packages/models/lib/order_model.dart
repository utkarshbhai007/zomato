import 'package:core/core.dart';
import 'address_model.dart';
import 'cart_model.dart';

class OrderModel {
  final String id;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String restaurantId;
  final String restaurantName;
  final String? riderId;
  final String? riderName;
  final String? riderPhone;
  final List<CartItemModel> items;
  final int subtotalMinor;
  final int discountMinor;
  final int deliveryFeeMinor;
  final int taxMinor;
  final int grandTotalMinor;
  final int commissionMinor;
  final int riderEarningMinor;
  final OrderStatus status;
  final PaymentStatus paymentStatus;
  final PaymentMethod paymentMethod;
  final AddressModel deliveryAddress;
  final String? deliveryInstructions;
  final DateTime? scheduledDeliveryTime;
  final DateTime createdAt;
  final String? cancellationReason;
  final String? razorpayOrderId;
  final String? razorpayPaymentId;

  const OrderModel({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.restaurantId,
    required this.restaurantName,
    this.riderId,
    this.riderName,
    this.riderPhone,
    required this.items,
    required this.subtotalMinor,
    required this.discountMinor,
    required this.deliveryFeeMinor,
    required this.taxMinor,
    required this.grandTotalMinor,
    required this.commissionMinor,
    required this.riderEarningMinor,
    required this.status,
    required this.paymentStatus,
    required this.paymentMethod,
    required this.deliveryAddress,
    this.deliveryInstructions,
    this.scheduledDeliveryTime,
    required this.createdAt,
    this.cancellationReason,
    this.razorpayOrderId,
    this.razorpayPaymentId,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'restaurantId': restaurantId,
      'restaurantName': restaurantName,
      'riderId': riderId,
      'riderName': riderName,
      'riderPhone': riderPhone,
      'items': items.map((e) => e.toJson()).toList(),
      'subtotalMinor': subtotalMinor,
      'discountMinor': discountMinor,
      'deliveryFeeMinor': deliveryFeeMinor,
      'taxMinor': taxMinor,
      'grandTotalMinor': grandTotalMinor,
      'commissionMinor': commissionMinor,
      'riderEarningMinor': riderEarningMinor,
      'status': status.toValue(),
      'paymentStatus': paymentStatus.toValue(),
      'paymentMethod': paymentMethod.toValue(),
      'deliveryAddress': deliveryAddress.toJson(),
      'deliveryInstructions': deliveryInstructions,
      'scheduledDeliveryTime': scheduledDeliveryTime?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'cancellationReason': cancellationReason,
      'razorpayOrderId': razorpayOrderId,
      'razorpayPaymentId': razorpayPaymentId,
    };
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String,
      customerId: json['customerId'] as String,
      customerName: json['customerName'] as String? ?? '',
      customerPhone: json['customerPhone'] as String? ?? '',
      restaurantId: json['restaurantId'] as String,
      restaurantName: json['restaurantName'] as String? ?? '',
      riderId: json['riderId'] as String?,
      riderName: json['riderName'] as String?,
      riderPhone: json['riderPhone'] as String?,
      items: (json['items'] as List<dynamic>?)
              ?.map((e) => CartItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      subtotalMinor: json['subtotalMinor'] as int? ?? 0,
      discountMinor: json['discountMinor'] as int? ?? 0,
      deliveryFeeMinor: json['deliveryFeeMinor'] as int? ?? 0,
      taxMinor: json['taxMinor'] as int? ?? 0,
      grandTotalMinor: json['grandTotalMinor'] as int? ?? 0,
      commissionMinor: json['commissionMinor'] as int? ?? 0,
      riderEarningMinor: json['riderEarningMinor'] as int? ?? 0,
      status: OrderStatus.fromValue(json['status'] as String? ?? 'placed'),
      paymentStatus: PaymentStatus.fromValue(json['paymentStatus'] as String? ?? 'pending'),
      paymentMethod: PaymentMethod.fromValue(json['paymentMethod'] as String? ?? 'razorpay'),
      deliveryAddress: AddressModel.fromJson(json['deliveryAddress'] as Map<String, dynamic>),
      deliveryInstructions: json['deliveryInstructions'] as String?,
      scheduledDeliveryTime: json['scheduledDeliveryTime'] != null
          ? DateTime.parse(json['scheduledDeliveryTime'] as String)
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      cancellationReason: json['cancellationReason'] as String?,
      razorpayOrderId: json['razorpayOrderId'] as String?,
      razorpayPaymentId: json['razorpayPaymentId'] as String?,
    );
  }
}
