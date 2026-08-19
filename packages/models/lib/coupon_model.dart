import 'package:core/core.dart';

class CouponModel {
  final String id;
  final String code;
  final CouponType type;
  final int value; // Flat amount in minor units or percentage integer (e.g. 20 for 20%)
  final int minOrderValueMinor;
  final int maxDiscountMinor;
  final int perUserLimit;
  final DateTime validFrom;
  final DateTime validUntil;
  final bool isActive;

  const CouponModel({
    required this.id,
    required this.code,
    required this.type,
    required this.value,
    this.minOrderValueMinor = 0,
    this.maxDiscountMinor = 0,
    this.perUserLimit = 1,
    required this.validFrom,
    required this.validUntil,
    this.isActive = true,
  });

  bool get isValid {
    if (!isActive) return false;
    final now = DateTime.now();
    return now.isAfter(validFrom) && now.isBefore(validUntil);
  }

  int calculateDiscount(int subtotalMinor) {
    if (!isValid || subtotalMinor < minOrderValueMinor) return 0;
    if (type == CouponType.flat) {
      return value < subtotalMinor ? value : subtotalMinor;
    } else {
      final discount = (subtotalMinor * value) ~/ 100;
      if (maxDiscountMinor > 0 && discount > maxDiscountMinor) {
        return maxDiscountMinor;
      }
      return discount;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'type': type.toValue(),
      'value': value,
      'minOrderValueMinor': minOrderValueMinor,
      'maxDiscountMinor': maxDiscountMinor,
      'perUserLimit': perUserLimit,
      'validFrom': validFrom.toIso8601String(),
      'validUntil': validUntil.toIso8601String(),
      'isActive': isActive,
    };
  }

  factory CouponModel.fromJson(Map<String, dynamic> json) {
    return CouponModel(
      id: json['id'] as String,
      code: json['code'] as String,
      type: CouponType.fromValue(json['type'] as String? ?? 'flat'),
      value: json['value'] as int? ?? 0,
      minOrderValueMinor: json['minOrderValueMinor'] as int? ?? 0,
      maxDiscountMinor: json['maxDiscountMinor'] as int? ?? 0,
      perUserLimit: json['perUserLimit'] as int? ?? 1,
      validFrom: DateTime.parse(json['validFrom'] as String),
      validUntil: DateTime.parse(json['validUntil'] as String),
      isActive: json['isActive'] as bool? ?? true,
    );
  }
}
