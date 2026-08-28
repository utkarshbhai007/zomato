import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:firebase/firebase.dart';

void main() {
  group('PRD Section 17: Cloud Functions Engine Tests (All 15 Functions)', () {
    late CloudFunctionsService cloudFunctions;

    setUp(() {
      cloudFunctions = MockCloudFunctionsService();
    });

    test('1. createOrder: Validates cart, applies coupon, calculates tax and creates order', () async {
      final res = await cloudFunctions.createOrder(
        restaurantId: 'rest_01',
        items: [
          {'itemId': 'item_biryani', 'name': 'Chicken Biryani', 'priceMinor': 32000, 'quantity': 2},
        ],
        deliveryAddress: {'formattedAddress': 'Indiranagar 100ft Road, Bengaluru', 'lat': 12.97, 'lng': 77.59},
        couponCode: 'WELCOME50',
        paymentMethod: 'razorpay',
      );

      expect(res.isSuccess, isTrue);
      final order = res.successOrNull!;
      expect(order['orderId'] != null || order['id'] != null, isTrue);
      expect(order['subtotalMinor'], equals(64000));
      expect(order['discountMinor'], equals(10000)); // Max ₹100 discount
      expect(order['status'], equals('placed'));
    });

    test('2. createRazorpayOrder: Creates server-side payment order', () async {
      final orderRes = await cloudFunctions.createOrder(
        restaurantId: 'rest_01',
        items: [
          {'itemId': 'item_1', 'priceMinor': 25000, 'quantity': 1},
        ],
        deliveryAddress: {'formattedAddress': 'Koramangala, Bengaluru'},
      );

      final orderId = orderRes.successOrNull!['id'] as String;
      final rzpRes = await cloudFunctions.createRazorpayOrder(orderId: orderId);

      expect(rzpRes.isSuccess, isTrue);
      final rzpData = rzpRes.successOrNull!;
      expect(rzpData['razorpayOrderId'], startsWith('rzp_order_'));
      expect(rzpData['currency'], equals('INR'));
    });

    test('3. verifyRazorpayPayment: Validates signature and marks order paid', () async {
      final orderRes = await cloudFunctions.createOrder(
        restaurantId: 'rest_01',
        items: [
          {'itemId': 'item_1', 'priceMinor': 20000, 'quantity': 1},
        ],
        deliveryAddress: {'formattedAddress': 'HSR Layout, Bengaluru'},
      );

      final orderId = orderRes.successOrNull!['id'] as String;
      final verifyRes = await cloudFunctions.verifyRazorpayPayment(
        orderId: orderId,
        razorpayPaymentId: 'pay_test_9921',
        razorpayOrderId: 'rzp_order_9921',
        razorpaySignature: 'sig_valid_hash',
      );

      expect(verifyRes.isSuccess, isTrue);
      expect(verifyRes.successOrNull!['paymentStatus'], equals('paid'));
    });

    test('4. handleRazorpayWebhook: Processes payment and refund events', () async {
      final orderRes = await cloudFunctions.createOrder(
        restaurantId: 'rest_01',
        items: [
          {'itemId': 'item_1', 'priceMinor': 20000, 'quantity': 1},
        ],
        deliveryAddress: {'formattedAddress': 'HSR Layout, Bengaluru'},
      );

      final orderId = orderRes.successOrNull!['id'] as String;

      final webhookRes = await cloudFunctions.handleRazorpayWebhook(
        event: 'payment.captured',
        payload: {
          'payment': {
            'entity': {
              'id': 'pay_webhook_123',
              'notes': {'orderId': orderId},
            },
          },
        },
      );

      expect(webhookRes.isSuccess, isTrue);
    });

    test('5. applyCoupon: Validates coupon MOV, limits and calculates discount', () async {
      // Valid percentage coupon
      final validRes = await cloudFunctions.applyCoupon(
        couponCode: 'FEAST50',
        subtotalMinor: 40000,
      );
      expect(validRes.isSuccess, isTrue);
      expect(validRes.successOrNull!['discountAmountMinor'], equals(15000)); // Max ₹150

      // Below MOV -> Error
      final belowMovRes = await cloudFunctions.applyCoupon(
        couponCode: 'FEAST50',
        subtotalMinor: 10000, // Below ₹299 MOV
      );
      expect(belowMovRes.isFailure, isTrue);

      // Unknown coupon -> Error
      final invalidCodeRes = await cloudFunctions.applyCoupon(
        couponCode: 'NON_EXISTENT',
        subtotalMinor: 50000,
      );
      expect(invalidCodeRes.isFailure, isTrue);
    });

    test('6. assignRider: Assigns available fleet courier and dispatches alerts', () async {
      final orderRes = await cloudFunctions.createOrder(
        restaurantId: 'rest_01',
        items: [
          {'itemId': 'item_1', 'priceMinor': 20000, 'quantity': 1},
        ],
        deliveryAddress: {'formattedAddress': 'Whitefield, Bengaluru'},
      );

      final orderId = orderRes.successOrNull!['id'] as String;
      final assignRes = await cloudFunctions.assignRider(orderId: orderId);

      expect(assignRes.isSuccess, isTrue);
      expect(assignRes.successOrNull!['assigned'], isTrue);
      expect(assignRes.successOrNull!['riderId'], equals('rider_01'));
    });

    test('7. sendOrderNotification: Dispatches role-targeted notifications', () async {
      final notifRes = await cloudFunctions.sendOrderNotification(
        orderId: 'ORD_9912',
        status: 'accepted',
        customerId: 'user_cust_01',
        restaurantName: 'Spice Junction Biryani',
      );
      expect(notifRes.isSuccess, isTrue);
    });

    test('8. updateOrderStatus: Validates state machine transition & rejects illegal jumps', () async {
      final orderRes = await cloudFunctions.createOrder(
        restaurantId: 'rest_01',
        items: [
          {'itemId': 'item_1', 'priceMinor': 20000, 'quantity': 1},
        ],
        deliveryAddress: {'formattedAddress': 'Indiranagar, Bengaluru'},
      );

      final orderId = orderRes.successOrNull!['id'] as String;

      // Legal transition: placed -> accepted
      final step1 = await cloudFunctions.updateOrderStatus(
        orderId: orderId,
        nextStatus: OrderStatus.accepted,
      );
      expect(step1.isSuccess, isTrue);
      expect(step1.successOrNull!['newStatus'], equals('accepted'));

      // Illegal transition: accepted -> delivered (must go through preparing, ready, on_the_way)
      final illegalStep = await cloudFunctions.updateOrderStatus(
        orderId: orderId,
        nextStatus: OrderStatus.delivered,
      );
      expect(illegalStep.isFailure, isTrue);
    });

    test('9. updateRiderLocation: Validates telematics coordinates within geofence', () async {
      // Valid coordinates
      final validRes = await cloudFunctions.updateRiderLocation(
        riderId: 'rider_01',
        lat: 12.9716,
        lng: 77.5946,
        isOnline: true,
      );
      expect(validRes.isSuccess, isTrue);

      // Out of range coordinates
      final invalidRes = await cloudFunctions.updateRiderLocation(
        riderId: 'rider_01',
        lat: 150.0, // Exceeds latitude range
        lng: 77.5946,
      );
      expect(invalidRes.isFailure, isTrue);
    });

    test('10. calculatePayout: Generates automated settlement entries', () async {
      final payoutRes = await cloudFunctions.calculatePayout(period: 'weekly');
      expect(payoutRes.isSuccess, isTrue);
      expect(payoutRes.successOrNull!['payoutsCreated'], isNonZero);
    });

    test('11. expirePendingOrders: Auto-cancels unaccepted orders', () async {
      // Create a pending order
      await cloudFunctions.createOrder(
        restaurantId: 'rest_01',
        items: [
          {'itemId': 'item_1', 'priceMinor': 20000, 'quantity': 1},
        ],
        deliveryAddress: {'formattedAddress': 'Indiranagar, Bengaluru'},
      );

      final expireRes = await cloudFunctions.expirePendingOrders();
      expect(expireRes.isSuccess, isTrue);
      expect(expireRes.successOrNull!, greaterThanOrEqualTo(1));
    });

    test('12. expireCoupons: Deactivates expired promotional campaigns', () async {
      final expireRes = await cloudFunctions.expireCoupons();
      expect(expireRes.isSuccess, isTrue);
      expect(expireRes.successOrNull!, greaterThanOrEqualTo(1));
    });

    test('13. cleanupTokens: Removes stale FCM tokens', () async {
      final cleanupRes = await cloudFunctions.cleanupTokens();
      expect(cleanupRes.isSuccess, isTrue);
      expect(cleanupRes.successOrNull!, equals(42));
    });

    test('14. generateReports: Aggregates operational and financial KPIs', () async {
      final reportRes = await cloudFunctions.generateReports();
      expect(reportRes.isSuccess, isTrue);
      final report = reportRes.successOrNull!;
      expect(report['totalOrders'], equals(150));
      expect(report['fulfillmentRatePercentage'], equals(95));
    });

    test('15. moderateReview: Admin moderation workflow with audit logging', () async {
      final modRes = await cloudFunctions.moderateReview(
        reviewId: 'rev_9912',
        action: 'flag',
        moderationNotes: 'Contains inappropriate profanity',
        adminId: 'admin_01',
      );
      expect(modRes.isSuccess, isTrue);
      expect(modRes.successOrNull!['moderationStatus'], equals('flag'));
    });
  });
}
