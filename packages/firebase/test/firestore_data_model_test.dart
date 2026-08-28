import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:firebase/firebase.dart';

void main() {
  group('PRD Section 15: Firestore Data Model Architecture Tests (22 Collections)', () {
    test('1. users collection: UserModel serialization & schema validation', () {
      final user = UserModel(
        uid: 'user_u1',
        role: UserRole.customer,
        name: 'Utkarsh Anand',
        phone: '+919876543210',
        email: 'utkarsh@example.com',
        createdAt: DateTime.now(),
      );
      final json = user.toJson();
      final errors = FirestoreSchemaValidator.validateDocument(AppConstants.collectionUsers, json);
      expect(errors, isEmpty);

      final deserialized = UserModel.fromJson(json);
      expect(deserialized.uid, equals(user.uid));
      expect(deserialized.role, equals(user.role));
      expect(deserialized.name, equals(user.name));
    });

    test('2. addresses collection: AddressModel serialization & schema validation', () {
      const address = AddressModel(
        id: 'addr_1',
        userId: 'user_u1',
        label: 'Home',
        lat: 12.9716,
        lng: 77.5946,
        formattedAddress: 'Indiranagar 100ft Road, Bengaluru',
        isDefault: true,
      );
      final json = address.toJson();
      final errors = FirestoreSchemaValidator.validateDocument(AppConstants.collectionAddresses, json);
      expect(errors, isEmpty);

      final deserialized = AddressModel.fromJson(json);
      expect(deserialized.id, equals(address.id));
      expect(deserialized.formattedAddress, equals(address.formattedAddress));
    });

    test('3. restaurants collection: RestaurantModel serialization & schema validation', () {
      const restaurant = RestaurantModel(
        id: 'rest_1',
        ownerId: 'owner_1',
        name: 'Spice Junction Biryani',
        description: 'Authentic dum biryani',
        cuisines: ['Biryani', 'Mughlai'],
        lat: 12.9716,
        lng: 77.5946,
        address: '100ft Road, Indiranagar, Bengaluru',
        status: RestaurantStatus.approved,
        openingTime: '08:00',
        closingTime: '23:30',
        rating: 4.8,
        fssaiLicense: '11223344556677',
      );
      final json = restaurant.toJson();
      final errors = FirestoreSchemaValidator.validateDocument(AppConstants.collectionRestaurants, json);
      expect(errors, isEmpty);

      final deserialized = RestaurantModel.fromJson(json);
      expect(deserialized.id, equals(restaurant.id));
      expect(deserialized.fssaiLicense, equals(restaurant.fssaiLicense));
    });

    test('4. restaurant_staff collection: RestaurantStaffModel serialization & schema validation', () {
      final staff = RestaurantStaffModel(
        id: 'staff_1',
        restaurantId: 'rest_1',
        uid: 'user_staff_01',
        name: 'Sunil Kumar',
        phone: '+919876543220',
        role: StaffRole.chef,
        status: StaffStatus.active,
        permissions: ['view_orders', 'update_kitchen_status'],
        createdAt: DateTime.now(),
      );
      final json = staff.toJson();
      final errors = FirestoreSchemaValidator.validateDocument(AppConstants.collectionRestaurantStaff, json);
      expect(errors, isEmpty);

      final deserialized = RestaurantStaffModel.fromJson(json);
      expect(deserialized.id, equals(staff.id));
      expect(deserialized.role, equals(StaffRole.chef));
    });

    test('5. menu_categories collection: CategoryModel serialization & schema validation', () {
      final category = CategoryModel(
        id: 'cat_biryani',
        restaurantId: 'rest_1',
        name: 'Biryani Pots',
        sortOrder: 1,
        isActive: true,
      );
      final json = category.toJson();
      final errors = FirestoreSchemaValidator.validateDocument(AppConstants.collectionMenuCategories, json);
      expect(errors, isEmpty);

      final deserialized = CategoryModel.fromJson(json);
      expect(deserialized.id, equals(category.id));
      expect(deserialized.name, equals('Biryani Pots'));
    });

    test('6. menu_items collection: MenuItemModel serialization & schema validation', () {
      const item = MenuItemModel(
        id: 'item_1',
        restaurantId: 'rest_1',
        categoryId: 'cat_biryani',
        name: 'Chicken Dum Biryani',
        description: 'Freshly cooked aromatic biryani',
        priceMinor: 32000,
        isVeg: false,
        isAvailable: true,
        isBestseller: true,
      );
      final json = item.toJson();
      final errors = FirestoreSchemaValidator.validateDocument(AppConstants.collectionMenuItems, json);
      expect(errors, isEmpty);

      final deserialized = MenuItemModel.fromJson(json);
      expect(deserialized.id, equals(item.id));
      expect(deserialized.priceMinor, equals(32000));
    });

    test('7. riders collection: RiderModel serialization & schema validation', () {
      const rider = RiderModel(
        uid: 'rider_01',
        name: 'Rohan Sharma',
        phone: '+919876543211',
        vehicleType: 'EV Scooter',
        vehicleNumber: 'KA-01-EQ-9876',
        licenseNumber: 'DL-KA-2022-0098',
        status: RiderStatus.approved,
        isOnline: true,
        currentLat: 12.9716,
        currentLng: 77.5946,
        rating: 4.9,
      );
      final json = rider.toJson();
      final errors = FirestoreSchemaValidator.validateDocument(AppConstants.collectionRiders, json);
      expect(errors, isEmpty);

      final deserialized = RiderModel.fromJson(json);
      expect(deserialized.uid, equals(rider.uid));
      expect(deserialized.vehicleNumber, equals('KA-01-EQ-9876'));
    });

    test('8. orders collection: OrderModel serialization & schema validation', () {
      final order = OrderModel(
        id: 'ORD_9901',
        customerId: 'user_u1',
        customerName: 'Utkarsh Anand',
        customerPhone: '+919876543210',
        restaurantId: 'rest_1',
        restaurantName: 'Spice Junction Biryani',
        items: const [
          CartItemModel(
            item: MenuItemModel(id: 'm1', restaurantId: 'rest_1', categoryId: 'Biryani', name: 'Dum Biryani', description: 'Fresh', priceMinor: 32000, isVeg: false),
            quantity: 2,
          ),
        ],
        subtotalMinor: 64000,
        discountMinor: 0,
        deliveryFeeMinor: 3500,
        taxMinor: 3200,
        grandTotalMinor: 70700,
        commissionMinor: 9600,
        riderEarningMinor: 6500,
        status: OrderStatus.placed,
        paymentStatus: PaymentStatus.paid,
        paymentMethod: PaymentMethod.razorpay,
        deliveryAddress: const AddressModel(id: 'a1', userId: 'user_u1', label: 'Home', formattedAddress: 'Indiranagar, Bengaluru', lat: 12.97, lng: 77.59),
        createdAt: DateTime.now(),
      );
      final json = order.toJson();
      final errors = FirestoreSchemaValidator.validateDocument(AppConstants.collectionOrders, json);
      expect(errors, isEmpty);

      final deserialized = OrderModel.fromJson(json);
      expect(deserialized.id, equals(order.id));
      expect(deserialized.grandTotalMinor, equals(70700));
    });

    test('9. order_events collection: OrderEventModel serialization & schema validation', () {
      final event = OrderEventModel(
        id: 'event_1',
        orderId: 'ORD_9901',
        eventType: 'ORDER_ACCEPTED',
        actorId: 'owner_1',
        actorRole: UserRole.restaurantOwner,
        statusBefore: OrderStatus.placed,
        statusAfter: OrderStatus.accepted,
        metadata: {'kitchenPrepTimeMins': 25},
        timestamp: DateTime.now(),
      );
      final json = event.toJson();
      final errors = FirestoreSchemaValidator.validateDocument(AppConstants.collectionOrderEvents, json);
      expect(errors, isEmpty);

      final deserialized = OrderEventModel.fromJson(json);
      expect(deserialized.id, equals(event.id));
      expect(deserialized.eventType, equals('ORDER_ACCEPTED'));
    });

    test('10. carts collection: CartModel serialization & schema validation', () {
      final cart = CartModel(
        userId: 'user_u1',
        restaurantId: 'rest_1',
        items: const [
          CartItemModel(
            item: MenuItemModel(id: 'm1', restaurantId: 'rest_1', categoryId: 'Biryani', name: 'Dum Biryani', description: 'Fresh', priceMinor: 32000, isVeg: false),
            quantity: 1,
          ),
        ],
        couponCode: 'WELCOME50',
        updatedAt: DateTime.now(),
      );
      final json = cart.toJson();
      final errors = FirestoreSchemaValidator.validateDocument(AppConstants.collectionCarts, json);
      expect(errors, isEmpty);

      final deserialized = CartModel.fromJson(json);
      expect(deserialized.restaurantId, equals(cart.restaurantId));
      expect(deserialized.couponCode, equals('WELCOME50'));
    });

    test('11. payments collection: PaymentRecordModel serialization & schema validation', () {
      final payment = PaymentRecordModel(
        id: 'pay_1',
        orderId: 'ORD_9901',
        customerId: 'user_u1',
        provider: 'razorpay',
        providerOrderId: 'order_rzp_123',
        providerPaymentId: 'pay_rzp_456',
        providerSignature: 'sig_abc789',
        status: PaymentStatus.paid,
        amountMinor: 70700,
        currency: 'INR',
        method: 'upi',
        createdAt: DateTime.now(),
      );
      final json = payment.toJson();
      final errors = FirestoreSchemaValidator.validateDocument(AppConstants.collectionPayments, json);
      expect(errors, isEmpty);

      final deserialized = PaymentRecordModel.fromJson(json);
      expect(deserialized.id, equals(payment.id));
      expect(deserialized.providerOrderId, equals('order_rzp_123'));
    });

    test('12. coupons collection: CouponModel serialization & schema validation', () {
      final coupon = CouponModel(
        id: 'coup_1',
        code: 'WELCOME50',
        type: CouponType.percentage,
        value: 50,
        minOrderValueMinor: 19900,
        maxDiscountMinor: 10000,
        validFrom: DateTime.now().subtract(const Duration(days: 1)),
        validUntil: DateTime.now().add(const Duration(days: 30)),
        isActive: true,
      );
      final json = coupon.toJson();
      final errors = FirestoreSchemaValidator.validateDocument(AppConstants.collectionCoupons, json);
      expect(errors, isEmpty);

      final deserialized = CouponModel.fromJson(json);
      expect(deserialized.code, equals('WELCOME50'));
      expect(deserialized.value, equals(50));
    });

    test('13. coupon_redemptions collection: CouponRedemptionModel serialization & schema validation', () {
      final redemption = CouponRedemptionModel(
        id: 'redempt_1',
        couponId: 'coup_1',
        couponCode: 'WELCOME50',
        userId: 'user_u1',
        orderId: 'ORD_9901',
        discountAmountMinor: 10000,
        orderSubtotalMinor: 64000,
        redeemedAt: DateTime.now(),
      );
      final json = redemption.toJson();
      final errors = FirestoreSchemaValidator.validateDocument(AppConstants.collectionCouponRedemptions, json);
      expect(errors, isEmpty);

      final deserialized = CouponRedemptionModel.fromJson(json);
      expect(deserialized.id, equals(redemption.id));
      expect(deserialized.discountAmountMinor, equals(10000));
    });

    test('14. reviews collection: ReviewModel serialization & schema validation', () {
      final review = ReviewModel(
        id: 'rev_1',
        orderId: 'ORD_9901',
        restaurantId: 'rest_1',
        riderId: 'rider_01',
        userId: 'user_u1',
        userName: 'Utkarsh Anand',
        restaurantRating: 5.0,
        riderRating: 5.0,
        comment: 'Delicious hot biryani and super fast delivery!',
        createdAt: DateTime.now(),
      );
      final json = review.toJson();
      final errors = FirestoreSchemaValidator.validateDocument(AppConstants.collectionReviews, json);
      expect(errors, isEmpty);

      final deserialized = ReviewModel.fromJson(json);
      expect(deserialized.id, equals(review.id));
      expect(deserialized.restaurantRating, equals(5.0));
    });

    test('15. payouts collection: PayoutRecordModel serialization & schema validation', () {
      final payout = PayoutRecordModel(
        id: 'payout_1',
        recipientType: PayoutRecipientType.restaurant,
        recipientId: 'rest_1',
        recipientName: 'Spice Junction Biryani',
        amountMinor: 1250000,
        status: PayoutStatus.processed,
        periodStart: DateTime.now().subtract(const Duration(days: 7)),
        periodEnd: DateTime.now(),
        orderCount: 45,
        grossEarningsMinor: 1470000,
        commissionDeductedMinor: 220000,
        utrReference: 'UTR_HDFC_992188',
        bankAccountMasked: 'HDFC Bank (•••• 8912)',
        createdAt: DateTime.now(),
      );
      final json = payout.toJson();
      final errors = FirestoreSchemaValidator.validateDocument(AppConstants.collectionPayouts, json);
      expect(errors, isEmpty);

      final deserialized = PayoutRecordModel.fromJson(json);
      expect(deserialized.id, equals(payout.id));
      expect(deserialized.utrReference, equals('UTR_HDFC_992188'));
    });

    test('16. support_tickets collection: SupportTicketModel serialization & schema validation', () {
      final ticket = SupportTicketModel(
        id: 'tck_1',
        createdBy: 'user_u1',
        role: UserRole.customer,
        orderId: 'ORD_9901',
        subject: 'Missing item in order',
        description: 'Drink was not delivered',
        status: 'open',
        priority: 'high',
        createdAt: DateTime.now(),
      );
      final json = ticket.toJson();
      final errors = FirestoreSchemaValidator.validateDocument(AppConstants.collectionSupportTickets, json);
      expect(errors, isEmpty);

      final deserialized = SupportTicketModel.fromJson(json);
      expect(deserialized.id, equals(ticket.id));
      expect(deserialized.subject, equals('Missing item in order'));
    });

    test('17. support_messages collection: SupportMessageModel serialization & schema validation', () {
      final message = SupportMessageModel(
        id: 'msg_1',
        ticketId: 'tck_1',
        senderId: 'agent_01',
        senderRole: UserRole.supportAgent,
        senderName: 'Neha Sharma',
        message: 'We have initiated a refund of ₹150 for the missing item.',
        timestamp: DateTime.now(),
      );
      final json = message.toJson();
      final errors = FirestoreSchemaValidator.validateDocument(AppConstants.collectionSupportMessages, json);
      expect(errors, isEmpty);

      final deserialized = SupportMessageModel.fromJson(json);
      expect(deserialized.id, equals(message.id));
      expect(deserialized.senderName, equals('Neha Sharma'));
    });

    test('18. banners collection: BannerModel serialization & schema validation', () {
      final banner = BannerModel(
        id: 'ban_1',
        title: 'Biryani Fiesta',
        imageUrl: 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8',
        deepLink: '/cuisine/biryani',
        active: true,
        startAt: DateTime.now().subtract(const Duration(days: 1)),
        endAt: DateTime.now().add(const Duration(days: 14)),
      );
      final json = banner.toJson();
      final errors = FirestoreSchemaValidator.validateDocument(AppConstants.collectionBanners, json);
      expect(errors, isEmpty);

      final deserialized = BannerModel.fromJson(json);
      expect(deserialized.id, equals(banner.id));
      expect(deserialized.title, equals('Biryani Fiesta'));
    });

    test('19. notifications collection: NotificationModel serialization & schema validation', () {
      final notif = NotificationModel(
        id: 'notif_1',
        userId: 'user_u1',
        recipientRole: UserRole.customer,
        title: 'Order Delivered! 🍕',
        body: 'Your food has arrived.',
        eventType: NotificationEventType.pickupDeliveryStatus,
        channel: NotificationChannel.both,
        type: 'order',
        payload: {'orderId': 'ORD_9901'},
        isRead: false,
        timestamp: DateTime.now(),
      );
      final json = notif.toJson();
      final errors = FirestoreSchemaValidator.validateDocument(AppConstants.collectionNotifications, json);
      expect(errors, isEmpty);

      final deserialized = NotificationModel.fromJson(json);
      expect(deserialized.id, equals(notif.id));
      expect(deserialized.title, equals('Order Delivered! 🍕'));
    });

    test('20. settings collection: PlatformSettingsModel serialization & schema validation', () {
      final settings = PlatformSettingsModel(
        id: 'global_settings',
        commissionDefaultRate: 0.15,
        minimumOrderValueMinor: 9900,
        baseDeliveryFeeMinor: 3500,
        baseDeliveryDistanceKm: 3.0,
        perKmDeliveryFeeMinor: 1000,
        freeDeliveryThresholdMinor: 49900,
        platformFeeMinor: 500,
        defaultPackagingFeeMinor: 1500,
        foodGstPercentage: 5.0,
        servicesGstPercentage: 18.0,
        maxDeliveryRadiusKm: 12.0,
        isMaintenanceMode: false,
        surgePricingMultiplier: 1.25,
        updatedAt: DateTime.now(),
      );
      final json = settings.toJson();
      final errors = FirestoreSchemaValidator.validateDocument(AppConstants.collectionSettings, json);
      expect(errors, isEmpty);

      final deserialized = PlatformSettingsModel.fromJson(json);
      expect(deserialized.id, equals('global_settings'));
      expect(deserialized.commissionDefaultRate, equals(0.15));
    });

    test('21. audit_logs collection: AuditLogModel serialization & schema validation', () {
      final log = AuditLogModel(
        id: 'audit_1',
        actorId: 'admin_01',
        actorRole: UserRole.admin,
        actorEmail: 'admin@zomato-clone.internal',
        action: 'APPROVE_RESTAURANT',
        resourceType: 'restaurant',
        resourceId: 'rest_1',
        beforeState: {'status': 'pending'},
        afterState: {'status': 'approved'},
        ipAddress: '192.168.1.1',
        timestamp: DateTime.now(),
      );
      final json = log.toJson();
      final errors = FirestoreSchemaValidator.validateDocument(AppConstants.collectionAuditLogs, json);
      expect(errors, isEmpty);

      final deserialized = AuditLogModel.fromJson(json);
      expect(deserialized.id, equals(log.id));
      expect(deserialized.action, equals('APPROVE_RESTAURANT'));
    });

    test('22. device_tokens collection: DeviceTokenModel serialization & schema validation', () {
      final token = DeviceTokenModel(
        id: 'tok_1',
        uid: 'user_u1',
        token: 'fcm_token_sample_abc123',
        platform: 'android',
        deviceModel: 'Pixel 8 Pro',
        isActive: true,
        createdAt: DateTime.now(),
        lastSeenAt: DateTime.now(),
      );
      final json = token.toJson();
      final errors = FirestoreSchemaValidator.validateDocument(AppConstants.collectionDeviceTokens, json);
      expect(errors, isEmpty);

      final deserialized = DeviceTokenModel.fromJson(json);
      expect(deserialized.id, equals(token.id));
      expect(deserialized.token, equals('fcm_token_sample_abc123'));
    });

    test('23. FirestoreSchemaValidator detects missing required fields and unrecognized collections', () {
      // Missing required field
      final invalidUserJson = {'uid': 'u1', 'name': 'Missing fields'};
      final errors = FirestoreSchemaValidator.validateDocument(AppConstants.collectionUsers, invalidUserJson);
      expect(errors, isNotEmpty);
      expect(errors.any((e) => e.contains('role')), isTrue);

      // Unrecognized collection
      final unknownErrors = FirestoreSchemaValidator.validateDocument('non_existent_collection', {});
      expect(unknownErrors, isNotEmpty);
      expect(unknownErrors.first, contains('Unknown collection'));
    });
  });
}
