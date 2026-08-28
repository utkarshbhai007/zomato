import 'package:core/core.dart';

class PaymentRecordModel {
  final String id;
  final String orderId;
  final String customerId;
  final String provider; // 'razorpay', 'cod', 'wallet'
  final String? providerOrderId;
  final String? providerPaymentId;
  final String? providerSignature;
  final PaymentStatus status;
  final int amountMinor;
  final String currency;
  final String method; // 'upi', 'card', 'netbanking', 'wallet', 'cod'
  final String? failureReason;
  final String? refundId;
  final int? refundAmountMinor;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const PaymentRecordModel({
    required this.id,
    required this.orderId,
    required this.customerId,
    required this.provider,
    this.providerOrderId,
    this.providerPaymentId,
    this.providerSignature,
    required this.status,
    required this.amountMinor,
    this.currency = 'INR',
    required this.method,
    this.failureReason,
    this.refundId,
    this.refundAmountMinor,
    required this.createdAt,
    this.updatedAt,
  });

  PaymentRecordModel copyWith({
    String? id,
    String? orderId,
    String? customerId,
    String? provider,
    String? providerOrderId,
    String? providerPaymentId,
    String? providerSignature,
    PaymentStatus? status,
    int? amountMinor,
    String? currency,
    String? method,
    String? failureReason,
    String? refundId,
    int? refundAmountMinor,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PaymentRecordModel(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      customerId: customerId ?? this.customerId,
      provider: provider ?? this.provider,
      providerOrderId: providerOrderId ?? this.providerOrderId,
      providerPaymentId: providerPaymentId ?? this.providerPaymentId,
      providerSignature: providerSignature ?? this.providerSignature,
      status: status ?? this.status,
      amountMinor: amountMinor ?? this.amountMinor,
      currency: currency ?? this.currency,
      method: method ?? this.method,
      failureReason: failureReason ?? this.failureReason,
      refundId: refundId ?? this.refundId,
      refundAmountMinor: refundAmountMinor ?? this.refundAmountMinor,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderId': orderId,
      'customerId': customerId,
      'provider': provider,
      'providerOrderId': providerOrderId,
      'providerPaymentId': providerPaymentId,
      'providerSignature': providerSignature,
      'status': status.toValue(),
      'amountMinor': amountMinor,
      'currency': currency,
      'method': method,
      'failureReason': failureReason,
      'refundId': refundId,
      'refundAmountMinor': refundAmountMinor,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory PaymentRecordModel.fromJson(Map<String, dynamic> json) {
    return PaymentRecordModel(
      id: json['id'] as String,
      orderId: json['orderId'] as String,
      customerId: json['customerId'] as String? ?? '',
      provider: json['provider'] as String? ?? 'razorpay',
      providerOrderId: json['providerOrderId'] as String?,
      providerPaymentId: json['providerPaymentId'] as String?,
      providerSignature: json['providerSignature'] as String?,
      status: json['status'] != null ? PaymentStatus.fromValue(json['status'] as String) : PaymentStatus.pending,
      amountMinor: json['amountMinor'] as int? ?? 0,
      currency: json['currency'] as String? ?? 'INR',
      method: json['method'] as String? ?? 'upi',
      failureReason: json['failureReason'] as String?,
      refundId: json['refundId'] as String?,
      refundAmountMinor: json['refundAmountMinor'] as int?,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'] as String) : DateTime.now(),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt'] as String) : null,
    );
  }
}
