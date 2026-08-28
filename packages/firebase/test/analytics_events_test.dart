import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:firebase/firebase.dart';

void main() {
  group('PRD Section 31: Analytics & Telemetry Events Tests', () {
    late MockAnalyticsService analyticsService;

    setUp(() {
      analyticsService = MockAnalyticsService();
    });

    test('1. app_open: Logs platform and app version', () async {
      await analyticsService.logAppOpen(platform: 'android', version: '2026.1.0');

      expect(analyticsService.countEvents(AnalyticsEvents.appOpen), equals(1));
      final event = analyticsService.getEventsByName(AnalyticsEvents.appOpen).first;
      expect(event.parameters[AnalyticsEvents.paramPlatform], equals('android'));
      expect(event.parameters[AnalyticsEvents.paramVersion], equals('2026.1.0'));
    });

    test('2. login_success: Logs authentication method', () async {
      await analyticsService.logLoginSuccess(method: 'phone_otp');

      expect(analyticsService.countEvents(AnalyticsEvents.loginSuccess), equals(1));
      final event = analyticsService.getEventsByName(AnalyticsEvents.loginSuccess).first;
      expect(event.parameters[AnalyticsEvents.paramMethod], equals('phone_otp'));
    });

    test('3. restaurant_view: Logs restaurantId visited by customer', () async {
      await analyticsService.logRestaurantView(restaurantId: 'rest_empire_101');

      expect(analyticsService.countEvents(AnalyticsEvents.restaurantView), equals(1));
      final event = analyticsService.getEventsByName(AnalyticsEvents.restaurantView).first;
      expect(event.parameters[AnalyticsEvents.paramRestaurantId], equals('rest_empire_101'));
    });

    test('4. search: Logs search query string', () async {
      await analyticsService.logSearch(query: 'Hyderabadi Chicken Biryani');

      expect(analyticsService.countEvents(AnalyticsEvents.search), equals(1));
      final event = analyticsService.getEventsByName(AnalyticsEvents.search).first;
      expect(event.parameters[AnalyticsEvents.paramQuery], equals('Hyderabadi Chicken Biryani'));
    });

    test('5. menu_item_view: Logs restaurantId and itemId', () async {
      await analyticsService.logMenuItemView(restaurantId: 'rest_101', itemId: 'dish_butter_chicken_5');

      expect(analyticsService.countEvents(AnalyticsEvents.menuItemView), equals(1));
      final event = analyticsService.getEventsByName(AnalyticsEvents.menuItemView).first;
      expect(event.parameters[AnalyticsEvents.paramRestaurantId], equals('rest_101'));
      expect(event.parameters[AnalyticsEvents.paramItemId], equals('dish_butter_chicken_5'));
    });

    test('6. add_to_cart: Logs restaurantId, itemId, and item quantity', () async {
      await analyticsService.logAddToCart(restaurantId: 'rest_101', itemId: 'dish_butter_chicken_5', qty: 2);

      expect(analyticsService.countEvents(AnalyticsEvents.addToCart), equals(1));
      final event = analyticsService.getEventsByName(AnalyticsEvents.addToCart).first;
      expect(event.parameters[AnalyticsEvents.paramRestaurantId], equals('rest_101'));
      expect(event.parameters[AnalyticsEvents.paramItemId], equals('dish_butter_chicken_5'));
      expect(event.parameters[AnalyticsEvents.paramQty], equals(2));
    });

    test('7. checkout_started: Logs aggregate cart value in minor units', () async {
      await analyticsService.logCheckoutStarted(cartValue: 45000);

      expect(analyticsService.countEvents(AnalyticsEvents.checkoutStarted), equals(1));
      final event = analyticsService.getEventsByName(AnalyticsEvents.checkoutStarted).first;
      expect(event.parameters[AnalyticsEvents.paramCartValue], equals(45000));
    });

    test('8. coupon_applied: Logs applied promotional voucher code', () async {
      await analyticsService.logCouponApplied(couponCode: 'WELCOME50');

      expect(analyticsService.countEvents(AnalyticsEvents.couponApplied), equals(1));
      final event = analyticsService.getEventsByName(AnalyticsEvents.couponApplied).first;
      expect(event.parameters[AnalyticsEvents.paramCouponCode], equals('WELCOME50'));
    });

    test('9. payment_started: Logs orderId and payment provider method', () async {
      await analyticsService.logPaymentStarted(orderId: 'ord_7788', method: 'razorpay_upi');

      expect(analyticsService.countEvents(AnalyticsEvents.paymentStarted), equals(1));
      final event = analyticsService.getEventsByName(AnalyticsEvents.paymentStarted).first;
      expect(event.parameters[AnalyticsEvents.paramOrderId], equals('ord_7788'));
      expect(event.parameters[AnalyticsEvents.paramMethod], equals('razorpay_upi'));
    });

    test('10. payment_success: Logs captured orderId and monetary amount', () async {
      await analyticsService.logPaymentSuccess(orderId: 'ord_7788', amount: 45000);

      expect(analyticsService.countEvents(AnalyticsEvents.paymentSuccess), equals(1));
      final event = analyticsService.getEventsByName(AnalyticsEvents.paymentSuccess).first;
      expect(event.parameters[AnalyticsEvents.paramOrderId], equals('ord_7788'));
      expect(event.parameters[AnalyticsEvents.paramAmount], equals(45000));
    });

    test('11. order_placed: Logs confirmed orderId, restaurantId and grand total', () async {
      await analyticsService.logOrderPlaced(orderId: 'ord_7788', restaurantId: 'rest_101', amount: 45000);

      expect(analyticsService.countEvents(AnalyticsEvents.orderPlaced), equals(1));
      final event = analyticsService.getEventsByName(AnalyticsEvents.orderPlaced).first;
      expect(event.parameters[AnalyticsEvents.paramOrderId], equals('ord_7788'));
      expect(event.parameters[AnalyticsEvents.paramRestaurantId], equals('rest_101'));
      expect(event.parameters[AnalyticsEvents.paramAmount], equals(45000));
    });

    test('12. order_cancelled: Logs orderId and cancellation reason code', () async {
      await analyticsService.logOrderCancelled(orderId: 'ord_7788', reason: 'Customer changed delivery address');

      expect(analyticsService.countEvents(AnalyticsEvents.orderCancelled), equals(1));
      final event = analyticsService.getEventsByName(AnalyticsEvents.orderCancelled).first;
      expect(event.parameters[AnalyticsEvents.paramOrderId], equals('ord_7788'));
      expect(event.parameters[AnalyticsEvents.paramReason], equals('Customer changed delivery address'));
    });

    test('13. order_delivered: Logs successful order arrival and completion', () async {
      await analyticsService.logOrderDelivered(orderId: 'ord_7788');

      expect(analyticsService.countEvents(AnalyticsEvents.orderDelivered), equals(1));
      final event = analyticsService.getEventsByName(AnalyticsEvents.orderDelivered).first;
      expect(event.parameters[AnalyticsEvents.paramOrderId], equals('ord_7788'));
    });

    test('14. rating_submitted: Logs dual ratings for restaurant and courier', () async {
      await analyticsService.logRatingSubmitted(orderId: 'ord_7788', restaurantRating: 5, riderRating: 4);

      expect(analyticsService.countEvents(AnalyticsEvents.ratingSubmitted), equals(1));
      final event = analyticsService.getEventsByName(AnalyticsEvents.ratingSubmitted).first;
      expect(event.parameters[AnalyticsEvents.paramOrderId], equals('ord_7788'));
      expect(event.parameters[AnalyticsEvents.paramRestaurantRating], equals(5));
      expect(event.parameters[AnalyticsEvents.paramRiderRating], equals(4));
    });

    test('15. support_ticket_created: Logs ticketId and issue category', () async {
      await analyticsService.logSupportTicketCreated(ticketId: 't_support_990', category: 'spilled_food');

      expect(analyticsService.countEvents(AnalyticsEvents.supportTicketCreated), equals(1));
      final event = analyticsService.getEventsByName(AnalyticsEvents.supportTicketCreated).first;
      expect(event.parameters[AnalyticsEvents.paramTicketId], equals('t_support_990'));
      expect(event.parameters[AnalyticsEvents.paramCategory], equals('spilled_food'));
      expect(analyticsService.totalEventsLogged, equals(1));
    });
  });
}
