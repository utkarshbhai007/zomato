import 'dart:math';
import 'package:core/core.dart';
import 'package:models/models.dart';
import '../repositories/order_repository.dart';
import '../repositories/restaurant_repository.dart';
import '../repositories/notification_repository.dart';
import 'security_policy_service.dart';

abstract class CloudFunctionsService {
  Future<Result<Map<String, dynamic>, AppException>> createOrder({
    required String restaurantId,
    required List<Map<String, dynamic>> items,
    required Map<String, dynamic> deliveryAddress,
    String? couponCode,
    String? deliveryInstructions,
    String? paymentMethod,
  });

  Future<Result<Map<String, dynamic>, AppException>> createRazorpayOrder({
    required String orderId,
  });

  Future<Result<Map<String, dynamic>, AppException>> verifyRazorpayPayment({
    required String orderId,
    required String razorpayPaymentId,
    String? razorpayOrderId,
    String? razorpaySignature,
  });

  Future<Result<Map<String, dynamic>, AppException>> handleRazorpayWebhook({
    required String event,
    required Map<String, dynamic> payload,
  });

  Future<Result<Map<String, dynamic>, AppException>> applyCoupon({
    required String couponCode,
    required int subtotalMinor,
    String? restaurantId,
  });

  Future<Result<Map<String, dynamic>, AppException>> assignRider({
    required String orderId,
  });

  Future<Result<void, AppException>> sendOrderNotification({
    required String orderId,
    required String status,
    required String customerId,
    String? restaurantName,
    String? riderName,
  });

  Future<Result<Map<String, dynamic>, AppException>> updateOrderStatus({
    required String orderId,
    required OrderStatus nextStatus,
    String? cancellationReason,
    String? actorId,
  });

  Future<Result<Map<String, dynamic>, AppException>> updateRiderLocation({
    required String riderId,
    required double lat,
    required double lng,
    bool? isOnline,
  });

  Future<Result<Map<String, dynamic>, AppException>> calculatePayout({
    String? period,
  });

  Future<Result<int, AppException>> expirePendingOrders();

  Future<Result<int, AppException>> expireCoupons();

  Future<Result<int, AppException>> cleanupTokens();

  Future<Result<Map<String, dynamic>, AppException>> generateReports();

  Future<Result<Map<String, dynamic>, AppException>> moderateReview({
    required String reviewId,
    required String action, // 'approve', 'flag', 'reject'
    String? moderationNotes,
    required String adminId,
  });
}

class MockCloudFunctionsService implements CloudFunctionsService {
  final OrderRepository orderRepo;
  final RestaurantRepository restaurantRepo;
  final NotificationRepository notificationRepo;
  final SecurityPolicyService securityPolicyService;

  final Map<String, Map<String, dynamic>> _mockOrders = {};
  final Map<String, Map<String, dynamic>> _mockPayments = {};
  final Map<String, Map<String, dynamic>> _mockCoupons = {
    'WELCOME50': {
      'code': 'WELCOME50',
      'type': 'percentage',
      'value': 50,
      'minOrderValueMinor': 19900,
      'maxDiscountMinor': 10000,
      'isActive': true,
      'perUserLimit': 1,
    },
    'FEAST50': {
      'code': 'FEAST50',
      'type': 'percentage',
      'value': 50,
      'minOrderValueMinor': 29900,
      'maxDiscountMinor': 15000,
      'isActive': true,
      'perUserLimit': 3,
    },
    'FLAT100': {
      'code': 'FLAT100',
      'type': 'flat',
      'value': 10000,
      'minOrderValueMinor': 39900,
      'maxDiscountMinor': 10000,
      'isActive': true,
      'perUserLimit': 5,
    },
  };
  final Map<String, Map<String, dynamic>> _mockReviews = {};

  MockCloudFunctionsService({
    OrderRepository? orderRepo,
    RestaurantRepository? restaurantRepo,
    NotificationRepository? notificationRepo,
    SecurityPolicyService? securityPolicyService,
  })  : orderRepo = orderRepo ?? MockOrderRepository(),
        restaurantRepo = restaurantRepo ?? MockRestaurantRepository(),
        notificationRepo = notificationRepo ?? MockNotificationRepository(),
        securityPolicyService = securityPolicyService ?? SecurityPolicyService();

