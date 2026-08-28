import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:firebase/firebase.dart';

void main() {
  group('PRD Section 19: Pricing & Commission Engine Tests', () {
    late PricingEngine pricingEngine;
    late CloudFunctionsService cloudFunctions;

    setUp(() {
      pricingEngine = const PricingEngine();
      cloudFunctions = MockCloudFunctionsService();
    });

    test('1. itemsTotal: Sums authoritative menu item prices × quantities + add-ons', () {
      final items = [
        const PricingCartItem(
          itemId: 'biryani_01',
          name: 'Chicken Dum Biryani',
          priceMinor: 32000, // ₹320.00
          quantity: 2,
          addOns: [
            PricingAddOn(id: 'addon_egg', name: 'Extra Boiled Egg', priceMinor: 2000), // ₹20.00
            PricingAddOn(id: 'addon_raita', name: 'Extra Raita', priceMinor: 3000), // ₹30.00
          ],
        ),
        const PricingCartItem(
          itemId: 'coke_01',
          name: 'Coke Zero Can',
          priceMinor: 4000, // ₹40.00
          quantity: 3,
        ),
      ];

      // Item 1: (32000 + 2000 + 3000) * 2 = 37000 * 2 = 74000
      // Item 2: 4000 * 3 = 12000
      // Total: 74000 + 12000 = 86000 paise (₹860.00)
      final total = pricingEngine.calculateItemsTotal(items);
      expect(total, equals(86000));
    });

    test('2. Discount: Authoritative calculation for flat, percentage, MOV & caps', () {
      // 50% discount with max ₹100 (10000 paise) cap
      const percentageCoupon = PricingCoupon(
        code: 'WELCOME50',
        type: 'percentage',
        value: 50,
        minOrderValueMinor: 19900, // ₹199.00
        maxDiscountMinor: 10000, // ₹100.00
      );

      // Above MOV with cap applied: 50% of 40000 = 20000 -> capped at 10000
      final cappedDiscount = pricingEngine.calculateDiscount(
        itemsTotalMinor: 40000,
        coupon: percentageCoupon,
      );
      expect(cappedDiscount, equals(10000));

      // Below MOV -> 0 discount
      final belowMovDiscount = pricingEngine.calculateDiscount(
        itemsTotalMinor: 15000,
        coupon: percentageCoupon,
      );
      expect(belowMovDiscount, equals(0));

      // Flat ₹100 coupon
      const flatCoupon = PricingCoupon(
        code: 'FLAT100',
        type: 'flat',
        value: 10000, // ₹100.00
        minOrderValueMinor: 30000, // ₹300.00
      );
      final flatDiscount = pricingEngine.calculateDiscount(
        itemsTotalMinor: 50000,
        coupon: flatCoupon,
      );
      expect(flatDiscount, equals(10000));
    });

    test('3. Delivery Fee: Free above threshold & distance tiers below threshold', () {
      // Order >= ₹499 (49900 paise) gets free delivery
      final freeFee = pricingEngine.calculateDeliveryFee(
        itemsTotalMinor: 55000,
        distanceKm: 8.5,
      );
      expect(freeFee, equals(0));

      // Base fee (<= 3.0 km) below ₹499
      final baseFee = pricingEngine.calculateDeliveryFee(
        itemsTotalMinor: 25000,
        distanceKm: 2.5,
      );
      expect(baseFee, equals(3500)); // ₹35.00

      // Distance tiered fee (5.5 km -> 3.0 base + 2.5 extra km = 3 extra km ceil -> 3500 + 3000 = 6500)
      final distanceFee = pricingEngine.calculateDeliveryFee(
        itemsTotalMinor: 25000,
        distanceKm: 5.5,
      );
      expect(distanceFee, equals(6500)); // ₹65.00
    });

    test('4. Tax & Fees: 5% GST on taxable amount + packaging + platform fee', () {
      final tax = pricingEngine.calculateTax(taxableAmountMinor: 30000);
      expect(tax, equals(1500)); // 5% of ₹300 = ₹15.00

      expect(pricingEngine.config.packagingFeeMinor, equals(1500)); // ₹15.00
      expect(pricingEngine.config.platformFeeMinor, equals(500)); // ₹5.00
    });

    test('5. Grand Total: Computed server-side with integer minor precision', () {
      final items = [
        const PricingCartItem(
          itemId: 'pizza_01',
          name: 'Margherita Pizza',
          priceMinor: 30000, // ₹300.00
          quantity: 1,
        ),
      ];
      const coupon = PricingCoupon(
        code: 'WELCOME50',
        type: 'percentage',
        value: 50,
        minOrderValueMinor: 19900,
        maxDiscountMinor: 10000, // ₹100.00
      );

      final result = pricingEngine.calculateFullOrder(
        items: items,
        coupon: coupon,
        distanceKm: 2.0,
      );

      // Subtotal: 30000 (₹300.00)
      // Discount: 10000 (₹100.00)
      // Taxable: 20000 (₹200.00)
      // Tax (5%): 1000 (₹10.00)
      // Delivery Fee: 3500 (₹35.00)
      // Packaging Fee: 1500 (₹15.00)
      // Platform Fee: 500 (₹5.00)
      // Grand Total: 20000 + 1000 + 3500 + 1500 + 500 = 26500 (₹265.00)
      expect(result.itemsTotalMinor, equals(30000));
      expect(result.discountMinor, equals(10000));
      expect(result.taxableAmountMinor, equals(20000));
      expect(result.taxMinor, equals(1000));
      expect(result.deliveryFeeMinor, equals(3500));
      expect(result.packagingFeeMinor, equals(1500));
      expect(result.platformFeeMinor, equals(500));
      expect(result.grandTotalMinor, equals(26500));
    });

    test('6. Restaurant Commission: Calculated from configured percentage', () {
      // 15% standard commission on ₹300 items total = ₹45.00 (4500 paise)
      final comm15 = pricingEngine.calculateRestaurantCommission(
        itemsTotalMinor: 30000,
        commissionRateOverride: 0.15,
      );
      expect(comm15, equals(4500));

      // 20% commission on ₹1000 items total = ₹200.00 (20000 paise)
      final comm20 = pricingEngine.calculateRestaurantCommission(
        itemsTotalMinor: 100000,
        commissionRateOverride: 0.20,
      );
      expect(comm20, equals(20000));
    });

    test('7. Rider Earnings: Calculated independently from restaurant commission', () {
      // Base earning for <= 3.0 km = ₹32.00 (3200 paise)
      final baseRider = pricingEngine.calculateRiderEarnings(distanceKm: 2.0);
      expect(baseRider, equals(3200));

      // 6.0 km trip: 3.0 base (3200) + 3 extra km * 800 = 3200 + 2400 = 5600 paise (₹56.00)
      final longTripRider = pricingEngine.calculateRiderEarnings(distanceKm: 6.0);
      expect(longTripRider, equals(5600));
    });

    test('8. Integer Minor Units: Zero floating-point rounding errors', () {
      // Add multiple items with odd paise values (e.g. ₹33.33 * 3 = 9999 paise)
      final items = [
        const PricingCartItem(itemId: '1', name: 'Item A', priceMinor: 3333, quantity: 3),
        const PricingCartItem(itemId: '2', name: 'Item B', priceMinor: 1667, quantity: 2),
      ];
      final total = pricingEngine.calculateItemsTotal(items);
      // 3333 * 3 = 9999; 1667 * 2 = 3334; Total = 13333
      expect(total, equals(13333));
    });

    test('9. Immutable Order Snapshot: Stored with order and restorable', () async {
      final orderRes = await cloudFunctions.createOrder(
        restaurantId: 'rest_01',
        items: [
          {'itemId': 'item_1', 'name': 'Butter Chicken', 'priceMinor': 35000, 'quantity': 1},
        ],
        deliveryAddress: {'formattedAddress': 'Indiranagar 100ft Road, Bengaluru'},
        couponCode: 'WELCOME50',
      );

      expect(orderRes.isSuccess, isTrue);
      final order = orderRes.successOrNull!;

      expect(order['pricingSnapshot'], isNotNull);
      final snapshot = order['pricingSnapshot'] as Map<String, dynamic>;

      final restored = PricingCalculationResult.fromSnapshotMap(snapshot);
      expect(restored.itemsTotalMinor, equals(35000));
      expect(restored.discountMinor, equals(10000)); // Max ₹100
      expect(restored.grandTotalMinor, equals(order['grandTotalMinor']));
      expect(restored.restaurantCommissionMinor, equals(order['commissionMinor']));
      expect(restored.riderEarningMinor, equals(order['riderEarningMinor']));
    });
  });
}
