import 'package:core/core.dart';
import 'package:models/models.dart';

class FirestoreCollectionSchema {
  final String collectionName;
  final String description;
  final List<String> requiredFields;
  final List<String> optionalFields;

  const FirestoreCollectionSchema({
    required this.collectionName,
    required this.description,
    required this.requiredFields,
    this.optionalFields = const [],
  });
}

class FirestoreSchemaValidator {
  static const Map<String, FirestoreCollectionSchema> schemas = {
    AppConstants.collectionUsers: FirestoreCollectionSchema(
      collectionName: AppConstants.collectionUsers,
      description: 'Customer and admin identity profiles',
      requiredFields: ['uid', 'role', 'name', 'phone', 'createdAt'],
      optionalFields: ['email', 'profilePhotoUrl', 'isEmailVerified', 'isPhoneVerified', 'isBlocked', 'deviceTokens'],
    ),
    AppConstants.collectionAddresses: FirestoreCollectionSchema(
      collectionName: AppConstants.collectionAddresses,
      description: 'Saved delivery addresses and coordinates',
      requiredFields: ['id', 'userId', 'label', 'lat', 'lng', 'formattedAddress'],
      optionalFields: ['landmark', 'houseNo', 'isDefault'],
    ),
    AppConstants.collectionRestaurants: FirestoreCollectionSchema(
      collectionName: AppConstants.collectionRestaurants,
      description: 'Restaurant merchant master data and operating rules',
      requiredFields: ['id', 'ownerId', 'name', 'lat', 'lng', 'address', 'status', 'openingTime', 'closingTime', 'fssaiLicense'],
      optionalFields: ['rating', 'reviewCount', 'commissionRate', 'logoUrl', 'bannerUrl', 'gstNumber', 'contactPhone'],
    ),
    AppConstants.collectionRestaurantStaff: FirestoreCollectionSchema(
      collectionName: AppConstants.collectionRestaurantStaff,
      description: 'Restaurant staff access permissions and roles',
      requiredFields: ['id', 'restaurantId', 'uid', 'name', 'phone', 'role', 'status', 'createdAt'],
      optionalFields: ['email', 'permissions', 'updatedAt'],
    ),
    AppConstants.collectionMenuCategories: FirestoreCollectionSchema(
      collectionName: AppConstants.collectionMenuCategories,
      description: 'Restaurant categorized food catalog taxonomy',
      requiredFields: ['id', 'restaurantId', 'name', 'sortOrder', 'isActive'],
      optionalFields: ['description', 'imageUrl'],
    ),
    AppConstants.collectionMenuItems: FirestoreCollectionSchema(
      collectionName: AppConstants.collectionMenuItems,
      description: 'Menu dishes, customization groups, pricing and stock',
      requiredFields: ['id', 'restaurantId', 'categoryId', 'name', 'priceMinor', 'isVeg'],
      optionalFields: ['description', 'imageUrl', 'isAvailable', 'isBestseller', 'addOnGroups'],
    ),
    AppConstants.collectionRiders: FirestoreCollectionSchema(
      collectionName: AppConstants.collectionRiders,
      description: 'Rider partner profiles, KYC documents and telematics',
      requiredFields: ['uid', 'name', 'phone', 'vehicleType', 'vehicleNumber', 'status', 'licenseNumber'],
      optionalFields: ['isOnline', 'currentLat', 'currentLng', 'rating', 'totalDeliveries', 'ratingCount'],
    ),
    AppConstants.collectionOrders: FirestoreCollectionSchema(
      collectionName: AppConstants.collectionOrders,
      description: 'Authoritative marketplace order documents',
      requiredFields: ['id', 'customerId', 'restaurantId', 'items', 'subtotalMinor', 'grandTotalMinor', 'status', 'paymentStatus', 'paymentMethod', 'deliveryAddress', 'createdAt'],
      optionalFields: ['riderId', 'riderName', 'riderPhone', 'discountMinor', 'deliveryFeeMinor', 'taxMinor', 'deliveryOtp', 'scheduledDeliveryTime'],
    ),
    AppConstants.collectionOrderEvents: FirestoreCollectionSchema(
      collectionName: AppConstants.collectionOrderEvents,
      description: 'Immutable order lifecycle event and audit trail',
      requiredFields: ['id', 'orderId', 'eventType', 'actorId', 'actorRole', 'timestamp'],
      optionalFields: ['statusBefore', 'statusAfter', 'metadata'],
    ),
    AppConstants.collectionCarts: FirestoreCollectionSchema(
      collectionName: AppConstants.collectionCarts,
      description: 'Active shopping cart persistence per user',
      requiredFields: ['userId', 'items', 'updatedAt'],
      optionalFields: ['restaurantId', 'couponCode'],
    ),
    AppConstants.collectionPayments: FirestoreCollectionSchema(
      collectionName: AppConstants.collectionPayments,
      description: 'Payment gateway transaction ledger and status',
      requiredFields: ['id', 'orderId', 'customerId', 'provider', 'status', 'amountMinor', 'currency', 'method', 'createdAt'],
      optionalFields: ['providerOrderId', 'providerPaymentId', 'providerSignature', 'failureReason', 'refundId', 'refundAmountMinor'],
    ),
    AppConstants.collectionCoupons: FirestoreCollectionSchema(
      collectionName: AppConstants.collectionCoupons,
      description: 'Platform promotional voucher rules and limits',
      requiredFields: ['id', 'code', 'type', 'value', 'validFrom', 'validUntil', 'isActive'],
      optionalFields: ['minOrderValueMinor', 'maxDiscountMinor', 'perUserLimit'],
    ),
    AppConstants.collectionCouponRedemptions: FirestoreCollectionSchema(
      collectionName: AppConstants.collectionCouponRedemptions,
      description: 'Coupon usage tracking and per-user redemption ledger',
      requiredFields: ['id', 'couponId', 'couponCode', 'userId', 'orderId', 'discountAmountMinor', 'orderSubtotalMinor', 'redeemedAt'],
    ),
    AppConstants.collectionReviews: FirestoreCollectionSchema(
      collectionName: AppConstants.collectionReviews,
      description: 'Customer ratings and feedback for food and riders',
      requiredFields: ['id', 'orderId', 'userId', 'restaurantRating', 'comment', 'createdAt'],
      optionalFields: ['restaurantId', 'riderId', 'riderRating', 'userName'],
    ),
    AppConstants.collectionPayouts: FirestoreCollectionSchema(
      collectionName: AppConstants.collectionPayouts,
      description: 'Financial settlement ledger for merchants and fleet',
      requiredFields: ['id', 'recipientType', 'recipientId', 'recipientName', 'amountMinor', 'status', 'periodStart', 'periodEnd', 'grossEarningsMinor', 'createdAt'],
      optionalFields: ['orderCount', 'commissionDeductedMinor', 'tdsDeductedMinor', 'utrReference', 'bankAccountMasked', 'failureReason', 'processedAt'],
    ),
    AppConstants.collectionSupportTickets: FirestoreCollectionSchema(
      collectionName: AppConstants.collectionSupportTickets,
      description: 'Customer, restaurant and rider support dispute cases',
      requiredFields: ['id', 'createdBy', 'role', 'subject', 'description', 'status', 'priority', 'createdAt'],
      optionalFields: ['orderId'],
    ),
    AppConstants.collectionSupportMessages: FirestoreCollectionSchema(
      collectionName: AppConstants.collectionSupportMessages,
      description: 'Threaded live chat history for support tickets',
      requiredFields: ['id', 'ticketId', 'senderId', 'senderRole', 'senderName', 'message', 'timestamp'],
      optionalFields: ['attachmentUrls', 'isInternalNote'],
    ),
    AppConstants.collectionBanners: FirestoreCollectionSchema(
      collectionName: AppConstants.collectionBanners,
      description: 'Marketing homepage hero carousel campaigns',
      requiredFields: ['id', 'title', 'imageUrl', 'active'],
      optionalFields: ['deepLink', 'startAt', 'endAt'],
    ),
    AppConstants.collectionNotifications: FirestoreCollectionSchema(
      collectionName: AppConstants.collectionNotifications,
      description: 'In-app notification inbox and push records',
      requiredFields: ['id', 'userId', 'title', 'body', 'type', 'isRead', 'timestamp'],
      optionalFields: ['recipientRole', 'eventType', 'channel', 'payload', 'actionUrl'],
    ),
    AppConstants.collectionSettings: FirestoreCollectionSchema(
      collectionName: AppConstants.collectionSettings,
      description: 'Platform commercial pricing, limits and feature flags',
      requiredFields: ['id', 'commissionDefaultRate', 'minimumOrderValueMinor', 'baseDeliveryFeeMinor', 'updatedAt'],
      optionalFields: ['taxConfiguration', 'cancellationPolicies', 'featureFlags', 'supportContacts', 'notificationTemplates'],
    ),
    AppConstants.collectionAuditLogs: FirestoreCollectionSchema(
      collectionName: AppConstants.collectionAuditLogs,
      description: 'Admin operational modifications and security audit trail',
      requiredFields: ['id', 'actorId', 'actorRole', 'action', 'resourceType', 'resourceId', 'timestamp'],
      optionalFields: ['actorEmail', 'beforeState', 'afterState', 'ipAddress', 'userAgent'],
    ),
    AppConstants.collectionDeviceTokens: FirestoreCollectionSchema(
      collectionName: AppConstants.collectionDeviceTokens,
      description: 'Multi-platform FCM push notification device registry',
      requiredFields: ['id', 'uid', 'token', 'platform', 'isActive', 'createdAt', 'lastSeenAt'],
      optionalFields: ['deviceModel', 'appVersion'],
    ),
  };

  /// Validate document fields against collection schema
  static List<String> validateDocument(String collectionName, Map<String, dynamic> data) {
    final schema = schemas[collectionName];
    if (schema == null) {
      return ['Unknown collection: $collectionName'];
    }

    final missing = <String>[];
    for (final field in schema.requiredFields) {
      if (!data.containsKey(field) || data[field] == null) {
        missing.add('Missing required field: "$field" for collection "$collectionName"');
      }
    }
    return missing;
  }

  /// Check if collection is recognized
  static bool isCollectionRecognized(String collectionName) {
    return schemas.containsKey(collectionName);
  }
}
