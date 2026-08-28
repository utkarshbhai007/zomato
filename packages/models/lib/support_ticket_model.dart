import 'package:core/core.dart';

class SupportTicketModel {
  final String id;
  final String createdBy;
  final String? userName;
  final String? userPhone;
  final UserRole role;
  final String? orderId;
  final String? restaurantId;
  final String? restaurantName;
  final String? riderId;
  final String? riderName;
  final String category; // 'order_dispute', 'general_inquiry', 'payout_settlement', 'food_quality', 'delivery_issue', 'emergency_sos'
  final String subject;
  final String description;
  final String status; // 'open', 'assigned', 'in_progress', 'resolved', 'closed'
  final String priority; // 'low', 'medium', 'high', 'urgent'
  final String? assignedToId;
  final String? assignedToName;
  final String? resolutionNotes;
  final String? resolutionAction; // 'refund_full', 'refund_partial', 'coupon_compensation', 'resolved_no_adjustment'
  final int? compensationMinor;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SupportTicketModel({
    required this.id,
    required this.createdBy,
    this.userName,
    this.userPhone,
    required this.role,
    this.orderId,
    this.restaurantId,
    this.restaurantName,
    this.riderId,
    this.riderName,
    this.category = 'general_inquiry',
    required this.subject,
    required this.description,
    this.status = 'open',
    this.priority = 'medium',
    this.assignedToId,
    this.assignedToName,
    this.resolutionNotes,
    this.resolutionAction,
    this.compensationMinor,
    required this.createdAt,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? createdAt;

  SupportTicketModel copyWith({
    String? status,
    String? priority,
    String? assignedToId,
    String? assignedToName,
    String? resolutionNotes,
    String? resolutionAction,
    int? compensationMinor,
    DateTime? updatedAt,
  }) {
    return SupportTicketModel(
      id: id,
      createdBy: createdBy,
      userName: userName,
      userPhone: userPhone,
      role: role,
      orderId: orderId,
      restaurantId: restaurantId,
      restaurantName: restaurantName,
      riderId: riderId,
      riderName: riderName,
      category: category,
      subject: subject,
      description: description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      assignedToId: assignedToId ?? this.assignedToId,
      assignedToName: assignedToName ?? this.assignedToName,
      resolutionNotes: resolutionNotes ?? this.resolutionNotes,
      resolutionAction: resolutionAction ?? this.resolutionAction,
      compensationMinor: compensationMinor ?? this.compensationMinor,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdBy': createdBy,
      'userName': userName,
      'userPhone': userPhone,
      'role': role.toValue(),
      'orderId': orderId,
      'restaurantId': restaurantId,
      'restaurantName': restaurantName,
      'riderId': riderId,
      'riderName': riderName,
      'category': category,
      'subject': subject,
      'description': description,
      'status': status,
      'priority': priority,
      'assignedToId': assignedToId,
      'assignedToName': assignedToName,
      'resolutionNotes': resolutionNotes,
      'resolutionAction': resolutionAction,
      'compensationMinor': compensationMinor,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory SupportTicketModel.fromJson(Map<String, dynamic> json) {
    return SupportTicketModel(
      id: json['id'] as String,
      createdBy: json['createdBy'] as String,
      userName: json['userName'] as String?,
      userPhone: json['userPhone'] as String?,
      role: UserRole.fromValue(json['role'] as String? ?? 'customer'),
      orderId: json['orderId'] as String?,
      restaurantId: json['restaurantId'] as String?,
      restaurantName: json['restaurantName'] as String?,
      riderId: json['riderId'] as String?,
      riderName: json['riderName'] as String?,
      category: json['category'] as String? ?? 'general_inquiry',
      subject: json['subject'] as String? ?? '',
      description: json['description'] as String? ?? '',
      status: json['status'] as String? ?? 'open',
      priority: json['priority'] as String? ?? 'medium',
      assignedToId: json['assignedToId'] as String?,
      assignedToName: json['assignedToName'] as String?,
      resolutionNotes: json['resolutionNotes'] as String?,
      resolutionAction: json['resolutionAction'] as String?,
      compensationMinor: json['compensationMinor'] as int?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
    );
  }
}
