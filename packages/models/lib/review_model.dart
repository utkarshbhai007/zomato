class ReviewModel {
  final String id;
  final String orderId;
  final String restaurantId;
  final String? riderId;
  final String userId;
  final String userName;
  final double restaurantRating;
  final double? riderRating;
  final String comment;
  final String moderationStatus; // 'approved', 'flagged', 'hidden', 'rejected'
  final DateTime createdAt;

  const ReviewModel({
    required this.id,
    required this.orderId,
    required this.restaurantId,
    this.riderId,
    required this.userId,
    required this.userName,
    required this.restaurantRating,
    this.riderRating,
    required this.comment,
    this.moderationStatus = 'approved',
    required this.createdAt,
  });

  ReviewModel copyWith({
    String? comment,
    double? restaurantRating,
    double? riderRating,
    String? moderationStatus,
  }) {
    return ReviewModel(
      id: id,
      orderId: orderId,
      restaurantId: restaurantId,
      riderId: riderId,
      userId: userId,
      userName: userName,
      restaurantRating: restaurantRating ?? this.restaurantRating,
      riderRating: riderRating ?? this.riderRating,
      comment: comment ?? this.comment,
      moderationStatus: moderationStatus ?? this.moderationStatus,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderId': orderId,
      'restaurantId': restaurantId,
      'riderId': riderId,
      'userId': userId,
      'userName': userName,
      'restaurantRating': restaurantRating,
      'riderRating': riderRating,
      'comment': comment,
      'moderationStatus': moderationStatus,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] as String,
      orderId: json['orderId'] as String,
      restaurantId: json['restaurantId'] as String,
      riderId: json['riderId'] as String?,
      userId: json['userId'] as String,
      userName: json['userName'] as String? ?? 'Customer',
      restaurantRating: (json['restaurantRating'] as num).toDouble(),
      riderRating: json['riderRating'] != null ? (json['riderRating'] as num).toDouble() : null,
      comment: json['comment'] as String? ?? '',
      moderationStatus: json['moderationStatus'] as String? ?? 'approved',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }
}
