import 'package:core/core.dart';

class SupportTicketModel {
  final String id;
  final String createdBy;
  final UserRole role;
  final String? orderId;
  final String subject;
  final String description;
  final String status; // open, in_progress, resolved, closed
  final String priority; // low, medium, high
  final DateTime createdAt;

  const SupportTicketModel({
    required this.id,
    required this.createdBy,
    required this.role,
    this.orderId,
    required this.subject,
    required this.description,
    this.status = 'open',
    this.priority = 'medium',
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdBy': createdBy,
      'role': role.toValue(),
      'orderId': orderId,
      'subject': subject,
      'description': description,
      'status': status,
      'priority': priority,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory SupportTicketModel.fromJson(Map<String, dynamic> json) {
    return SupportTicketModel(
      id: json['id'] as String,
      createdBy: json['createdBy'] as String,
      role: UserRole.fromValue(json['role'] as String? ?? 'customer'),
      orderId: json['orderId'] as String?,
      subject: json['subject'] as String? ?? '',
      description: json['description'] as String? ?? '',
      status: json['status'] as String? ?? 'open',
      priority: json['priority'] as String? ?? 'medium',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }
}