  @override
  Future<Result<Map<String, dynamic>, AppException>> createOrder({
    required String restaurantId,
    required List<Map<String, dynamic>> items,
    required Map<String, dynamic> deliveryAddress,
    String? couponCode,
    String? deliveryInstructions,
    String? paymentMethod,
  }) async {
    if (items.isEmpty) {
      return const Failure(ValidationException('Items array cannot be empty.'));
    }

    final engine = const PricingEngine();
    final pricingItems = items.map((it) {
      final addOnsRaw = it['selectedAddOns'] as List<dynamic>? ?? [];
      final addOns = addOnsRaw.map((a) => PricingAddOn(id: a.toString(), name: a.toString(), priceMinor: 2000)).toList();
      return PricingCartItem(
        itemId: it['itemId']?.toString() ?? 'item_1',
        name: it['name']?.toString() ?? 'Food Item',
        priceMinor: (it['priceMinor'] as int?) ?? 15000,
        quantity: (it['quantity'] as int?) ?? 1,
        addOns: addOns,
      );
    }).toList();

    PricingCoupon? coupon;
    if (couponCode != null && _mockCoupons.containsKey(couponCode.toUpperCase())) {
      final c = _mockCoupons[couponCode.toUpperCase()]!;
      coupon = PricingCoupon(
        code: c['code'] as String,
        type: c['type'] as String,
        value: c['value'] as int,
        minOrderValueMinor: (c['minOrderValueMinor'] as int?) ?? 0,
        maxDiscountMinor: (c['maxDiscountMinor'] as int?) ?? 0,
        isActive: c['isActive'] == true,
      );
    }

    final pricingResult = engine.calculateFullOrder(
      items: pricingItems,
      coupon: coupon,
      distanceKm: 2.5,
    );

    final orderId = 'ORD_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(1000)}';
    final orderData = {
      'id': orderId,
      'customerId': 'user_demo',
      'restaurantId': restaurantId,
      'restaurantName': 'Spice Junction Biryani',
      'items': items,
      'subtotalMinor': pricingResult.itemsTotalMinor,
      'discountMinor': pricingResult.discountMinor,
      'couponCode': couponCode,
      'deliveryFeeMinor': pricingResult.deliveryFeeMinor,
      'packagingFeeMinor': pricingResult.packagingFeeMinor,
      'platformFeeMinor': pricingResult.platformFeeMinor,
      'taxMinor': pricingResult.taxMinor,
      'grandTotalMinor': pricingResult.grandTotalMinor,
      'commissionMinor': pricingResult.restaurantCommissionMinor,
      'riderEarningMinor': pricingResult.riderEarningMinor,
      'pricingSnapshot': pricingResult.toSnapshotMap(),
      'status': 'placed',
      'paymentStatus': 'pending',
      'paymentMethod': paymentMethod ?? 'razorpay',
      'deliveryAddress': deliveryAddress,
      'deliveryOtp': '4291',
      'createdAt': DateTime.now().toIso8601String(),
    };

    _mockOrders[orderId] = orderData;
    return Success(orderData);
  }

  @override
  Future<Result<Map<String, dynamic>, AppException>> createRazorpayOrder({required String orderId}) async {
    final order = _mockOrders[orderId];
    if (order == null) {
      return const Failure(NotFoundException('Order not found.'));
    }
    final rzpId = 'rzp_order_${DateTime.now().millisecondsSinceEpoch}';
    order['razorpayOrderId'] = rzpId;
    return Success({
      'razorpayOrderId': rzpId,
      'amountMinor': order['grandTotalMinor'],
      'currency': 'INR',
      'keyId': 'rzp_test_mockKey123',
    });
  }

  @override
  Future<Result<Map<String, dynamic>, AppException>> verifyRazorpayPayment({
    required String orderId,
    required String razorpayPaymentId,
    String? razorpayOrderId,
    String? razorpaySignature,
  }) async {
    final order = _mockOrders[orderId];
    if (order == null) {
      return const Failure(NotFoundException('Order not found.'));
    }

    order['paymentStatus'] = 'paid';
    order['razorpayPaymentId'] = razorpayPaymentId;

    _mockPayments[orderId] = {
      'orderId': orderId,
      'provider': 'razorpay',
      'providerPaymentId': razorpayPaymentId,
      'status': 'paid',
      'amountMinor': order['grandTotalMinor'],
      'createdAt': DateTime.now().toIso8601String(),
    };

    return const Success({
      'success': true,
      'message': 'Payment verified successfully.',
      'paymentStatus': 'paid',
    });
  }

