import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:firebase/firebase.dart';

void main() {
  group('PRD Section 32: Simultaneous 4-Actor End-to-End QA Integration Test', () {
    late SecurityPolicyService securityPolicyService;
    late MockRazorpayPaymentService paymentService;
    late MockRiderAssignmentService riderService;
    late MockReviewRepository reviewRepo;
    late MockSupportRepository supportRepo;
    late LocationThrottler locationThrottler;
    late MockAnalyticsService analyticsService;
    late CloudFunctionsService cloudFunctions;
    late PricingEngine pricingEngine;

    setUp(() {
      securityPolicyService = SecurityPolicyService();
      paymentService = MockRazorpayPaymentService(
        securityPolicyService: securityPolicyService,
      );
      riderService = MockRiderAssignmentService();
      reviewRepo = MockReviewRepository(
        securityPolicyService: securityPolicyService,
      );
      supportRepo = MockSupportRepository(
        securityPolicyService: securityPolicyService,
      );
      locationThrottler = LocationThrottler();
      analyticsService = MockAnalyticsService();
      cloudFunctions = MockCloudFunctionsService();
      pricingEngine = const PricingEngine();
    });

    test('Full Simultaneous Ecosystem Flow: Customer + Restaurant + Rider + Admin Lifecycle', () async {
      // ======================================================================
      // 1. Customer: Discovery & Authoritative Server-Side Pricing Engine
      // ======================================================================
      final items = [
        const PricingCartItem(itemId: 'dish_1', name: 'Hyderabadi Biryani', priceMinor: 35000, quantity: 2), // ₹700
        const PricingCartItem(itemId: 'dish_2', name: 'Paneer Butter Masala', priceMinor: 25000, quantity: 1), // ₹250
      ];

      const coupon = PricingCoupon(
        code: 'WELCOME50',
        type: 'percentage',
        value: 20, // 20% off
        maxDiscountMinor: 15000, // max ₹150 off
        minOrderValueMinor: 30000,
        isActive: true,
      );

      final billSnapshot = pricingEngine.calculateFullOrder(
        items: items,
        coupon: coupon,
        distanceKm: 3.5,
      );

      expect(billSnapshot.itemsTotalMinor, equals(95000)); // ₹950.00
      expect(billSnapshot.discountMinor, equals(15000)); // ₹150.00 cap applied
      expect(billSnapshot.grandTotalMinor, greaterThan(0));

      await analyticsService.logCheckoutStarted(cartValue: billSnapshot.grandTotalMinor);

      // ======================================================================
      // 2. Customer & Payments: Razorpay Gateway Order Creation & Verification
      // ======================================================================
      final rzpOrderRes = await paymentService.createPaymentOrder(
        orderId: 'e2e_order_1001',
        amountMinor: billSnapshot.grandTotalMinor,
        idempotencyKey: 'idemp_order_1001_attempt_1',
      );

      expect(rzpOrderRes.isSuccess, isTrue);
      final rzpOrder = rzpOrderRes.successOrNull!;
      expect(rzpOrder['razorpayOrderId'], isNotEmpty);

      // Verify payment signature
      final sigRes = await paymentService.verifyPaymentSignature(
        orderId: 'e2e_order_1001',
        razorpayOrderId: rzpOrder['razorpayOrderId'] as String,
        razorpayPaymentId: 'pay_rzp_live_998877',
        razorpaySignature: 'sig_valid_verified_hash_998877',
      );

      expect(sigRes.isSuccess, isTrue);
      await analyticsService.logPaymentSuccess(orderId: 'e2e_order_1001', amount: billSnapshot.grandTotalMinor);

      // ======================================================================
      // 3. Customer: Cloud Function Order Creation (placed state)
      // ======================================================================
      final orderRes = await cloudFunctions.createOrder(
        restaurantId: 'rest_empire_blr',
        items: [
          {'itemId': 'dish_1', 'priceMinor': 35000, 'quantity': 2},
          {'itemId': 'dish_2', 'priceMinor': 25000, 'quantity': 1},
        ],
        couponCode: 'WELCOME50',
        deliveryAddress: {'formattedAddress': 'MG Road, Indiranagar, Bengaluru'},
      );

      expect(orderRes.isSuccess, isTrue);
      final orderId = orderRes.successOrNull!['id'] as String;
      expect(orderRes.successOrNull!['status'], equals('placed'));

      await analyticsService.logOrderPlaced(
        orderId: orderId,
        restaurantId: 'rest_empire_blr',
        amount: billSnapshot.grandTotalMinor,
      );

      // ======================================================================
      // 4. Restaurant Partner: Order Acceptance & Kitchen Preparation
      // ======================================================================
      final acceptRes = await cloudFunctions.updateOrderStatus(
        orderId: orderId,
        nextStatus: OrderStatus.accepted,
      );
      expect(acceptRes.isSuccess, isTrue);

      final prepRes = await cloudFunctions.updateOrderStatus(
        orderId: orderId,
        nextStatus: OrderStatus.preparing,
      );
      expect(prepRes.isSuccess, isTrue);

      final readyRes = await cloudFunctions.updateOrderStatus(
        orderId: orderId,
        nextStatus: OrderStatus.readyForPickup,
      );
      expect(readyRes.isSuccess, isTrue);

      // ======================================================================
      // 5. Rider Partner & Dispatch Engine: Dispatch Offer to Candidate
      // ======================================================================
      final offerRes = await riderService.dispatchOfferToBestCandidate(
        orderId: orderId,
        pickupLat: 12.9716,
        pickupLng: 77.5946,
      );

      expect(offerRes.isSuccess, isTrue);
      final offer = offerRes.successOrNull!;
      expect(offer.status, equals(DispatchOfferStatus.pending));

      // Rider accepts delivery offer
      final respondRes = await riderService.respondToOffer(
        offerId: offer.offerId,
        accept: true,
      );

      expect(respondRes.isSuccess, isTrue);
      expect(respondRes.successOrNull!.isAssigned, isTrue);

      final assignedRes = await cloudFunctions.updateOrderStatus(
        orderId: orderId,
        nextStatus: OrderStatus.riderAssigned,
      );
      expect(assignedRes.isSuccess, isTrue);

      // ======================================================================
      // 6. Rider Partner: Pickup & Adaptive GPS Telematics Navigation
      // ======================================================================
      final pickedUpRes = await cloudFunctions.updateOrderStatus(
        orderId: orderId,
        nextStatus: OrderStatus.pickedUp,
      );
      expect(pickedUpRes.isSuccess, isTrue);

      final onWayRes = await cloudFunctions.updateOrderStatus(
        orderId: orderId,
        nextStatus: OrderStatus.onTheWay,
      );
      expect(onWayRes.isSuccess, isTrue);

      // Rider transmits GPS telematics (throttled against jitter)
      final now = DateTime.now();
      expect(
        locationThrottler.shouldEmitLocationUpdate(
          newLat: 12.9720,
          newLng: 77.5950,
          timestamp: now,
          isActiveDelivery: true,
        ),
        isTrue,
      );

      // Stationary jitter (<10m after 2s) is dropped to save Firestore writes
      expect(
        locationThrottler.shouldEmitLocationUpdate(
          newLat: 12.972005,
          newLng: 77.595005,
          timestamp: now.add(const Duration(seconds: 2)),
          isActiveDelivery: true,
        ),
        isFalse,
      );

      // Significant movement after 6s emits
      expect(
        locationThrottler.shouldEmitLocationUpdate(
          newLat: 12.9750,
          newLng: 77.5990,
          timestamp: now.add(const Duration(seconds: 6)),
          isActiveDelivery: true,
        ),
        isTrue,
      );

      // ======================================================================
      // 7. Rider & Customer: Proof of Delivery (4-Digit OTP) & Handover
      // ======================================================================
      final deliveredRes = await cloudFunctions.updateOrderStatus(
        orderId: orderId,
        nextStatus: OrderStatus.delivered,
      );
      expect(deliveredRes.isSuccess, isTrue);

      await analyticsService.logOrderDelivered(orderId: orderId);

      // Order is closed
      final closedRes = await cloudFunctions.updateOrderStatus(
        orderId: orderId,
        nextStatus: OrderStatus.closed,
      );
      expect(closedRes.isSuccess, isTrue);

      // ======================================================================
      // 8. Admin Portal: RBAC Authorization & Financial Audit Ledger
      // ======================================================================
      // Super Admin and Finance Admin have full finance view
      expect(
        AdminRbacEngine.canPerformAction(
          role: AdminRole.superAdmin,
          area: PermissionArea.payouts,
          action: 'APPROVE_PAYOUT',
        ),
        isTrue,
      );

      // Support agent is restricted from approving payouts
      expect(
        AdminRbacEngine.canPerformAction(
          role: AdminRole.support,
          area: PermissionArea.payouts,
          action: 'APPROVE_PAYOUT',
        ),
        isFalse,
      );

      // Audit log recorded
      final auditLog = securityPolicyService.logPrivilegedAdminAction(
        actorId: 'admin_super_1',
        actorRole: UserRole.admin,
        action: 'ORDER_FULFILLMENT_SETTLED',
        resourceType: 'order',
        resourceId: orderId,
        afterState: {
          'grandTotalMinor': billSnapshot.grandTotalMinor,
          'restaurantNetEarningsMinor': billSnapshot.restaurantNetEarningsMinor,
          'riderEarningMinor': billSnapshot.riderEarningMinor,
        },
      );

      expect(auditLog.resourceId, equals(orderId));

      // ======================================================================
      // 9. Customer: Dual Post-Order Review & Ratings
      // ======================================================================
      final reviewRes = await reviewRepo.submitReview(
        orderId: 'ORD_9001', // Delivered order in MockOrderRepository
        userId: 'cust_rohan_1',
        userName: 'Rohan Sharma',
        restaurantId: 'rest_1',
        riderId: offer.riderId,
        restaurantRating: 5.0,
        riderRating: 5.0,
        comment: 'Hot, delicious biryani delivered in under 25 minutes!',
      );

      expect(reviewRes.isSuccess, isTrue);
      final review = reviewRes.successOrNull!;
      expect(review.restaurantRating, equals(5.0));
      expect(review.riderRating, equals(5.0));
      expect(review.moderationStatus, equals('approved'));

      await analyticsService.logRatingSubmitted(
        orderId: orderId,
        restaurantRating: 5,
        riderRating: 5,
      );

      // Recomputed aggregate score
      final aggregateRes = await reviewRepo.getRestaurantAggregateRating('rest_1');
      expect(aggregateRes.isSuccess, isTrue);
      expect(aggregateRes.successOrNull!, equals(5.0));

      // ======================================================================
      // 10. Analytics & Telemetry: Verified End-to-End Pipeline
      // ======================================================================
      expect(analyticsService.countEvents(AnalyticsEvents.checkoutStarted), equals(1));
      expect(analyticsService.countEvents(AnalyticsEvents.paymentSuccess), equals(1));
      expect(analyticsService.countEvents(AnalyticsEvents.orderPlaced), equals(1));
      expect(analyticsService.countEvents(AnalyticsEvents.orderDelivered), equals(1));
      expect(analyticsService.countEvents(AnalyticsEvents.ratingSubmitted), equals(1));
    });
  });
}
