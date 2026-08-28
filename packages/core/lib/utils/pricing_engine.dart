import 'dart:math';

/// Configuration rules for the platform pricing and commission engine
class PricingConfig {
  final int packagingFeeMinor; // Default: ₹15.00 = 1500 paise
  final int platformFeeMinor; // Default: ₹5.00 = 500 paise
  final double gstTaxRate; // Default: 5% (0.05)
  final int freeDeliveryThresholdMinor; // Default: ₹499.00 = 49900 paise
  final int baseDeliveryFeeMinor; // Default: ₹35.00 = 3500 paise
  final double baseDeliveryDistanceKm; // Default: 3.0 km
  final int extraPerKmFeeMinor; // Default: ₹10.00 = 1000 paise per km beyond base
  final double defaultCommissionRate; // Default: 15% (0.15)
  final int riderBaseEarningMinor; // Default: ₹32.00 = 3200 paise
  final int riderPerKmEarningMinor; // Default: ₹8.00 = 800 paise per km

  const PricingConfig({
    this.packagingFeeMinor = 1500,
    this.platformFeeMinor = 500,
    this.gstTaxRate = 0.05,
    this.freeDeliveryThresholdMinor = 49900,
    this.baseDeliveryFeeMinor = 3500,
    this.baseDeliveryDistanceKm = 3.0,
    this.extraPerKmFeeMinor = 1000,
    this.defaultCommissionRate = 0.15,
    this.riderBaseEarningMinor = 3200,
    this.riderPerKmEarningMinor = 800,
  });
}

/// Item input model for authoritative price calculation
class PricingCartItem {
  final String itemId;
  final String name;
  final int priceMinor;
  final int quantity;
  final List<PricingAddOn> addOns;

  const PricingCartItem({
    required this.itemId,
    required this.name,
    required this.priceMinor,
    required this.quantity,
    this.addOns = const [],
  });

  int get singleItemWithAddOnsMinor {
    final addOnsTotal = addOns.fold<int>(0, (sum, a) => sum + a.priceMinor);
    return priceMinor + addOnsTotal;
  }

  int get totalItemCostMinor => singleItemWithAddOnsMinor * quantity;
}

class PricingAddOn {
  final String id;
  final String name;
  final int priceMinor;

  const PricingAddOn({
    required this.id,
    required this.name,
    required this.priceMinor,
  });
}

/// Coupon rule definition
class PricingCoupon {
  final String code;
  final String type; // 'percentage' | 'flat'
  final int value; // e.g. 50 (%) or 10000 (paise)
  final int minOrderValueMinor;
  final int maxDiscountMinor;
  final bool isActive;

  const PricingCoupon({
    required this.code,
    required this.type,
    required this.value,
    this.minOrderValueMinor = 0,
    this.maxDiscountMinor = 0,
    this.isActive = true,
  });
}

/// Immutable pricing calculation snapshot stored with historical orders
class PricingCalculationResult {
  final int itemsTotalMinor;
  final int discountMinor;
  final String? appliedCouponCode;
  final int taxableAmountMinor;
  final int deliveryFeeMinor;
  final int packagingFeeMinor;
  final int platformFeeMinor;
  final int taxMinor;
  final int grandTotalMinor;
  final int restaurantCommissionMinor;
  final int restaurantNetEarningsMinor;
  final int riderEarningMinor;
  final double distanceKm;
  final double appliedCommissionRate;

  const PricingCalculationResult({
    required this.itemsTotalMinor,
    required this.discountMinor,
    this.appliedCouponCode,
    required this.taxableAmountMinor,
    required this.deliveryFeeMinor,
    required this.packagingFeeMinor,
    required this.platformFeeMinor,
    required this.taxMinor,
    required this.grandTotalMinor,
    required this.restaurantCommissionMinor,
    required this.restaurantNetEarningsMinor,
    required this.riderEarningMinor,
    required this.distanceKm,
    required this.appliedCommissionRate,
  });

  Map<String, dynamic> toSnapshotMap() {
    return {
      'itemsTotalMinor': itemsTotalMinor,
      'discountMinor': discountMinor,
      'appliedCouponCode': appliedCouponCode,
      'taxableAmountMinor': taxableAmountMinor,
      'deliveryFeeMinor': deliveryFeeMinor,
      'packagingFeeMinor': packagingFeeMinor,
      'platformFeeMinor': platformFeeMinor,
      'taxMinor': taxMinor,
      'grandTotalMinor': grandTotalMinor,
      'restaurantCommissionMinor': restaurantCommissionMinor,
      'restaurantNetEarningsMinor': restaurantNetEarningsMinor,
      'riderEarningMinor': riderEarningMinor,
      'distanceKm': distanceKm,
      'appliedCommissionRate': appliedCommissionRate,
    };
  }

  factory PricingCalculationResult.fromSnapshotMap(Map<String, dynamic> map) {
    return PricingCalculationResult(
      itemsTotalMinor: map['itemsTotalMinor'] as int? ?? 0,
      discountMinor: map['discountMinor'] as int? ?? 0,
      appliedCouponCode: map['appliedCouponCode'] as String?,
      taxableAmountMinor: map['taxableAmountMinor'] as int? ?? 0,
      deliveryFeeMinor: map['deliveryFeeMinor'] as int? ?? 0,
      packagingFeeMinor: map['packagingFeeMinor'] as int? ?? 0,
      platformFeeMinor: map['platformFeeMinor'] as int? ?? 0,
      taxMinor: map['taxMinor'] as int? ?? 0,
      grandTotalMinor: map['grandTotalMinor'] as int? ?? 0,
      restaurantCommissionMinor: map['restaurantCommissionMinor'] as int? ?? 0,
      restaurantNetEarningsMinor: map['restaurantNetEarningsMinor'] as int? ?? 0,
      riderEarningMinor: map['riderEarningMinor'] as int? ?? 0,
      distanceKm: (map['distanceKm'] as num?)?.toDouble() ?? 0.0,
      appliedCommissionRate: (map['appliedCommissionRate'] as num?)?.toDouble() ?? 0.15,
    );
  }
}