  @override
  Future<Result<Map<String, dynamic>, AppException>> handleRazorpayWebhook({
    required String event,
    required Map<String, dynamic> payload,
  }) async {
    if (event == 'payment.captured') {
      final payment = payload['payment']?['entity'];
      final orderId = payment?['notes']?['orderId'];
      if (orderId != null && _mockOrders.containsKey(orderId)) {
        _mockOrders[orderId]!['paymentStatus'] = 'paid';
        _mockOrders[orderId]!['razorpayPaymentId'] = payment['id'];
      }
    } else if (event == 'refund.processed') {
      final refund = payload['refund']?['entity'];
      final orderId = refund?['notes']?['orderId'];
      if (orderId != null && _mockOrders.containsKey(orderId)) {
        _mockOrders[orderId]!['paymentStatus'] = 'refunded';
      }
    }
    return const Success({'status': 'ok'});
  }

  @override
  Future<Result<Map<String, dynamic>, AppException>> applyCoupon({
    required String couponCode,
    required int subtotalMinor,
    String? restaurantId,
  }) async {
    final code = couponCode.toUpperCase();
    if (!_mockCoupons.containsKey(code)) {
      return const Failure(NotFoundException('Invalid coupon code.'));
    }

    final coupon = _mockCoupons[code]!;
    if (coupon['isActive'] != true) {
      return const Failure(ValidationException('Coupon is currently inactive.'));
    }

    final minOrder = coupon['minOrderValueMinor'] as int;
    if (subtotalMinor < minOrder) {
      return Failure(ValidationException('Minimum order value of ₹${(minOrder / 100).toStringAsFixed(2)} required.'));
    }

    int discountAmountMinor = 0;
    if (coupon['type'] == 'flat') {
      discountAmountMinor = min(coupon['value'] as int, subtotalMinor);
    } else {
      final raw = ((subtotalMinor * (coupon['value'] as int)) ~/ 100);
      final maxD = (coupon['maxDiscountMinor'] as int?) ?? 10000;
      discountAmountMinor = maxD > 0 ? min(raw, maxD) : raw;
    }

    return Success({
      'valid': true,
      'couponCode': code,
      'discountAmountMinor': discountAmountMinor,
      'discountPercentage': coupon['type'] == 'percentage' ? coupon['value'] : null,
    });
  }

  @override
  Future<Result<Map<String, dynamic>, AppException>> assignRider({required String orderId}) async {
    final order = _mockOrders[orderId];
    if (order == null) {
      return const Failure(NotFoundException('Order not found.'));
    }

    order['riderId'] = 'rider_01';
    order['riderName'] = 'Rohan Sharma';
    order['riderPhone'] = '+919876543211';
    order['riderVehicle'] = 'KA-01-EQ-9876';
    order['status'] = 'rider_assigned';

    final orderObj = OrderModel(
      id: orderId,
      customerId: order['customerId'] ?? 'user_demo',
      customerName: order['customerName'] ?? 'Customer',
      customerPhone: order['customerPhone'] ?? '+919876543210',
      restaurantId: order['restaurantId'] ?? 'rest_01',
      restaurantName: order['restaurantName'] ?? 'Spice Junction Biryani',
      items: const [],
      subtotalMinor: order['subtotalMinor'] ?? 0,
      discountMinor: 0,
      deliveryFeeMinor: 3500,
      taxMinor: 500,
      grandTotalMinor: order['grandTotalMinor'] ?? 0,
      commissionMinor: 1500,
      riderEarningMinor: 3200,
      status: OrderStatus.riderAssigned,
      paymentStatus: PaymentStatus.paid,
      paymentMethod: PaymentMethod.razorpay,
      deliveryAddress: const AddressModel(id: 'a1', userId: 'user_demo', label: 'Home', formattedAddress: 'Indiranagar', lat: 12.97, lng: 77.59),
      createdAt: DateTime.now(),
    );

    await notificationRepo.dispatchRiderAssignedNotification(
      order: orderObj,
      riderName: 'Rohan Sharma',
      riderPhone: '+919876543211',
      vehicleNumber: 'KA-01-EQ-9876',
    );

    return const Success({
      'assigned': true,
      'riderId': 'rider_01',
      'riderName': 'Rohan Sharma',
      'riderPhone': '+919876543211',
    });
  }

