/// Authoritative Analytics Event Names and Parameter Keys as defined in PRD Section 31.
class AnalyticsEvents {
  // Event Names
  static const String appOpen = 'app_open';
  static const String loginSuccess = 'login_success';
  static const String restaurantView = 'restaurant_view';
  static const String search = 'search';
  static const String menuItemView = 'menu_item_view';
  static const String addToCart = 'add_to_cart';
  static const String checkoutStarted = 'checkout_started';
  static const String couponApplied = 'coupon_applied';
  static const String paymentStarted = 'payment_started';
  static const String paymentSuccess = 'payment_success';
  static const String orderPlaced = 'order_placed';
  static const String orderCancelled = 'order_cancelled';
  static const String orderDelivered = 'order_delivered';
  static const String ratingSubmitted = 'rating_submitted';
  static const String supportTicketCreated = 'support_ticket_created';

  // Parameter Keys
  static const String paramPlatform = 'platform';
  static const String paramVersion = 'version';
  static const String paramMethod = 'method';
  static const String paramRestaurantId = 'restaurantId';
  static const String paramQuery = 'query';
  static const String paramItemId = 'itemId';
  static const String paramQty = 'qty';
  static const String paramCartValue = 'cartValue';
  static const String paramCouponCode = 'couponCode';
  static const String paramOrderId = 'orderId';
  static const String paramAmount = 'amount';
  static const String paramReason = 'reason';
  static const String paramRestaurantRating = 'restaurantRating';
  static const String paramRiderRating = 'riderRating';
  static const String paramTicketId = 'ticketId';
  static const String paramCategory = 'category';
}
