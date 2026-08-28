import 'dart:async';
import 'package:core/core.dart';

/// Data record representing a logged telemetry analytics event.
class AnalyticsEventRecord {
  final String name;
  final Map<String, dynamic> parameters;
  final DateTime timestamp;

  AnalyticsEventRecord({
    required this.name,
    required this.parameters,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'name': name,
        'parameters': parameters,
        'timestamp': timestamp.toIso8601String(),
      };
}

/// Abstract contract for Firebase Analytics and client event logging.
abstract class AnalyticsService {
  Future<void> logEvent(String name, Map<String, dynamic> parameters);

  Future<void> logAppOpen({required String platform, required String version});
  Future<void> logLoginSuccess({required String method});
  Future<void> logRestaurantView({required String restaurantId});
  Future<void> logSearch({required String query});
  Future<void> logMenuItemView({required String restaurantId, required String itemId});
  Future<void> logAddToCart({required String restaurantId, required String itemId, required int qty});
  Future<void> logCheckoutStarted({required int cartValue});
  Future<void> logCouponApplied({required String couponCode});
  Future<void> logPaymentStarted({required String orderId, required String method});
  Future<void> logPaymentSuccess({required String orderId, required int amount});
  Future<void> logOrderPlaced({required String orderId, required String restaurantId, required int amount});
  Future<void> logOrderCancelled({required String orderId, required String reason});
  Future<void> logOrderDelivered({required String orderId});
  Future<void> logRatingSubmitted({required String orderId, required int restaurantRating, required int riderRating});
  Future<void> logSupportTicketCreated({required String ticketId, required String category});
}

/// In-memory mock implementation for testing and development.
class MockAnalyticsService implements AnalyticsService {
  final List<AnalyticsEventRecord> _loggedEvents = [];
  final StreamController<AnalyticsEventRecord> _eventStreamController =
      StreamController<AnalyticsEventRecord>.broadcast();

  Stream<AnalyticsEventRecord> get eventStream => _eventStreamController.stream;
  List<AnalyticsEventRecord> get loggedEvents => List.unmodifiable(_loggedEvents);

  int get totalEventsLogged => _loggedEvents.length;

  int countEvents(String name) => _loggedEvents.where((e) => e.name == name).length;

  List<AnalyticsEventRecord> getEventsByName(String name) =>
      _loggedEvents.where((e) => e.name == name).toList();

  @override
  Future<void> logEvent(String name, Map<String, dynamic> parameters) async {
    final record = AnalyticsEventRecord(name: name, parameters: parameters);
    _loggedEvents.add(record);
    _eventStreamController.add(record);
  }

  @override
  Future<void> logAppOpen({required String platform, required String version}) =>
      logEvent(AnalyticsEvents.appOpen, {
        AnalyticsEvents.paramPlatform: platform,
        AnalyticsEvents.paramVersion: version,
      });

  @override
  Future<void> logLoginSuccess({required String method}) =>
      logEvent(AnalyticsEvents.loginSuccess, {
        AnalyticsEvents.paramMethod: method,
      });

  @override
  Future<void> logRestaurantView({required String restaurantId}) =>
      logEvent(AnalyticsEvents.restaurantView, {
        AnalyticsEvents.paramRestaurantId: restaurantId,
      });

  @override
  Future<void> logSearch({required String query}) =>
      logEvent(AnalyticsEvents.search, {
        AnalyticsEvents.paramQuery: query,
      });

  @override
  Future<void> logMenuItemView({required String restaurantId, required String itemId}) =>
      logEvent(AnalyticsEvents.menuItemView, {
        AnalyticsEvents.paramRestaurantId: restaurantId,
        AnalyticsEvents.paramItemId: itemId,
      });

  @override
  Future<void> logAddToCart({required String restaurantId, required String itemId, required int qty}) =>
      logEvent(AnalyticsEvents.addToCart, {
        AnalyticsEvents.paramRestaurantId: restaurantId,
        AnalyticsEvents.paramItemId: itemId,
        AnalyticsEvents.paramQty: qty,
      });

  @override
  Future<void> logCheckoutStarted({required int cartValue}) =>
      logEvent(AnalyticsEvents.checkoutStarted, {
        AnalyticsEvents.paramCartValue: cartValue,
      });

  @override
  Future<void> logCouponApplied({required String couponCode}) =>
      logEvent(AnalyticsEvents.couponApplied, {
        AnalyticsEvents.paramCouponCode: couponCode,
      });

  @override
  Future<void> logPaymentStarted({required String orderId, required String method}) =>
      logEvent(AnalyticsEvents.paymentStarted, {
        AnalyticsEvents.paramOrderId: orderId,
        AnalyticsEvents.paramMethod: method,
      });

  @override
  Future<void> logPaymentSuccess({required String orderId, required int amount}) =>
      logEvent(AnalyticsEvents.paymentSuccess, {
        AnalyticsEvents.paramOrderId: orderId,
        AnalyticsEvents.paramAmount: amount,
      });

  @override
  Future<void> logOrderPlaced({required String orderId, required String restaurantId, required int amount}) =>
      logEvent(AnalyticsEvents.orderPlaced, {
        AnalyticsEvents.paramOrderId: orderId,
        AnalyticsEvents.paramRestaurantId: restaurantId,
        AnalyticsEvents.paramAmount: amount,
      });

  @override
  Future<void> logOrderCancelled({required String orderId, required String reason}) =>
      logEvent(AnalyticsEvents.orderCancelled, {
        AnalyticsEvents.paramOrderId: orderId,
        AnalyticsEvents.paramReason: reason,
      });

  @override
  Future<void> logOrderDelivered({required String orderId}) =>
      logEvent(AnalyticsEvents.orderDelivered, {
        AnalyticsEvents.paramOrderId: orderId,
      });

  @override
  Future<void> logRatingSubmitted({required String orderId, required int restaurantRating, required int riderRating}) =>
      logEvent(AnalyticsEvents.ratingSubmitted, {
        AnalyticsEvents.paramOrderId: orderId,
        AnalyticsEvents.paramRestaurantRating: restaurantRating,
        AnalyticsEvents.paramRiderRating: riderRating,
      });

  @override
  Future<void> logSupportTicketCreated({required String ticketId, required String category}) =>
      logEvent(AnalyticsEvents.supportTicketCreated, {
        AnalyticsEvents.paramTicketId: ticketId,
        AnalyticsEvents.paramCategory: category,
      });

  void clear() {
    _loggedEvents.clear();
  }
}