  @override
  Future<Result<void, AppException>> sendOrderNotification({
    required String orderId,
    required String status,
    required String customerId,
    String? restaurantName,
    String? riderName,
  }) async {
    final orderObj = OrderModel(
      id: orderId,
      customerId: customerId,
      customerName: 'Customer',
      customerPhone: '+919876543210',
      restaurantId: 'rest_01',
      restaurantName: restaurantName ?? 'Spice Junction Biryani',
      items: const [],
      subtotalMinor: 10000,
      discountMinor: 0,
      deliveryFeeMinor: 3500,
      taxMinor: 500,
      grandTotalMinor: 10000,
      commissionMinor: 1500,
      riderEarningMinor: 3200,
      status: OrderStatus.fromValue(status),
      paymentStatus: PaymentStatus.paid,
      paymentMethod: PaymentMethod.razorpay,
      deliveryAddress: const AddressModel(id: 'a1', userId: 'user_demo', label: 'Home', formattedAddress: 'Indiranagar', lat: 12.97, lng: 77.59),
      createdAt: DateTime.now(),
    );

    await notificationRepo.dispatchOrderStatusNotification(
      order: orderObj,
      status: OrderStatus.fromValue(status),
    );
    return const Success(null);
  }

  @override
  Future<Result<Map<String, dynamic>, AppException>> updateOrderStatus({
    required String orderId,
    required OrderStatus nextStatus,
    String? cancellationReason,
    String? actorId,
  }) async {
    final order = _mockOrders[orderId];
    if (order == null) {
      return const Failure(NotFoundException('Order not found.'));
    }

    final currentStatusStr = order['status'] as String? ?? 'placed';
    final currentStatus = OrderStatus.fromValue(currentStatusStr);

    if (!currentStatus.allowedNextStates.contains(nextStatus)) {
      return Failure(ValidationException('Invalid transition from "$currentStatusStr" to "${nextStatus.name}".'));
    }

    order['status'] = nextStatus.name;
    if (nextStatus == OrderStatus.cancelled) {
      order['cancellationReason'] = cancellationReason ?? 'Cancelled by user/system';
    }

    return Success({
      'success': true,
      'orderId': orderId,
      'newStatus': nextStatus.name,
    });
  }

  @override
  Future<Result<Map<String, dynamic>, AppException>> updateRiderLocation({
    required String riderId,
    required double lat,
    required double lng,
    bool? isOnline,
  }) async {
    if (lat < -90 || lat > 90 || lng < -180 || lng > 180) {
      return const Failure(ValidationException('Coordinates out of geographic range.'));
    }
    return Success({
      'success': true,
      'riderId': riderId,
      'updatedLat': lat,
      'updatedLng': lng,
      'isOnline': isOnline ?? true,
    });
  }

  @override
  Future<Result<Map<String, dynamic>, AppException>> calculatePayout({String? period}) async {
    return Success({
      'success': true,
      'payoutsCreated': 12,
      'totalSettledMinor': 3450000,
      'period': period ?? 'weekly',
    });
  }

  @override
  Future<Result<int, AppException>> expirePendingOrders() async {
    int expiredCount = 0;
    for (final order in _mockOrders.values) {
      if (order['status'] == 'placed') {
        order['status'] = 'cancelled';
        order['cancellationReason'] = 'Auto-cancelled: Restaurant did not accept within 5 minutes.';
        expiredCount++;
      }
    }
    return Success(expiredCount);
  }

  @override
  Future<Result<int, AppException>> expireCoupons() async {
    int expiredCount = 0;
    for (final c in _mockCoupons.values) {
      if (c['isActive'] == true) {
        c['isActive'] = false;
        expiredCount++;
      }
    }
    return Success(expiredCount);
  }

  @override
  Future<Result<int, AppException>> cleanupTokens() async {
    return const Success(42); // Cleaned up 42 stale tokens
  }

  @override
  Future<Result<Map<String, dynamic>, AppException>> generateReports() async {
    return Success({
      'totalOrders': 150,
      'gmvMinor': 9850000,
      'commissionRevenueMinor': 1477500,
      'deliveredCount': 142,
      'cancelledCount': 8,
      'fulfillmentRatePercentage': 95,
      'generatedAt': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<Result<Map<String, dynamic>, AppException>> moderateReview({
    required String reviewId,
    required String action,
    String? moderationNotes,
    required String adminId,
  }) async {
    _mockReviews[reviewId] = {
      'reviewId': reviewId,
      'moderationStatus': action,
      'moderationNotes': moderationNotes,
      'moderatedBy': adminId,
      'moderatedAt': DateTime.now().toIso8601String(),
    };

    securityPolicyService.logPrivilegedAdminAction(
      actorId: adminId,
      actorRole: UserRole.admin,
      action: 'MODERATE_REVIEW_${action.toUpperCase()}',
      resourceType: 'review',
      resourceId: reviewId,
      afterState: {'moderationStatus': action, 'moderationNotes': moderationNotes},
    );

    return Success({
      'success': true,
      'reviewId': reviewId,
      'moderationStatus': action,
    });
  }
}
