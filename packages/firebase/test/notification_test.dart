import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:firebase/firebase.dart';

void main() {
  group('PRD 14 Notifications Engine & Multi-Event Dispatcher Tests', () {
    late NotificationRepository repo;

    setUp(() {
      repo = MockNotificationRepository();
    });

    final testOrder = OrderModel(
      id: 'ORD_TEST_101',
      customerId: 'cust_01',
      customerName: 'Utkarsh Anand',
      customerPhone: '+919876543210',
      restaurantId: 'rest_01',
      restaurantName: 'Spice Junction Biryani',
      riderId: 'rider_01',
      riderName: 'Rohan Sharma',
      riderPhone: '+919876543211',
      items: const [
        CartItemModel(
          item: MenuItemModel(
            id: 'm1',
            restaurantId: 'rest_01',
            categoryId: 'Biryani',
            name: 'Hyderabadi Dum Biryani',
            description: 'Cooked in dum',
            priceMinor: 32000,
            isVeg: false,
          ),
          quantity: 2,
        ),
      ],
      subtotalMinor: 64000,
      discountMinor: 10000,
      deliveryFeeMinor: 3500,
      taxMinor: 3200,
      grandTotalMinor: 60700,
      commissionMinor: 9105,
      riderEarningMinor: 6500,
      status: OrderStatus.placed,
      paymentStatus: PaymentStatus.paid,
      paymentMethod: PaymentMethod.razorpay,
      deliveryAddress: const AddressModel(
        id: 'a1',
        userId: 'cust_01',
        label: 'Home',
        formattedAddress: 'Indiranagar 100ft Road, Bengaluru',
        lat: 12.97,
        lng: 77.59,
      ),
      createdAt: DateTime.now(),
    );

    test('1. New Order event notifies restaurant owner via FCM + in-app', () async {
      final res = await repo.dispatchNewOrderNotification(order: testOrder);
      expect(res.isSuccess, isTrue);

      final notif = res.successOrNull!;
      expect(notif.userId, equals('rest_01'));
      expect(notif.recipientRole, equals(UserRole.restaurantOwner));
      expect(notif.eventType, equals(NotificationEventType.newOrder));
      expect(notif.channel, equals(NotificationChannel.both));
      expect(notif.title, contains('New Order #ORD_TEST_101'));
      expect(notif.payload?['orderId'], equals('ORD_TEST_101'));
      expect(notif.isRead, isFalse);
    });

    test('2. Order status transitions generate appropriate customer notifications', () async {
      // Order Accepted
      final resAccepted = await repo.dispatchOrderStatusNotification(
        order: testOrder,
        status: OrderStatus.accepted,
      );
      expect(resAccepted.isSuccess, isTrue);
      expect(resAccepted.successOrNull!.eventType, equals(NotificationEventType.orderAccepted));
      expect(resAccepted.successOrNull!.title, contains('Order Accepted'));

      // Preparing
      final resPrep = await repo.dispatchOrderStatusNotification(
        order: testOrder,
        status: OrderStatus.preparing,
      );
      expect(resPrep.isSuccess, isTrue);
      expect(resPrep.successOrNull!.eventType, equals(NotificationEventType.preparingReady));
      expect(resPrep.successOrNull!.title, contains('Chef is Cooking'));

      // Delivered
      final resDelivered = await repo.dispatchOrderStatusNotification(
        order: testOrder,
        status: OrderStatus.delivered,
      );
      expect(resDelivered.isSuccess, isTrue);
      expect(resDelivered.successOrNull!.eventType, equals(NotificationEventType.pickupDeliveryStatus));
      expect(resDelivered.successOrNull!.title, contains('Order Delivered'));
    });

    test('3. Rider assigned event notifies customer with courier details', () async {
      final res = await repo.dispatchRiderAssignedNotification(
        order: testOrder,
        riderName: 'Rohan Sharma',
        riderPhone: '+91 98765 43210',
        vehicleNumber: 'KA-01-EQ-9876',
      );
      expect(res.isSuccess, isTrue);

      final notif = res.successOrNull!;
      expect(notif.userId, equals('cust_01'));
      expect(notif.eventType, equals(NotificationEventType.riderAssigned));
      expect(notif.body, contains('Rohan Sharma (KA-01-EQ-9876)'));
    });

    test('4. New delivery job event alerts fleet rider with earnings and addresses', () async {
      final res = await repo.dispatchNewDeliveryJobNotification(
        riderId: 'rider_01',
        order: testOrder,
        estimatedEarningsMinor: 6500,
      );
      expect(res.isSuccess, isTrue);

      final notif = res.successOrNull!;
      expect(notif.userId, equals('rider_01'));
      expect(notif.recipientRole, equals(UserRole.rider));
      expect(notif.eventType, equals(NotificationEventType.newDeliveryJob));
      expect(notif.body, contains('Pickup at Spice Junction Biryani'));
    });

    test('5. Payment success and failure events notify customer with bill details', () async {
      final resSuccess = await repo.dispatchPaymentNotification(
        customerId: 'cust_01',
        orderId: 'ORD_TEST_101',
        isSuccess: true,
        amountMinor: 60700,
        paymentMethod: 'Razorpay UPI',
      );
      expect(resSuccess.isSuccess, isTrue);
      expect(resSuccess.successOrNull!.title, contains('Payment Successful'));

      final resFail = await repo.dispatchPaymentNotification(
        customerId: 'cust_01',
        orderId: 'ORD_TEST_102',
        isSuccess: false,
        amountMinor: 60700,
        paymentMethod: 'Credit Card',
      );
      expect(resFail.isSuccess, isTrue);
      expect(resFail.successOrNull!.title, contains('Payment Failed'));
    });

    test('6. Cancellation/refund event notifies all affected parties (Customer, Restaurant, Rider)', () async {
      final res = await repo.dispatchCancellationRefundNotification(
        order: testOrder,
        reason: 'Customer requested cancellation',
        refundAmountMinor: 60700,
        cancelledByRole: 'Customer',
      );
      expect(res.isSuccess, isTrue);

      final notifs = res.successOrNull!;
      expect(notifs.length, equals(3)); // Customer, Restaurant, and Rider
      expect(notifs.any((n) => n.userId == 'cust_01' && n.recipientRole == UserRole.customer), isTrue);
      expect(notifs.any((n) => n.userId == 'rest_01' && n.recipientRole == UserRole.restaurantOwner), isTrue);
      expect(notifs.any((n) => n.userId == 'rider_01' && n.recipientRole == UserRole.rider), isTrue);
    });

    test('7. Payout processed event alerts restaurant/rider with bank details & UTR', () async {
      final res = await repo.dispatchPayoutProcessedNotification(
        recipientId: 'rest_01',
        role: UserRole.restaurantOwner,
        amountMinor: 1450000,
        utrReference: 'UTR_HDFC_992100',
        bankAccountMasked: 'HDFC Bank (•••• 8912)',
      );
      expect(res.isSuccess, isTrue);

      final notif = res.successOrNull!;
      expect(notif.eventType, equals(NotificationEventType.payoutProcessed));
      expect(notif.body, contains('UTR_HDFC_992100'));
    });

    test('8. Promotional campaign event dispatches to consented customers', () async {
      final res = await repo.dispatchPromotionalCampaignNotification(
        title: 'Mega Food Carnival 🍕',
        message: 'Get flat 50% discount on all pizza joints',
        couponCode: 'FEAST50',
        discountPercentage: 50,
        deepLinkTarget: 'Pizzas',
      );
      expect(res.isSuccess, isTrue);

      final notifs = res.successOrNull!;
      expect(notifs.first.eventType, equals(NotificationEventType.promotionalCampaign));
      expect(notifs.first.body, contains('FEAST50'));
    });

    test('9. Support reply event alerts ticket owner', () async {
      final res = await repo.dispatchSupportReplyNotification(
        ticketId: 'TCK_4812',
        recipientUserId: 'cust_01',
        replyMessage: 'We have processed a full ₹250 refund to your wallet.',
        agentName: 'Neha Sharma (Senior Executive)',
      );
      expect(res.isSuccess, isTrue);

      final notif = res.successOrNull!;
      expect(notif.eventType, equals(NotificationEventType.supportReply));
      expect(notif.body, contains('Neha Sharma'));
    });

    test('10. Mark as read, mark all as read and clear notifications work correctly', () async {
      final notifsRes = await repo.getUserNotifications('user_demo');
      expect(notifsRes.isSuccess, isTrue);
      final unreadBefore = notifsRes.successOrNull!.where((n) => !n.isRead).length;
      expect(unreadBefore, greaterThan(0));

      // Mark all read
      await repo.markAllAsRead('user_demo');
      final notifsAfter = await repo.getUserNotifications('user_demo');
      expect(notifsAfter.successOrNull!.every((n) => n.isRead), isTrue);

      // Clear all
      await repo.clearNotifications('user_demo');
      final notifsCleared = await repo.getUserNotifications('user_demo');
      expect(notifsCleared.successOrNull!.isEmpty, isTrue);
    });

    test('11. Topic subscriptions manage broadcast topics', () async {
      await repo.subscribeToTopic('user_demo', 'weekend_offers');
      final topics = await repo.getUserTopics('user_demo');
      expect(topics.successOrNull!, contains('weekend_offers'));

      await repo.unsubscribeFromTopic('user_demo', 'weekend_offers');
      final topicsAfter = await repo.getUserTopics('user_demo');
      expect(topicsAfter.successOrNull!.contains('weekend_offers'), isFalse);
    });
  });
}
