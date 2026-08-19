class WalletTransactionModel {
  final String id;
  final String userId;
  final int amountMinor; // Positive for credit, negative for debit
  final String type; // credit, debit
  final String description;
  final String? orderId;
  final DateTime timestamp;

  const WalletTransactionModel({
    required this.id,
    required this.userId,
    required this.amountMinor,
    required this.type,
    required this.description,
    this.orderId,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'amountMinor': amountMinor,
      'type': type,
      'description': description,
      'orderId': orderId,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory WalletTransactionModel.fromJson(Map<String, dynamic> json) {
    return WalletTransactionModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      amountMinor: json['amountMinor'] as int? ?? 0,
      type: json['type'] as String? ?? 'credit',
      description: json['description'] as String? ?? '',
      orderId: json['orderId'] as String?,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
    );
  }
}

class WalletModel {
  final String userId;
  final int balanceMinor; // In minor units (paise)
  final List<WalletTransactionModel> transactions;

  const WalletModel({
    required this.userId,
    this.balanceMinor = 0,
    this.transactions = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'balanceMinor': balanceMinor,
      'transactions': transactions.map((t) => t.toJson()).toList(),
    };
  }

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      userId: json['userId'] as String,
      balanceMinor: json['balanceMinor'] as int? ?? 0,
      transactions: (json['transactions'] as List<dynamic>?)
              ?.map((t) => WalletTransactionModel.fromJson(t as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
