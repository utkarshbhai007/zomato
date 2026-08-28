enum PayoutRecipientType {
  restaurant,
  rider;

  String toValue() => name;

  static PayoutRecipientType fromValue(String value) {
    return PayoutRecipientType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => PayoutRecipientType.restaurant,
    );
  }
}

enum PayoutStatus {
  pending,
  processing,
  processed,
  failed;

  String toValue() => name;

  static PayoutStatus fromValue(String value) {
    return PayoutStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => PayoutStatus.pending,
    );
  }
}

class PayoutRecordModel {
  final String id;
  final PayoutRecipientType recipientType;
  final String recipientId;
  final String recipientName;
  final int amountMinor;
  final PayoutStatus status;
  final DateTime periodStart;
  final DateTime periodEnd;
  final int orderCount;
  final int grossEarningsMinor;
  final int commissionDeductedMinor;
  final int tdsDeductedMinor;
  final String? utrReference;
  final String? bankAccountMasked;
  final String? failureReason;
  final DateTime createdAt;
  final DateTime? processedAt;

  const PayoutRecordModel({
    required this.id,
    required this.recipientType,
    required this.recipientId,
    required this.recipientName,
    required this.amountMinor,
    this.status = PayoutStatus.pending,
    required this.periodStart,
    required this.periodEnd,
    this.orderCount = 0,
    required this.grossEarningsMinor,
    this.commissionDeductedMinor = 0,
    this.tdsDeductedMinor = 0,
    this.utrReference,
    this.bankAccountMasked,
    this.failureReason,
    required this.createdAt,
    this.processedAt,
  });

  PayoutRecordModel copyWith({
    String? id,
    PayoutRecipientType? recipientType,
    String? recipientId,
    String? recipientName,
    int? amountMinor,
    PayoutStatus? status,
    DateTime? periodStart,
    DateTime? periodEnd,
    int? orderCount,
    int? grossEarningsMinor,
    int? commissionDeductedMinor,
    int? tdsDeductedMinor,
    String? utrReference,
    String? bankAccountMasked,
    String? failureReason,
    DateTime? createdAt,
    DateTime? processedAt,
  }) {
    return PayoutRecordModel(
      id: id ?? this.id,
      recipientType: recipientType ?? this.recipientType,
      recipientId: recipientId ?? this.recipientId,
      recipientName: recipientName ?? this.recipientName,
      amountMinor: amountMinor ?? this.amountMinor,
      status: status ?? this.status,
      periodStart: periodStart ?? this.periodStart,
      periodEnd: periodEnd ?? this.periodEnd,
      orderCount: orderCount ?? this.orderCount,
      grossEarningsMinor: grossEarningsMinor ?? this.grossEarningsMinor,
      commissionDeductedMinor: commissionDeductedMinor ?? this.commissionDeductedMinor,
      tdsDeductedMinor: tdsDeductedMinor ?? this.tdsDeductedMinor,
      utrReference: utrReference ?? this.utrReference,
      bankAccountMasked: bankAccountMasked ?? this.bankAccountMasked,
      failureReason: failureReason ?? this.failureReason,
      createdAt: createdAt ?? this.createdAt,
      processedAt: processedAt ?? this.processedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'recipientType': recipientType.toValue(),
      'recipientId': recipientId,
      'recipientName': recipientName,
      'amountMinor': amountMinor,
      'status': status.toValue(),
      'periodStart': periodStart.toIso8601String(),
      'periodEnd': periodEnd.toIso8601String(),
      'orderCount': orderCount,
      'grossEarningsMinor': grossEarningsMinor,
      'commissionDeductedMinor': commissionDeductedMinor,
      'tdsDeductedMinor': tdsDeductedMinor,
      'utrReference': utrReference,
      'bankAccountMasked': bankAccountMasked,
      'failureReason': failureReason,
      'createdAt': createdAt.toIso8601String(),
      'processedAt': processedAt?.toIso8601String(),
    };
  }

  factory PayoutRecordModel.fromJson(Map<String, dynamic> json) {
    return PayoutRecordModel(
      id: json['id'] as String,
      recipientType: json['recipientType'] != null ? PayoutRecipientType.fromValue(json['recipientType'] as String) : PayoutRecipientType.restaurant,
      recipientId: json['recipientId'] as String? ?? '',
      recipientName: json['recipientName'] as String? ?? '',
      amountMinor: json['amountMinor'] as int? ?? 0,
      status: json['status'] != null ? PayoutStatus.fromValue(json['status'] as String) : PayoutStatus.pending,
      periodStart: json['periodStart'] != null ? DateTime.parse(json['periodStart'] as String) : DateTime.now(),
      periodEnd: json['periodEnd'] != null ? DateTime.parse(json['periodEnd'] as String) : DateTime.now(),
      orderCount: json['orderCount'] as int? ?? 0,
      grossEarningsMinor: json['grossEarningsMinor'] as int? ?? 0,
      commissionDeductedMinor: json['commissionDeductedMinor'] as int? ?? 0,
      tdsDeductedMinor: json['tdsDeductedMinor'] as int? ?? 0,
      utrReference: json['utrReference'] as String?,
      bankAccountMasked: json['bankAccountMasked'] as String?,
      failureReason: json['failureReason'] as String?,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'] as String) : DateTime.now(),
      processedAt: json['processedAt'] != null ? DateTime.parse(json['processedAt'] as String) : null,
    );
  }
}
