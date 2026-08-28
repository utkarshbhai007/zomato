class PlatformSettingsModel {
  final String id;
  final double commissionDefaultRate;
  final int minimumOrderValueMinor;
  final int baseDeliveryFeeMinor;
  final double baseDeliveryDistanceKm;
  final int perKmDeliveryFeeMinor;
  final int freeDeliveryThresholdMinor;
  final int platformFeeMinor;
  final int defaultPackagingFeeMinor;
  final double foodGstPercentage;
  final double servicesGstPercentage;
  final double maxDeliveryRadiusKm;
  final int dispatcherTimeoutSeconds;
  final int customerCancellationGraceSeconds;
  final int kitchenPrepGraceSeconds;
  final bool isMaintenanceMode;
  final String? maintenanceMessage;
  final double surgePricingMultiplier;
  final bool isTelematicsEnabled;
  final bool isAiRecommendationsEnabled;
  final String customerSupportPhone;
  final String supportEmail;
  final String fleetSosPhone;
  final String registeredAddress;
  final Map<String, String> notificationTemplates;
  final DateTime updatedAt;

  const PlatformSettingsModel({
    required this.id,
    this.commissionDefaultRate = 0.15,
    this.minimumOrderValueMinor = 9900,
    this.baseDeliveryFeeMinor = 3500,
    this.baseDeliveryDistanceKm = 3.0,
    this.perKmDeliveryFeeMinor = 1000,
    this.freeDeliveryThresholdMinor = 49900,
    this.platformFeeMinor = 500,
    this.defaultPackagingFeeMinor = 1500,
    this.foodGstPercentage = 5.0,
    this.servicesGstPercentage = 18.0,
    this.maxDeliveryRadiusKm = 12.0,
    this.dispatcherTimeoutSeconds = 45,
    this.customerCancellationGraceSeconds = 60,
    this.kitchenPrepGraceSeconds = 120,
    this.isMaintenanceMode = false,
    this.maintenanceMessage,
    this.surgePricingMultiplier = 1.0,
    this.isTelematicsEnabled = true,
    this.isAiRecommendationsEnabled = true,
    this.customerSupportPhone = '+91 1800-123-9662',
    this.supportEmail = 'support@zomato-clone.internal',
    this.fleetSosPhone = '+91 9988770011',
    this.registeredAddress = 'Zomato Tower, 100ft Road, Indiranagar, Bengaluru 560038',
    this.notificationTemplates = const {},
    required this.updatedAt,
  });

  PlatformSettingsModel copyWith({
    String? id,
    double? commissionDefaultRate,
    int? minimumOrderValueMinor,
    int? baseDeliveryFeeMinor,
    double? baseDeliveryDistanceKm,
    int? perKmDeliveryFeeMinor,
    int? freeDeliveryThresholdMinor,
    int? platformFeeMinor,
    int? defaultPackagingFeeMinor,
    double? foodGstPercentage,
    double? servicesGstPercentage,
    double? maxDeliveryRadiusKm,
    int? dispatcherTimeoutSeconds,
    int? customerCancellationGraceSeconds,
    int? kitchenPrepGraceSeconds,
    bool? isMaintenanceMode,
    String? maintenanceMessage,
    double? surgePricingMultiplier,
    bool? isTelematicsEnabled,
    bool? isAiRecommendationsEnabled,
    String? customerSupportPhone,
    String? supportEmail,
    String? fleetSosPhone,
    String? registeredAddress,
    Map<String, String>? notificationTemplates,
    DateTime? updatedAt,
  }) {
    return PlatformSettingsModel(
      id: id ?? this.id,
      commissionDefaultRate: commissionDefaultRate ?? this.commissionDefaultRate,
      minimumOrderValueMinor: minimumOrderValueMinor ?? this.minimumOrderValueMinor,
      baseDeliveryFeeMinor: baseDeliveryFeeMinor ?? this.baseDeliveryFeeMinor,
      baseDeliveryDistanceKm: baseDeliveryDistanceKm ?? this.baseDeliveryDistanceKm,
      perKmDeliveryFeeMinor: perKmDeliveryFeeMinor ?? this.perKmDeliveryFeeMinor,
      freeDeliveryThresholdMinor: freeDeliveryThresholdMinor ?? this.freeDeliveryThresholdMinor,
      platformFeeMinor: platformFeeMinor ?? this.platformFeeMinor,
      defaultPackagingFeeMinor: defaultPackagingFeeMinor ?? this.defaultPackagingFeeMinor,
      foodGstPercentage: foodGstPercentage ?? this.foodGstPercentage,
      servicesGstPercentage: servicesGstPercentage ?? this.servicesGstPercentage,
      maxDeliveryRadiusKm: maxDeliveryRadiusKm ?? this.maxDeliveryRadiusKm,
      dispatcherTimeoutSeconds: dispatcherTimeoutSeconds ?? this.dispatcherTimeoutSeconds,
      customerCancellationGraceSeconds: customerCancellationGraceSeconds ?? this.customerCancellationGraceSeconds,
      kitchenPrepGraceSeconds: kitchenPrepGraceSeconds ?? this.kitchenPrepGraceSeconds,
      isMaintenanceMode: isMaintenanceMode ?? this.isMaintenanceMode,
      maintenanceMessage: maintenanceMessage ?? this.maintenanceMessage,
      surgePricingMultiplier: surgePricingMultiplier ?? this.surgePricingMultiplier,
      isTelematicsEnabled: isTelematicsEnabled ?? this.isTelematicsEnabled,
      isAiRecommendationsEnabled: isAiRecommendationsEnabled ?? this.isAiRecommendationsEnabled,
      customerSupportPhone: customerSupportPhone ?? this.customerSupportPhone,
      supportEmail: supportEmail ?? this.supportEmail,
      fleetSosPhone: fleetSosPhone ?? this.fleetSosPhone,
      registeredAddress: registeredAddress ?? this.registeredAddress,
      notificationTemplates: notificationTemplates ?? this.notificationTemplates,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'commissionDefaultRate': commissionDefaultRate,
      'minimumOrderValueMinor': minimumOrderValueMinor,
      'baseDeliveryFeeMinor': baseDeliveryFeeMinor,
      'baseDeliveryDistanceKm': baseDeliveryDistanceKm,
      'perKmDeliveryFeeMinor': perKmDeliveryFeeMinor,
      'freeDeliveryThresholdMinor': freeDeliveryThresholdMinor,
      'platformFeeMinor': platformFeeMinor,
      'defaultPackagingFeeMinor': defaultPackagingFeeMinor,
      'foodGstPercentage': foodGstPercentage,
      'servicesGstPercentage': servicesGstPercentage,
      'maxDeliveryRadiusKm': maxDeliveryRadiusKm,
      'dispatcherTimeoutSeconds': dispatcherTimeoutSeconds,
      'customerCancellationGraceSeconds': customerCancellationGraceSeconds,
      'kitchenPrepGraceSeconds': kitchenPrepGraceSeconds,
      'isMaintenanceMode': isMaintenanceMode,
      'maintenanceMessage': maintenanceMessage,
      'surgePricingMultiplier': surgePricingMultiplier,
      'isTelematicsEnabled': isTelematicsEnabled,
      'isAiRecommendationsEnabled': isAiRecommendationsEnabled,
      'customerSupportPhone': customerSupportPhone,
      'supportEmail': supportEmail,
      'fleetSosPhone': fleetSosPhone,
      'registeredAddress': registeredAddress,
      'notificationTemplates': notificationTemplates,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory PlatformSettingsModel.fromJson(Map<String, dynamic> json) {
    return PlatformSettingsModel(
      id: json['id'] as String,
      commissionDefaultRate: (json['commissionDefaultRate'] as num?)?.toDouble() ?? 0.15,
      minimumOrderValueMinor: json['minimumOrderValueMinor'] as int? ?? 9900,
      baseDeliveryFeeMinor: json['baseDeliveryFeeMinor'] as int? ?? 3500,
      baseDeliveryDistanceKm: (json['baseDeliveryDistanceKm'] as num?)?.toDouble() ?? 3.0,
      perKmDeliveryFeeMinor: json['perKmDeliveryFeeMinor'] as int? ?? 1000,
      freeDeliveryThresholdMinor: json['freeDeliveryThresholdMinor'] as int? ?? 49900,
      platformFeeMinor: json['platformFeeMinor'] as int? ?? 500,
      defaultPackagingFeeMinor: json['defaultPackagingFeeMinor'] as int? ?? 1500,
      foodGstPercentage: (json['foodGstPercentage'] as num?)?.toDouble() ?? 5.0,
      servicesGstPercentage: (json['servicesGstPercentage'] as num?)?.toDouble() ?? 18.0,
      maxDeliveryRadiusKm: (json['maxDeliveryRadiusKm'] as num?)?.toDouble() ?? 12.0,
      dispatcherTimeoutSeconds: json['dispatcherTimeoutSeconds'] as int? ?? 45,
      customerCancellationGraceSeconds: json['customerCancellationGraceSeconds'] as int? ?? 60,
      kitchenPrepGraceSeconds: json['kitchenPrepGraceSeconds'] as int? ?? 120,
      isMaintenanceMode: json['isMaintenanceMode'] as bool? ?? false,
      maintenanceMessage: json['maintenanceMessage'] as String?,
      surgePricingMultiplier: (json['surgePricingMultiplier'] as num?)?.toDouble() ?? 1.0,
      isTelematicsEnabled: json['isTelematicsEnabled'] as bool? ?? true,
      isAiRecommendationsEnabled: json['isAiRecommendationsEnabled'] as bool? ?? true,
      customerSupportPhone: json['customerSupportPhone'] as String? ?? '+91 1800-123-9662',
      supportEmail: json['supportEmail'] as String? ?? 'support@zomato-clone.internal',
      fleetSosPhone: json['fleetSosPhone'] as String? ?? '+91 9988770011',
      registeredAddress: json['registeredAddress'] as String? ?? 'Zomato Tower, 100ft Road, Indiranagar, Bengaluru 560038',
      notificationTemplates: (json['notificationTemplates'] as Map<String, dynamic>?)?.map((k, v) => MapEntry(k, v as String)) ?? {},
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt'] as String) : DateTime.now(),
    );
  }
}
