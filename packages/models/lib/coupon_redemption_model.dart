class CouponRedemptionModel {
  final String id;
  final String couponId;
  final String couponCode;
  final String userId;
  final String orderId;
  final int discountAmountMinor;
  final int orderSubtotalMinor;
  final DateTime redeemedAt;

  const CouponRedemptionModel({
    required this.id,
    required this.couponId,
    required this.couponCode,
    required this.userId,
    required this.orderId,
    required this.discountAmountMinor,
    required this.orderSubtotalMinor,
    required this.redeemedAt,
  });

  CouponRedemptionModel copyWith({
    String? id,
    String? couponId,
    String? couponCode,
    String? userId,
    String? orderId,
    int? discountAmountMinor,
    int? orderSubtotalMinor,
    DateTime? redeemedAt,
  }) {
    return CouponRedemptionModel(
      id: id ?? this.id,
      couponId: couponId ?? this.couponId,
      couponCode: couponCode ?? this.couponCode,
      userId: userId ?? this.userId,
      orderId: orderId ?? this.orderId,
      discountAmountMinor: discountAmountMinor ?? this.discountAmountMinor,
      orderSubtotalMinor: orderSubtotalMinor ?? this.orderSubtotalMinor,
      redeemedAt: redeemedAt ?? this.redeemedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'couponId': couponId,
      'couponCode': couponCode,
      'userId': userId,
      'orderId': orderId,
      'discountAmountMinor': discountAmountMinor,
      'orderSubtotalMinor': orderSubtotalMinor,
      'redeemedAt': redeemedAt.toIso8601String(),
    };
  }

  factory CouponRedemptionModel.fromJson(Map<String, dynamic> json) {
    return CouponRedemptionModel(
      id: json['id'] as String,
      couponId: json['couponId'] as String? ?? '',
      couponCode: json['couponCode'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      orderId: json['orderId'] as String? ?? '',
      discountAmountMinor: json['discountAmountMinor'] as int? ?? 0,
      orderSubtotalMinor: json['orderSubtotalMinor'] as int? ?? 0,
      redeemedAt: json['redeemedAt'] != null ? DateTime.parse(json['redeemedAt'] as String) : DateTime.now(),
    );
  }
}
