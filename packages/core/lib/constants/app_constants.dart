/// Shared constants across all Multi-Vendor Food Delivery applications.
class AppConstants {
  static const String appName = 'Food Delivery Marketplace';
  static const String defaultCurrencySymbol = '₹';
  static const String defaultCurrencyCode = 'INR';

  // System defaults
  static const int defaultRestaurantAcceptanceTimeoutSeconds = 120;
  static const double defaultOperationalRadiusKm = 10.0;
  static const int defaultMinimumOrderValueMinor = 10000; // ₹100.00 in paise

  // Cloud Firestore Collection Names
  static const String collectionUsers = 'users';
  static const String collectionAddresses = 'addresses';
  static const String collectionRestaurants = 'restaurants';
  static const String collectionRestaurantStaff = 'restaurant_staff';
  static const String collectionMenuCategories = 'menu_categories';
  static const String collectionMenuItems = 'menu_items';
  static const String collectionRiders = 'riders';
  static const String collectionOrders = 'orders';
  static const String collectionOrderEvents = 'order_events';
  static const String collectionCarts = 'carts';
  static const String collectionPayments = 'payments';
  static const String collectionCoupons = 'coupons';
  static const String collectionCouponRedemptions = 'coupon_redemptions';
  static const String collectionReviews = 'reviews';
  static const String collectionPayouts = 'payouts';
  static const String collectionSupportTickets = 'support_tickets';
  static const String collectionSupportMessages = 'support_messages';
  static const String collectionWallets = 'wallets';
  static const String collectionWalletTransactions = 'wallet_transactions';
  static const String collectionBanners = 'banners';
  static const String collectionNotifications = 'notifications';
  static const String collectionSettings = 'settings';
  static const String collectionAuditLogs = 'audit_logs';
  static const String collectionDeviceTokens = 'device_tokens';
}

/// User roles supported in the platform
enum UserRole {
  customer,
  restaurantOwner,
  restaurantStaff,
  rider,
  admin,
  supportAgent,
  financeAdmin;

  String toValue() => name;

  static UserRole fromValue(String value) {
    return UserRole.values.firstWhere(
      (e) => e.name == value,
      orElse: () => UserRole.customer,
    );
  }
}

/// Order lifecycle status states as per PRD order state machine
enum OrderStatus {
  placed,
  accepted,
  preparing,
  readyForPickup,
  riderAssigned,
  pickedUp,
  onTheWay,
  deliveryIssue,
  delivered,
  cancelled,
  closed;

  String toValue() {
    switch (this) {
      case OrderStatus.readyForPickup:
        return 'ready_for_pickup';
      case OrderStatus.riderAssigned:
        return 'rider_assigned';
      case OrderStatus.pickedUp:
        return 'picked_up';
      case OrderStatus.onTheWay:
        return 'on_the_way';
      case OrderStatus.deliveryIssue:
        return 'delivery_issue';
      default:
        return name;
    }
  }

  static OrderStatus fromValue(String value) {
    switch (value) {
      case 'ready_for_pickup':
        return OrderStatus.readyForPickup;
      case 'rider_assigned':
        return OrderStatus.riderAssigned;
      case 'picked_up':
        return OrderStatus.pickedUp;
      case 'on_the_way':
        return OrderStatus.onTheWay;
      case 'delivery_issue':
        return OrderStatus.deliveryIssue;
      default:
        return OrderStatus.values.firstWhere(
          (e) => e.name == value,
          orElse: () => OrderStatus.placed,
        );
    }
  }

  bool get isTerminal => this == OrderStatus.delivered || this == OrderStatus.cancelled || this == OrderStatus.closed;

  /// Enforce PRD Section 18 state machine allowed next states
  List<OrderStatus> get allowedNextStates {
    switch (this) {
      case OrderStatus.placed:
        return [OrderStatus.accepted, OrderStatus.cancelled];
      case OrderStatus.accepted:
        return [OrderStatus.preparing, OrderStatus.cancelled];
      case OrderStatus.preparing:
        return [OrderStatus.readyForPickup, OrderStatus.cancelled];
      case OrderStatus.readyForPickup:
        return [OrderStatus.riderAssigned, OrderStatus.cancelled];
      case OrderStatus.riderAssigned:
        return [OrderStatus.pickedUp, OrderStatus.cancelled];
      case OrderStatus.pickedUp:
        return [OrderStatus.onTheWay];
      case OrderStatus.onTheWay:
        return [OrderStatus.delivered, OrderStatus.deliveryIssue];
      case OrderStatus.deliveryIssue:
        return [OrderStatus.delivered, OrderStatus.cancelled, OrderStatus.closed];
      case OrderStatus.delivered:
        return [OrderStatus.closed];
      case OrderStatus.cancelled:
        return [OrderStatus.closed];
      case OrderStatus.closed:
        return [];
    }
  }

  bool canTransitionTo(OrderStatus next) => allowedNextStates.contains(next);
}

/// Payment status
enum PaymentStatus {
  pending,
  authorized,
  paid,
  failed,
  refunded,
  cancelled;

  String toValue() => name;

  static PaymentStatus fromValue(String value) {
    return PaymentStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => PaymentStatus.pending,
    );
  }
}

/// Supported payment methods
enum PaymentMethod {
  razorpay,
  cod,
  wallet;

  String toValue() => name;

  static PaymentMethod fromValue(String value) {
    return PaymentMethod.values.firstWhere(
      (e) => e.name == value,
      orElse: () => PaymentMethod.razorpay,
    );
  }
}

/// Restaurant status
enum RestaurantStatus {
  draft,
  pending,
  approved,
  rejected,
  suspended;

  String toValue() => name;

  static RestaurantStatus fromValue(String value) {
    return RestaurantStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => RestaurantStatus.pending,
    );
  }
}

/// Rider status
enum RiderStatus {
  pendingKyc,
  approved,
  rejected,
  suspended;

  String toValue() => name;

  static RiderStatus fromValue(String value) {
    return RiderStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => RiderStatus.pendingKyc,
    );
  }
}

/// Coupon type
enum CouponType {
  flat,
  percentage;

  String toValue() => name;

  static CouponType fromValue(String value) {
    return CouponType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => CouponType.flat,
    );
  }
}
