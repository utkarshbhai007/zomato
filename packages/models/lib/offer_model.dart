import 'package:core/core.dart';

enum OfferFundingType {
  platformFunded,
  merchantFunded,
  coFunded,
}

class OfferModel {
  final String id;
  final String restaurantId;
  final String code;
  final String title;
  final String description;
  final OfferFundingType fundingType;
  final String coFundingShare; // e.g. "50% PriBite / 50% Partner"
  final CouponType discountType; // flat or percentage
  final int discountValue; // minor amount or percentage integer (e.g. 50 for 50%)
  final int minOrderValueMinor;
  final int maxDiscountMinor;
  final DateTime validFrom;
  final DateTime validUntil;
  final bool isActive;
  final bool isOptedIn;
  final int redemptionCount;
  final int totalSalesMinor;
  final int totalDiscountMinor;

  const OfferModel({
    required this.id,
    required this.restaurantId,
    required this.code,
    required this.title,
    required this.description,
    required this.fundingType,
    this.coFundingShare = '',
    required this.discountType,
    required this.discountValue,
    this.minOrderValueMinor = 0,
    this.maxDiscountMinor = 0,
    required this.validFrom,
    required this.validUntil,
    this.isActive = true,
    this.isOptedIn = true,
    this.redemptionCount = 0,
    this.totalSalesMinor = 0,
    this.totalDiscountMinor = 0,
  });

  bool get isExpired => DateTime.now().isAfter(validUntil);

  double get roiMultiplier {
    if (totalDiscountMinor == 0) return 0.0;
    return totalSalesMinor / totalDiscountMinor;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurantId': restaurantId,
      'code': code,
      'title': title,
      'description': description,
      'fundingType': fundingType.name,
      'coFundingShare': coFundingShare,
      'discountType': discountType.toValue(),
      'discountValue': discountValue,
      'minOrderValueMinor': minOrderValueMinor,
      'maxDiscountMinor': maxDiscountMinor,
      'validFrom': validFrom.toIso8601String(),
      'validUntil': validUntil.toIso8601String(),
      'isActive': isActive,
      'isOptedIn': isOptedIn,
      'redemptionCount': redemptionCount,
      'totalSalesMinor': totalSalesMinor,
      'totalDiscountMinor': totalDiscountMinor,
    };
  }

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    return OfferModel(
      id: json['id'] as String,
      restaurantId: json['restaurantId'] as String? ?? 'rest_1',
      code: json['code'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      fundingType: OfferFundingType.values.firstWhere(
        (e) => e.name == json['fundingType'],
        orElse: () => OfferFundingType.merchantFunded,
      ),
      coFundingShare: json['coFundingShare'] as String? ?? '',
      discountType: CouponType.fromValue(json['discountType'] as String? ?? 'percentage'),
      discountValue: json['discountValue'] as int? ?? 0,
      minOrderValueMinor: json['minOrderValueMinor'] as int? ?? 0,
      maxDiscountMinor: json['maxDiscountMinor'] as int? ?? 0,
      validFrom: DateTime.parse(json['validFrom'] as String),
      validUntil: DateTime.parse(json['validUntil'] as String),
      isActive: json['isActive'] as bool? ?? true,
      isOptedIn: json['isOptedIn'] as bool? ?? true,
      redemptionCount: json['redemptionCount'] as int? ?? 0,
      totalSalesMinor: json['totalSalesMinor'] as int? ?? 0,
      totalDiscountMinor: json['totalDiscountMinor'] as int? ?? 0,
    );
  }
}