/// Server-authoritative Pricing & Commission Engine (PRD Section 19)
class PricingEngine {
  final PricingConfig config;

  const PricingEngine({this.config = const PricingConfig()});

  /// Calculate authoritative items total:
  /// itemsTotal = sum(authoritative menu item prices × quantities + add-ons)
  int calculateItemsTotal(List<PricingCartItem> items) {
    int sum = 0;
    for (final item in items) {
      sum += item.totalItemCostMinor;
    }
    return sum;
  }

  /// Authoritative discount calculation from coupon rules
  int calculateDiscount({
    required int itemsTotalMinor,
    PricingCoupon? coupon,
  }) {
    if (coupon == null || !coupon.isActive) return 0;
    if (itemsTotalMinor < coupon.minOrderValueMinor) return 0;

    if (coupon.type == 'flat') {
      return min(coupon.value, itemsTotalMinor);
    } else if (coupon.type == 'percentage') {
      final rawDiscount = ((itemsTotalMinor * coupon.value) ~/ 100);
      return coupon.maxDiscountMinor > 0 ? min(rawDiscount, coupon.maxDiscountMinor) : rawDiscount;
    }

    return 0;
  }

  /// Distance-based delivery fee calculation
  int calculateDeliveryFee({
    required int itemsTotalMinor,
    double distanceKm = 2.5,
  }) {
    // Free delivery over configured threshold (e.g. ₹499)
    if (itemsTotalMinor >= config.freeDeliveryThresholdMinor) {
      return 0;
    }

    int fee = config.baseDeliveryFeeMinor;
    if (distanceKm > config.baseDeliveryDistanceKm) {
      final extraKm = (distanceKm - config.baseDeliveryDistanceKm).ceil();
      fee += extraKm * config.extraPerKmFeeMinor;
    }

    return fee;
  }

  /// Tax calculation: 5% GST on taxable food subtotal
  int calculateTax({required int taxableAmountMinor}) {
    return (taxableAmountMinor * config.gstTaxRate).round();
  }

  /// Restaurant commission calculation:
  /// restaurantCommission = itemsTotal * commissionRate
  int calculateRestaurantCommission({
    required int itemsTotalMinor,
    double? commissionRateOverride,
  }) {
    final rate = commissionRateOverride ?? config.defaultCommissionRate;
    return (itemsTotalMinor * rate).round();
  }

  /// Rider earnings calculation (independent from restaurant commission)
  int calculateRiderEarnings({
    double distanceKm = 2.5,
  }) {
    int earnings = config.riderBaseEarningMinor;
    if (distanceKm > config.baseDeliveryDistanceKm) {
      final extraKm = (distanceKm - config.baseDeliveryDistanceKm).ceil();
      earnings += extraKm * config.riderPerKmEarningMinor;
    }
    return earnings;
  }

  /// Complete authoritative calculation resulting in immutable order snapshot
  PricingCalculationResult calculateFullOrder({
    required List<PricingCartItem> items,
    PricingCoupon? coupon,
    double distanceKm = 2.5,
    double? commissionRateOverride,
  }) {
    final itemsTotalMinor = calculateItemsTotal(items);
    final discountMinor = calculateDiscount(itemsTotalMinor: itemsTotalMinor, coupon: coupon);
    final taxableAmountMinor = max(0, itemsTotalMinor - discountMinor);
    final deliveryFeeMinor = calculateDeliveryFee(itemsTotalMinor: itemsTotalMinor, distanceKm: distanceKm);
    final packagingFeeMinor = config.packagingFeeMinor;
    final platformFeeMinor = config.platformFeeMinor;
    final taxMinor = calculateTax(taxableAmountMinor: taxableAmountMinor);

    final grandTotalMinor = taxableAmountMinor + deliveryFeeMinor + packagingFeeMinor + platformFeeMinor + taxMinor;

    final commissionRate = commissionRateOverride ?? config.defaultCommissionRate;
    final restaurantCommissionMinor = calculateRestaurantCommission(
      itemsTotalMinor: itemsTotalMinor,
      commissionRateOverride: commissionRate,
    );
    final restaurantNetEarningsMinor = max(0, itemsTotalMinor - restaurantCommissionMinor);

    final riderEarningMinor = calculateRiderEarnings(distanceKm: distanceKm);

    return PricingCalculationResult(
      itemsTotalMinor: itemsTotalMinor,
      discountMinor: discountMinor,
      appliedCouponCode: discountMinor > 0 ? coupon?.code : null,
      taxableAmountMinor: taxableAmountMinor,
      deliveryFeeMinor: deliveryFeeMinor,
      packagingFeeMinor: packagingFeeMinor,
      platformFeeMinor: platformFeeMinor,
      taxMinor: taxMinor,
      grandTotalMinor: grandTotalMinor,
      restaurantCommissionMinor: restaurantCommissionMinor,
      restaurantNetEarningsMinor: restaurantNetEarningsMinor,
      riderEarningMinor: riderEarningMinor,
      distanceKm: distanceKm,
      appliedCommissionRate: commissionRate,
    );
  }
}
